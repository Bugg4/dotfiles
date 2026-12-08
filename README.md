# Bugg4's Dotfiles

![screenshot](/screen.png)

Arch Linux + Hyprland (Lua config), with a Quickshell bar and colors generated from the wallpaper by wallust.

| Area | Tools |
| --- | --- |
| Compositor | Hyprland, hyprpaper, hyprsunset |
| Bar | Quickshell (`quickshell/`) |
| Theme | wallust templates → Hyprland, Quickshell, dunst, alacritty, ghostty, fuzzel, micro |
| Terminal / launcher | alacritty, ghostty, fuzzel |
| Notifications | dunst |
| Scripts | `local-bin/.local/bin` (linked to `~/.local/bin`) |

## Layout

Each top-level folder is a [GNU stow](https://www.gnu.org/software/stow/) package that mirrors `$HOME`,
e.g. `hyprland/.config/hypr/` → `~/.config/hypr/`. `pacman/` is not a package; it holds the
installed package list and the pacman hook that keeps it updated.

## Install

```sh
git clone https://github.com/Bugg4/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh all ~/wallpapers/some-wallpaper.png
```

`./install.sh` with no arguments lists the individual steps (`packages`, `link`, `hooks`, `theme`, `services`).
AUR packages are installed with paru or yay if present, otherwise they are listed.

## Theme

Color files (`Colors.qml`, `hyprland_colors.lua`, `dunstrc`, `*.colors.*`, …) are generated and not
tracked. Regenerate them, and change wallpaper, with:

```sh
update-theme ~/wallpapers/some-wallpaper.png   # or no argument to reapply the last one
```

Templates live in `wallust/.config/wallust/templates`. Requires wallust 4 (`wallust-git`).

## Notes

- Fonts: Noto Sans and a Nerd Font (the bar uses `NotoSansM Nerd Font Mono`).
- `pacman/save-installed.hook.in` is rendered into `/etc/pacman.d/hooks` by `./install.sh hooks`; after each
  pacman transaction it updates and commits `pacman/installed.list`. The git post-commit hook squashes
  repeated unpushed commits with the same message.
