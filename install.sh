#!/usr/bin/env bash
# Dotfiles installer (Arch Linux).
#
#   ./install.sh all [WALLPAPER]  everything below, in order
#   ./install.sh packages         install packages from pacman/installed.list
#   ./install.sh link             symlink every package folder into $HOME (GNU stow)
#   ./install.sh hooks            git post-commit hook + pacman hook (needs sudo)
#   ./install.sh pacman-hook      only (re)install the pacman hook
#   ./install.sh theme [WALLPAPER] generate color files with wallust (update-theme)
#   ./install.sh services         reload systemd user units and list them

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES"

# Top-level folders that are not stow packages
NOT_PACKAGES=(pacman)

info() { printf '\033[1;33m==>\033[0m %s\n' "$*"; }

install_packages() {
    info "Installing packages from pacman/installed.list"
    local repo aur
    # installed.list also holds AUR packages; split by what the sync repos know
    repo=$(comm -12 <(sort -u pacman/installed.list) <(pacman -Slq | sort -u))
    aur=$(comm -23 <(sort -u pacman/installed.list) <(pacman -Slq | sort -u))

    # shellcheck disable=SC2086
    sudo pacman -S --needed $repo

    if [ -n "$aur" ]; then
        local helper=""
        for h in paru yay; do command -v "$h" >/dev/null && { helper=$h; break; }; done
        if [ -n "$helper" ]; then
            info "Installing AUR packages with $helper"
            # shellcheck disable=SC2086
            "$helper" -S --needed $aur
        else
            info "No AUR helper found; install these manually:"
            echo "$aur" | column
        fi
    fi
}

link_packages() {
    command -v stow >/dev/null || { echo "stow is not installed" >&2; exit 1; }
    info "Linking dotfiles into $HOME"
    local pkg failed=()
    # Only folders tracked by git, so untracked experiments are never linked
    for pkg in $(git ls-files | cut -d/ -f1 | sort -u); do
        [ -d "$pkg" ] || continue
        [[ " ${NOT_PACKAGES[*]} " == *" $pkg "* ]] && continue
        if stow --restow --target="$HOME" "$pkg"; then
            echo "  $pkg"
        else
            failed+=("$pkg")
        fi
    done
    if [ ${#failed[@]} -gt 0 ]; then
        info "Not linked (real files already in \$HOME, see warnings above): ${failed[*]}"
        info "Compare them with the repo, then move them away or run: stow --adopt <pkg>"
        return 1
    fi
}

install_git_hook() {
    info "Installing git post-commit hook (squashes repeated unpushed commits)"
    ln -sfn ../../local-bin/.local/bin/git-hook-post-commit-squash-same-consecutive \
        "$DOTFILES/.git/hooks/post-commit"
}

install_pacman_hook() {
    info "Installing pacman hook (keeps pacman/installed.list up to date)"
    sudo mkdir -p /etc/pacman.d/hooks
    sed -e "s|@USER@|$USER|g" -e "s|@DOTFILES@|$DOTFILES|g" pacman/save-installed.hook.in \
        | sudo tee /etc/pacman.d/hooks/save-installed.hook >/dev/null
}

generate_theme() {
    info "Generating theme colors"
    "$DOTFILES/local-bin/.local/bin/update-theme" "$@"
}

reload_services() {
    info "Reloading systemd user units"
    systemctl --user daemon-reload
    echo "Available units (enable with: systemctl --user enable --now <unit>):"
    ls systemd-user/.config/systemd/user/ | sed 's/^/  /'
}

case "${1:-}" in
    all)
        shift
        install_packages
        link_packages
        install_git_hook
        install_pacman_hook
        generate_theme "$@" || info "Theme not generated: run ./install.sh theme WALLPAPER"
        reload_services
        ;;
    packages)    install_packages ;;
    link)        link_packages ;;
    hooks)       install_git_hook; install_pacman_hook ;;
    pacman-hook) install_pacman_hook ;;
    theme)       shift; generate_theme "$@" ;;
    services)    reload_services ;;
    *)
        sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
        exit 1
        ;;
esac
