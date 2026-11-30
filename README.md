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

> [!NOTE]
> Built and tested on **Fedora 44**. The installer only installs packages on Fedora (from
> Fedora's repos plus [Terra](https://terra.fyralabs.com/)). On other distros it prints the
> package list for you to install yourself, then still sets up the configs.

**1. Clone.** `~/dotfiles` is a good spot: the command palette's `dotfiles` entry opens it.

```sh
git clone https://github.com/02bbits/winiri.git ~/dotfiles
cd ~/dotfiles
```

**2. Run the installer.**

```sh
./install.sh
```

It lists every change and waits for a `y` before making it. Answer `n` to skip that step.

- **Terra repo:** offers to enable it if it isn't enabled yet.
- **Lock screen:** if plain `swaylock` is installed, offers to swap it for `swaylock-effects`.
- **Packages:** lists the missing ones and installs them with `dnf`, which shows its own summary and asks again.
- **`wl-gammarelay-rs`:** offers to build it with cargo. It isn't packaged anywhere.
- **Shell:** offers to install oh-my-zsh and the `zsh-syntax-highlighting` plugin that `.zshrc` uses.
- **Configs:** asks about each folder in turn and copies it to `~/.config/<folder>`.
  `zsh/.zshrc` goes to `~/.zshrc`. If something is already there, it is first moved to
  `<name>_bak`, for example `~/.config/niri_bak`, so nothing is overwritten.

**3. Set up your monitors** in `~/.config/niri/monitor.kdl`. It ships empty; `niri msg outputs`
lists your outputs, and `nwg-displays` can write the file for you.

**4. Log out and pick Niri** from your display manager. niri reloads `config.kdl` live after
that, so later edits apply instantly.

<details>
<summary><b>Installing by hand</b></summary>

Every top-level folder is one app's config, named after its folder in `~/.config`. Copy the ones
you want, backing up anything already there:

```sh
for d in niri waybar rofi quickshell; do   # …or any other folders
  [ -e ~/.config/$d ] && mv ~/.config/$d ~/.config/${d}_bak
  cp -r "$d" ~/.config/
done
```

</details>

## Requirements

`install.sh` installs all of these on Fedora; the full list is the `pkgs` array at its top.

- **Desktop:** `niri`, `waybar`, `rofi`, `swaync`, `swayidle`, `wlogout`, `awww` (wallpaper),
  `copyq`, `cliphist`, `fcitx5`, `quickshell` (desktop widgets and the volume/brightness pop-ups),
  `wl-gammarelay-rs` from git (`cargo install --git https://github.com/MaxVerevkin/wl-gammarelay-rs`, dimming below 0%)
- **Lock screen:** `swaylock-effects`, not plain `swaylock`, because the config uses its
  effects options. On Fedora it's in Terra: `sudo dnf swap swaylock swaylock-effects`
- **System:** `brightnessctl`, `ddcutil`, `playerctl`, `wireplumber`, `network-manager-applet`,
  `blueman`, `power-profiles-daemon`
- **Tools the scripts call:** `grim`, `slurp`, `wl-clipboard`, `tesseract`, `zbar`, `jq`, `fzf`, `fd`, `ImageMagick`, `zenity`
- **Shell:** `zsh`, oh-my-zsh with `zsh-syntax-highlighting`, `eza`, `bat`, `zoxide`, `thefuck`
- **Fonts and cursor:** the Inter font, FiraCode Nerd Font,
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
