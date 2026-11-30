#!/usr/bin/env python3
"""Local reverse image search — finds the source of an image even when the query is a crop or rescaled.

    revimg.py index                  update the index (only new/changed files are processed)
    revimg.py search IMG [--top N]   update the index, then print "inliers<TAB>path<NUL>" per match
    revimg.py --test                 self-check: crops of indexed images must find their source

How: SIFT keypoints (RootSIFT) per image -> for each query feature, its 10 nearest features across the
whole index (torch.cdist, GPU if available) vote for images -> the top candidates are verified with a
per-image ratio test + RANSAC homography; the score is the number of geometrically consistent matches.
pHash is not used: it compares whole images and breaks on crops.
"""
import argparse
import json
import os
import random
import shutil
import subprocess
import sys
from multiprocessing import Pool
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

HOME = Path.home()
ROOTS = [HOME / "Downloads", HOME / "Pictures", HOME / "Documents", HOME / "Desktop/Personal"]
EXTS = {".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp"}
CACHE = HOME / ".cache/revimg"

MAXSIDE = 1280      # images are shrunk to this before feature extraction (index and query alike)
NFEAT = 1500        # SIFT features kept per image
QMIN = 800          # small queries are upscaled to this so they still yield features
K = 10              # neighbours per query feature used for voting
CANDIDATES = 15     # images verified geometrically
MIN_INLIERS = 8     # below this a "match" is noise

Image.MAX_IMAGE_PIXELS = None  # large wallpapers are fine; we shrink immediately


def load_gray(path, maxside=MAXSIDE):
    """Grayscale array of the first frame (GIF/WebP animations), shrunk to maxside. None if unreadable."""
    try:
        with Image.open(path) as im:
            im.seek(0)
            im = im.convert("L")
            im.thumbnail((maxside, maxside))
            return np.asarray(im)
    except Exception:
        return None


_sift = None


def features(gray):
    """(points float32 [n,2], RootSIFT descriptors float32 [n,128])."""
    global _sift
    if _sift is None:
        cv2.setNumThreads(1)
        _sift = cv2.SIFT_create(nfeatures=NFEAT)
    kp, d = _sift.detectAndCompute(gray, None) if gray is not None else ([], None)
    if d is None or len(kp) == 0:
        return np.zeros((0, 2), np.float32), np.zeros((0, 128), np.float32)
    d = np.sqrt(d / (d.sum(1, keepdims=True) + 1e-7))  # RootSIFT: better matching than raw SIFT
    return np.float32([k.pt for k in kp]), d.astype(np.float32)


def _extract(path):
    return path, *features(load_gray(path))


# ── index ─────────────────────────────────────────────────────────────────────

def scan():
    """{path: [mtime, size]} for every image under ROOTS (hidden folders skipped)."""
    found = {}
    for root in ROOTS:
        for dirpath, dirnames, filenames in os.walk(root):
            dirnames[:] = [d for d in dirnames if not d.startswith(".")]
            for f in filenames:
                if Path(f).suffix.lower() in EXTS:
                    p = os.path.join(dirpath, f)
                    try:
                        st = os.stat(p)
                    except OSError:
                        continue
                    found[p] = [st.st_mtime, st.st_size]
    return found


def load_index():
    try:
        manifest = json.loads((CACHE / "manifest.json").read_text())
        z = np.load(CACHE / "index.npz")
        return manifest, z["desc"], z["pts"], z["starts"]
    except (OSError, ValueError, KeyError):
        return {"paths": [], "stamps": []}, np.zeros((0, 128), np.float16), np.zeros((0, 2), np.float32), np.zeros(1, np.int64)


def update_index(notify=False):
    manifest, desc, pts, starts = load_index()
    old = {p: (s, i) for i, (p, s) in enumerate(zip(manifest["paths"], manifest["stamps"]))}
    found = scan()
    keep = [p for p, st in found.items() if p in old and old[p][0] == st]
    todo = [p for p in found if p not in keep]
    if not todo and len(keep) == len(old):
        return manifest, desc, pts, starts

    if todo and notify and shutil.which("notify-send"):
        subprocess.run(["notify-send", "-u", "low", "Image search", f"Indexing {len(todo)} new images…"])
    print(f"indexing {len(todo)} new/changed, dropping {len(old) - len(keep)} gone/changed", file=sys.stderr)

    parts = []  # (path, pts, desc) in final order
    for p in keep:
        i = old[p][1]
        parts.append((p, pts[starts[i]:starts[i + 1]], desc[starts[i]:starts[i + 1]]))
    with Pool(os.cpu_count()) as pool:
        for p, pp, dd in pool.imap_unordered(_extract, todo, chunksize=4):
            parts.append((p, pp, dd.astype(np.float16)))

    manifest = {"paths": [p for p, _, _ in parts], "stamps": [found[p] for p, _, _ in parts]}
    starts = np.concatenate([[0], np.cumsum([len(d) for _, _, d in parts])]).astype(np.int64)
    desc = np.concatenate([d for _, _, d in parts]) if parts else np.zeros((0, 128), np.float16)
    pts = np.concatenate([q for _, q, _ in parts]) if parts else np.zeros((0, 2), np.float32)

    CACHE.mkdir(parents=True, exist_ok=True)
    np.savez(CACHE / "index.tmp.npz", desc=desc.astype(np.float16), pts=pts.astype(np.float32), starts=starts)
    (CACHE / "manifest.tmp.json").write_text(json.dumps(manifest))
    os.replace(CACHE / "index.tmp.npz", CACHE / "index.npz")          # atomic: a concurrent search sees
    os.replace(CACHE / "manifest.tmp.json", CACHE / "manifest.json")  # old or new, never half
    return manifest, desc, pts, starts


