# Static Rice

A self-contained, static HyDE-derived rice for Hyprland 0.57+ on an ASUS ROG
Zephyrus G14 (AMD Ryzen 6000 + Radeon, 2560x1600 16:10 panel). No wallbash,
no theme switcher, no `hyde-shell` at runtime.

## Preview

![waybar](screenshots/waybar-clean.png)

## What is included

- Hyprland Lua config: monitors, animations, window/layer rules, keybinds, env,
  startup/shutdown.
- Waybar with the full module set and the clean "islands" style (plus the old
  neon style).
- Kitty, rofi (style 1), dunst, hyprlock, hypridle, wlogout.
- Clipboard (`cliphist` + `wl-clip-persist`), wallpaper (`awww`).
- Polkit agent, nm-applet, blueman, udiskie startup.
- GTK Catppuccin-Macchiato theme, Qt5ct/Qt6ct, Kvantum.
- Screenshot, opacity, update, keybind-sheet and notification helpers.

## Structure

```text
.
├── home/
│   ├── .config/                 # mirrors ~/.config
│   └── .local/share/static-rice/ # data, scripts, assets, theme
├── scripts/                     # test/audit/teardown (not installed)
├── screenshots/
├── docs/
├── install.sh
├── uninstall.sh
├── deps.txt
├── CREDITS.md
├── LICENSE
└── .gitignore
```

Paths in the installed config use `$HOME`, `$XDG_CONFIG_HOME`,
`$XDG_DATA_HOME` and `$STATIC_RICE_DATA` / `$STATIC_RICE_CONFIG`, so cloning
into another user account does not require editing files.

## Install

Review `install.sh` first. It backs up existing files, then copies `home/` into
the current XDG directories.

```bash
./install.sh
```

Install dependencies listed in `deps.txt`. Fonts, icon theme and cursor are
not bundled; install them separately.

## Test in parallel (nested)

From inside a running Hyprland session:

```bash
bash scripts/test-parallel.sh
```

This starts a nested Hyprland in a separate D-Bus session, with a 1100x700
preview at scale 1, and skips hypridle (system-wide suspend). It does not touch
`~/.config`.

- Exit: `SUPER + DELETE` inside the nested window.
- Emergency: `bash scripts/teardown.sh`.
- Safe test keys: click the preview, press `SUPER + SHIFT + F12`, then use
  unmodified keys (`t` kitty, `a` rofi, `n` notification, `l` lock preview,
  `o/i/r` opacity up/down/reset…).
- Control from outside: `bash scripts/preview-actions.sh status|kitty|rofi|...`.

Validate without a compositor:

```bash
bash scripts/test-components.sh
bash scripts/test-components.sh --with-waybar
bash scripts/verify-static.sh
```

## Waybar styles

- Default: clean islands (`home/.config/waybar/style.css`).
- Old neon pills: `home/.config/waybar/style-neon.css`.
- Choose a style for the test session:

```bash
STATIC_RICE_WAYBAR_STYLE="$PWD/home/.config/waybar/style-neon.css" \
  bash scripts/test-parallel.sh
```

## Restore

The installer writes timestamped pre-install archives under:

```text
${XDG_STATE_HOME:-$HOME/.local/state}/static-rice-backups/
```

Restore one with `tar -xzPf <archive>` (the archive stores absolute paths). `uninstall.sh --yes` also creates a
backup before removing only the files listed in its manifest.

## Credits / license

GPL-3.0. See `LICENSE` and `CREDITS.md` (HyDE, Catppuccin).

## Wallpaper

`home/.local/share/static-rice/assets/wallpaper.jpg` is an original
3840x2400 illustration made for this repository (no existing franchise or
character). It is distributed under the same GPL-3.0 license as the rest of
the rice. The rofi background images are derived from it; rebuild them after
changing the wallpaper:

```bash
bash scripts/make-wallpaper-assets.sh            # uses assets/wallpaper.jpg
bash scripts/make-wallpaper-assets.sh my-wall.jpg  # or any 16:10 image
```

`awww` sets it with `--resize crop`, so any aspect ratio works, but 16:10
(3840x2400) fills the panel without cropping.

## Before publishing publicly

- `screenshots/waybar-clean.png` is sanitized (Wi-Fi SSID and OpenRouter
  balance are blurred). Replace it with your own preview if you change the
  wallpaper.
- This rice is derived from HyDE (GPL-3.0); keep `LICENSE` and `CREDITS.md`.

