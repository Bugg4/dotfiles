# Session-wide environment. Bash login shells source this from ~/.bash_profile.

# User directories
export SCREENSHOTS_DIR="$HOME/images/screenshots"
export DOCUMENTS_DIR="$HOME/documents"
export DOWNLOADS_DIR="$HOME/downloads"
export KB_ROOT="$HOME/notes" # knowledge base root

# memoryfield-tool semantic search: local llama.cpp embeddings server
# (llama-embed.service, source build linked against system CUDA)
export MEMORYFIELD_EMBED_BASE_URL="http://127.0.0.1:8090/v1"
export MEMORYFIELD_EMBED_MODEL="nomic-embed-text-v1.5"

# XDG base directories. XDG_RUNTIME_DIR is intentionally left to logind.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# Preferred applications. TERM is deliberately not set here; the active
# terminal emulator is responsible for choosing the correct terminal type.
export TERMINAL=alacritty
export VISUAL=code
export EDITOR="$VISUAL"

# Language and user executable locations
export PNPM_HOME="$HOME/.local/share/pnpm"
export BUN_INSTALL="$HOME/.bun"

path_prepend() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1:$PATH" ;;
  esac
}

path_append() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$PATH:$1" ;;
  esac
}

path_prepend "$BUN_INSTALL/bin"
path_prepend "$HOME/.cargo/bin"
path_prepend "$PNPM_HOME"
path_prepend "$HOME/.local/bin"
path_append "$HOME/.lmstudio/bin"
export PATH
unset -f path_prepend path_append

# Hint Electron applications to use Wayland.
export ELECTRON_OZONE_PLATFORM_HINT=wayland

# make flags for parallel builds
# export MAKEFLAGS=-j$(nproc) #disabled for conflict with the building process of nvidia-580xx-utils AUR package

# Automatically launch Hyprland if not running in a graphical environment
if [ -z "${DISPLAY:-}" ] && [ "${XDG_VTNR:-}" = 1 ]; then
  exec start-hyprland
fi
