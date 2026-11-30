<div align="center">

<img src=".github/assets/banner.svg" alt="a traditional / minimal Niri dotfiles" width="100%">

<br>

<a href="https://github.com/YaLTeR/niri"><img src="https://img.shields.io/badge/niri-scrolling%20tiling-b01949?style=flat-square&labelColor=0e0e0e" alt="niri"></a>
<img src="https://img.shields.io/badge/wayland-native-f0ebd8?style=flat-square&labelColor=0e0e0e" alt="wayland">
<img src="https://img.shields.io/badge/fedora-44-a8a8a8?style=flat-square&labelColor=0e0e0e" alt="fedora">

<br><br>

A minimal, modern desktop for [Niri](https://github.com/YaLTeR/niri), built around one
simple, with my personal set of tools and scripts for development and productivity work.
<br>
<sub>dark · monochrome · red accent </sub>

</div>


<p align="center">
  <img src=".github/assets/preview.png" alt="desktop preview" width="100%">
</p>
<div align="center">
~Preview~
</div>
<!--
  ┌─ VIDEO ───────────────────────────────────────────────────────────────┐
  │ Option A (GitHub-hosted mp4): edit this README on github.com, drag    │
  │ the .mp4 into the editor, and paste the generated                     │
  │ https://github.com/user-attachments/assets/... URL on its own line    │
  │ here. GitHub turns it into an inline player.                          │
  │                                                                        │
  │ Option B (GIF in the repo): save it as .github/assets/demo.gif and    │
  │ uncomment the block below. Keep it under ~10 MB.                      │
  │   e.g. wf-recorder -f demo.mp4 → ffmpeg -i demo.mp4 -vf               │
  │        "fps=24,scale=1200:-1:flags=lanczos" demo.gif                  │
  └───────────────────────────────────────────────────────────────────────┘

<p align="center">
  <img src=".github/assets/demo.gif" alt="workflow demo" width="100%">
</p)>
-->

<p align="center"><img src=".github/assets/divider.svg" width="100%" alt=""></p>

## Contents