# ── search ────────────────────────────────────────────────────────────────────

def search_gray(gray, index, top=10):
    import torch  # only needed for searching; keeps `index` workers light

    manifest, desc, pts, starts = index
    if gray is None or len(desc) == 0:
        return []
    s = QMIN / max(gray.shape)
    if s > 1:
        gray = cv2.resize(gray, None, fx=s, fy=s, interpolation=cv2.INTER_CUBIC)
    qp, qd = features(gray)
    if len(qd) < 4:
        return []

    # 1. vote: each query feature's K nearest features across the whole index, one vote per image
    dev = "cuda" if torch.cuda.is_available() else "cpu"
    dt = torch.float16 if dev == "cuda" else torch.float32
    db = torch.from_numpy(desc).to(dev, dt)
    owner = np.repeat(np.arange(len(starts) - 1), np.diff(starts))
    votes = np.zeros(len(starts) - 1)
    q = torch.from_numpy(qd).to(dev, dt)
    for i in range(0, len(q), 128):  # chunked so the distance matrix stays a few hundred MB
        ix = torch.cdist(q[i:i + 128], db).topk(min(K, len(db)), largest=False).indices.cpu().numpy()
        for row in owner[ix]:
            votes[np.unique(row)] += 1

    # 2. verify the best-voted images: ratio test within that image (global ratio tests fail on
    #    repetitive content like text), then RANSAC homography; score = inliers
    bf = cv2.BFMatcher(cv2.NORM_L2)
    results = []
    for c in np.argsort(-votes)[:CANDIDATES]:
        if votes[c] == 0:
            break
        d = desc[starts[c]:starts[c + 1]].astype(np.float32)
        if len(d) < 2:
            continue
        good = [m for m, n in (x for x in bf.knnMatch(qd, d, k=2) if len(x) == 2) if m.distance < 0.8 * n.distance]
        if len(good) < MIN_INLIERS:
            continue
        src = qp[[m.queryIdx for m in good]]
        dst = pts[starts[c]:starts[c + 1]][[m.trainIdx for m in good]]
        _, mask = cv2.findHomography(src, dst, cv2.RANSAC, 8.0)
        inliers = int(mask.sum()) if mask is not None else 0
        if inliers >= MIN_INLIERS:
            results.append((inliers, manifest["paths"][c]))
    results.sort(reverse=True)
    # ponytail: relative cutoff — with a strong match (70 inliers) unrelated images still reach 10-15
    # by chance; drop anything under a quarter of the best. Revisit if two genuine sources differ a lot.
    floor = max(MIN_INLIERS, results[0][0] // 4) if results else 0
    return [r for r in results if r[0] >= floor][:top]


# ── self-check ────────────────────────────────────────────────────────────────

def self_test(index, n=20):
    """Random 25-50% crops (some rescaled) of feature-rich indexed images must find their source in the top 5."""
    manifest, _, _, starts = index
    rich = [i for i in range(len(starts) - 1) if starts[i + 1] - starts[i] >= 400]
    assert len(rich) >= 5, "index too small to self-test"
    rnd = random.Random(0)
    hits = tried = 0
    for i in rnd.sample(rich, min(n, len(rich))):
        g = load_gray(manifest["paths"][i])
        if g is None:
            continue
        h, w = g.shape
        f, sc = rnd.choice([0.5, 0.7]), rnd.choice([1.0, 0.75])
        cw, ch = int(w * f), int(h * f)
        x, y = rnd.randrange(w - cw + 1), rnd.randrange(h - ch + 1)
        crop = cv2.resize(g[y:y + ch, x:x + cw], None, fx=sc, fy=sc)
        found = [p for _, p in search_gray(crop, index, top=5)]
        tried += 1
        hits += manifest["paths"][i] in found
    rate = hits / tried
    print(f"self-test: source in top 5 for {hits}/{tried} crops ({rate:.0%})")
    assert rate >= 0.6, "matching quality regressed"  # benchmark on this machine: ~80%


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", nargs="?", choices=["index", "search"])
    ap.add_argument("image", nargs="?")
    ap.add_argument("--top", type=int, default=10)
    ap.add_argument("--notify", action="store_true", help="desktop notification when indexing has work")
    ap.add_argument("--test", action="store_true")
    a = ap.parse_args()

    index = update_index(a.notify)
    if a.test:
        self_test(index)
    elif a.command == "search":
        if not a.image:
            ap.error("search needs an image")
        for inliers, path in search_gray(load_gray(a.image), index, a.top):
            sys.stdout.write(f"{inliers}\t{path}\0")  # NUL-terminated: file names may contain newlines
    elif a.command != "index":
        ap.print_help()


if __name__ == "__main__":
    main()