- [Palette](#palette) · [Type](#type)
- [What's inside](#whats-inside)
- [Gallery](#gallery)
- [Quick install](#quick-install)
- [Requirements](#requirements)
- [Keybinds](#keybinds)
- [Idle behaviour](#idle-behaviour)

## Palette

<img src=".github/assets/palette.svg" alt="Ink palette" width="100%">

The **Ink** palette is documented in [`colors.toml`](colors.toml) and mirrored by hand into
each app's theme (waybar, rofi, swaync, ghostty, swaylock, niri). Change one, change them all.

The accent appears in at most two places at once: the focused window and the selected item.
Everything else is greyscale, and nothing is dimmer than `#6a6a6a`, the lowest grey that
stays readable on the base colour.

### Type

Two typefaces, split by surface and never mixed within one:

| Typeface | Where | Why |
| --- | --- | --- |
| **Iosevka Etoile** | Both bars, lock-screen clock | Slab serifs with a typewriter feel: status you glance at |
| **FiraCode** Nerd Font | Terminal, rofi, notifications, power menu | Wide and friendly: things you read and type |

Each uses only two weights, Regular and Bold. The one exception is the default bar, which is
Etoile ExtraBold throughout so it keeps its presence. Elsewhere,
Regular is for content and values, and Bold for anchors such as titles, headers, key hints,
the clock and the active workspace. Etoile has no Nerd icons, so the bars list FiraCode as a
fallback and icons come from it.

<p align="center"><img src=".github/assets/divider.svg" width="100%" alt=""></p>

## Components

| Package                   | Role                                                              |
| ------------------------- | ----------------------------------------------------------------- |
| `niri`                    | Compositor: layout, keybinds, window rules, animations            |
| `waybar`                  | Two bars, switchable with `Mod+Shift+B` (see below)               |
| `rofi`                    | Command palette and menus, all sharing `theme.rasi`               |
| `quickshell`              | Desktop widgets (clock, quote, focus timer) and the volume/brightness OSDs, one process |
| `swaync`                  | Notifications and control centre                                  |
| `swaylock`                | Lock screen (swaylock-effects): blurred desktop with a clock ring |
| `wlogout`                 | Power menu                                                        |
| `ghostty`                 | Terminal, with the `ink` theme                                    |
| `zsh`                     | Shell config                                                      |
| `zellij`                  | Terminal multiplexer                                              |
| `nvim`                    | LazyVim-based editor config                                       |
| `zed`                     | Zed editor settings and keymap                                    |
| `yazi`                    | Terminal file manager                                             |
| `fastfetch`               | System info                                                       |
| `mpv`                     | Video player with the ModernZ OSC                                 |
| `scripts`                 | Helper scripts used by everything above (see below)               |

### Bars

- **Default** (`waybar/`): one solid bar with hover drawers. Hover the
  username to reveal the music player, `<` to reveal CPU, memory and disk, `>` for the
  tray, and the `|` separator for network, audio and power profile.
- **Vertical** (`waybar/vertical/`): the default bar turned on its side
  along the left edge. It reuses `modules.jsonc` and imports `style.css`, so module and
  colour changes apply to both; its own files only hold the vertical layout.

`Mod+Shift+B` switches between them, and the choice persists across logins
(`scripts/waybar/bar.sh`).

### Scripts

`~/.config/scripts/` is grouped by what calls it:

- `niri/`: idle and lock timings, brightness, launcher toggle
- `system/`: volume, brightness, battery warnings, input method
- `rofi/`: the command palette (`Mod+;`) and its tools, such as wifi, bluetooth, clipboard,
  file finder, OCR, QR scan, colour picker, snippets, timer, web search and screen time
- `waybar/`: the bar switcher and module helpers
- `user/`: small CLI tools on `$PATH` (`extract`, `mkdesktop`, `checkman`, `run.sh`)

<p align="center"><img src=".github/assets/divider.svg" width="100%" alt=""></p>

## Gallery

<!--
  Save screenshots into .github/assets/ with the names below, then delete
  the matching "coming soon" line and uncomment the <img>.
  Tip: `grim -g "$(slurp)" .github/assets/<name>.png` grabs a region.
-->

| Default bar | Vertical bar |
| :---------: | :----------: |
| <!-- <img src=".github/assets/bar-default.png" alt="default bar"> --> <sub>coming soon</sub> | <!-- <img src=".github/assets/bar-vertical.png" alt="vertical bar"> --> <sub>coming soon</sub> |

| Command palette | Notifications |
| :-------------: | :-----------: |
| <!-- <img src=".github/assets/palette-rofi.png" alt="command palette"> --> <sub>coming soon</sub> | <!-- <img src=".github/assets/swaync.png" alt="notification centre"> --> <sub>coming soon</sub> |

| Lock screen | Terminal + editor |
| :---------: | :---------------: |
| <!-- <img src=".github/assets/lockscreen.png" alt="lock screen"> --> <sub>coming soon</sub> | <!-- <img src=".github/assets/workflow.png" alt="ghostty and nvim"> --> <sub>coming soon</sub> |

<p align="center"><img src=".github/assets/divider.svg" width="100%" alt=""></p>

## Quick install

Every top-level folder is one app's config, named after its folder in `~/.config`.
Take the whole thing or only the parts you like.

**1. Clone.** Somewhere like `~/dotfiles`, which the command palette's `dotfiles` entry opens.

```sh
git clone https://github.com/02bbits/rice.git ~/dotfiles
cd ~/dotfiles
```

**2. Back up anything that would clash.**

```sh
apps="niri waybar rofi quickshell swaync swaylock wlogout ghostty scripts zellij nvim yazi"
for d in $apps; do
  [ -e ~/.config/$d ] && mv ~/.config/$d ~/.config/$d.bak
done
[ -e ~/.zshrc ] && mv ~/.zshrc ~/.zshrc.bak
```

**3. Copy.** Every folder goes to `~/.config/<folder>`, except `zsh/.zshrc`, which goes in `~`.

```sh
for d in $apps; do cp -r "$d" ~/.config/; done
cp zsh/.zshrc ~/.zshrc
```

Only want part of it? Copy single folders, e.g. `cp -r rofi ~/.config/`.

**4. Set up your monitors** in `~/.config/niri/monitor.kdl`. It ships empty; `niri msg outputs`
lists your outputs, and `nwg-displays` can write the file for you.

**5. Log out and pick Niri** from your display manager. niri reloads `config.kdl` live after
that, so later edits apply instantly.

## Requirements

- **Desktop:** `niri`, `waybar`, `rofi`, `swaync`, `swayidle`, `wlogout`, `awww` (wallpaper),
  `copyq`, `fcitx5`, `quickshell` (desktop widgets and the volume/brightness pop-ups), the Inter font,
  `wl-gammarelay-rs` from git (`cargo install --git https://github.com/MaxVerevkin/wl-gammarelay-rs`, dimming below 0%)
- **Lock screen:** `swaylock-effects`, not plain `swaylock`, because the config uses its
  effects options. On Fedora it's in the [Terra](https://terra.fyralabs.com/) repo:
  `sudo dnf swap swaylock swaylock-effects`
- **System:** `brightnessctl`, `ddcutil`, `playerctl`, `wireplumber`, `network-manager-applet`,
  `blueman`, `power-profiles-daemon`
- **Fonts and cursor:** FiraCode Nerd Font,
  [Iosevka Etoile](https://github.com/be5invis/Iosevka/releases) (Regular, Bold, ExtraBold), Bibata-Modern-Ice

<p align="center"><img src=".github/assets/divider.svg" width="100%" alt=""></p>

## Keybinds

`Mod+Shift+/` shows the full list in niri's hotkey overlay. The essentials:

| Keys                    | Action                                          |
| ----------------------- | ----------------------------------------------- |
| `Mod+Return`            | Terminal (ghostty)                              |
| `Mod+D`                 | App launcher                                    |
| `Mod+;`                 | Command palette                                 |
| `Mod+E` / `Mod+Z`       | File manager / Zed                              |
| `Mod+V`                 | Clipboard                                       |
| `Mod+H/L`               | Focus column left / right                       |
| `Mod+J/K`               | Focus window down / up, then the next workspace |
| `Mod+U/I`, `Mod+1–9`    | Switch workspace                                |
| `Mod+R`, `Mod+F`        | Cycle column width, maximise column             |
| `Mod+W`                 | Tabbed column                                   |
| `Mod+T`                 | Toggle floating                                 |
| `Mod+O`                 | Overview                                        |
| `Mod+Shift+S`           | Screenshot                                      |
| `Mod+B` / `Mod+Shift+B` | Hide bar / switch bar style                     |
| `Mod+Alt+L`             | Lock screen                                     |
| `Mod+Shift+Q`           | Power menu                                      |
| `Mod+Q`                 | Close window                                    |

## Idle behaviour

After 3 minutes the screen dims. It locks at 5 minutes (a key press within 3 seconds
cancels the lock), the monitors turn off at 7, and the machine suspends at 9. The screen
always locks before sleep. Timings are in `scripts/niri/timeout.sh`.

<p align="center"><img src=".github/assets/divider.svg" width="100%" alt=""></p>

<div align="center"><code>Special thanks to all the dots I have stolen over the years.</code></div>
