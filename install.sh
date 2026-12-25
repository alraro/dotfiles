#!/usr/bin/env bash
#
# dotfiles bootstrap — Ubuntu only.
#
#   curl -fsSL https://raw.githubusercontent.com/alraro/dotfiles/main/install.sh | bash
#
# Idempotent: run it as many times as you like. It installs whatever is
# missing, clones the repo if needed and (re)links every config package
# into $HOME with GNU Stow. Nothing that is already in place is touched.

set -euo pipefail

REPO_URL="https://github.com/alraro/dotfiles.git"     # clone: works without SSH keys
REPO_PUSH_URL="git@github.com:alraro/dotfiles.git"    # push: over SSH
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/projects/dotfiles}"

# Optional private config (work presets...). Skipped if it cannot be cloned:
# set it empty (PRIVATE_REPO_URL= ./install.sh) or to your own repo.
PRIVATE_REPO_URL="${PRIVATE_REPO_URL-git@github.com:alraro/dotfiles-private.git}"
PRIVATE_DIR="${DOTFILES_PRIVATE_DIR:-$HOME/projects/dotfiles-private}"

# System packages (apt).
APT_PACKAGES=(
  git
  curl
  stow          # symlinks each config package into $HOME
  ghostty       # terminal emulator
  gitleaks      # secret scanner used by the pre-commit hook
  ripgrep       # fast grep (rg)
  fd-find       # fast find (binary: fdfind)
  build-essential # gcc, g++, make; Rust also needs the linker
  clangd-22     # C/C++ language server; VS Code needs "clangd.path": "/usr/bin/clangd-22"
  fish          # interactive shell, launched by Ghostty
  starship      # prompt
  zoxide        # smarter cd (z)
  eza           # modern ls
  bat           # cat with syntax highlighting (binary: batcat)
  fzf           # fuzzy finder (Ctrl+R, Ctrl+T)
  tealdeer      # tldr: short, example-based man pages
  git-delta     # pretty git diffs (pager configured in git/)
  btop          # system monitor
  du-dust       # dust: disk usage per folder (modern du)
  duf           # free space per disk (modern df)
  tmux          # terminal tabs of `preset`
  zenity        # preset picker (Super+W)
  libnotify-bin # notify-send, for "preset ready"
  fontconfig
  xz-utils
)

# Config packages: top-level folders of this repo, each one mirroring $HOME.
# e.g. tmux/.config/tmux/tmux.conf  ->  ~/.config/tmux/tmux.conf
STOW_PACKAGES=(
  ghostty
  fish
  starship
  git
  tmux
  presets
)

# Super+W opens the preset picker.
PRESET_KEYBINDING="<Super>w"

NERD_FONT="JetBrainsMono"
NERD_FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/${NERD_FONT}.tar.xz"

# ---------------------------------------------------------------------------

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m ✓\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m ✗\033[0m %s\n' "$*" >&2; exit 1; }

check_os() {
  [[ -r /etc/os-release ]] || die "Cannot detect the OS."
  # shellcheck disable=SC1091
  . /etc/os-release
  [[ "${ID:-}" == "ubuntu" ]] || die "This script only supports Ubuntu (found: ${ID:-unknown})."
  ok "Ubuntu ${VERSION_ID:-}"
}

install_apt_packages() {
  info "System packages"
  local missing=()
  for pkg in "${APT_PACKAGES[@]}"; do
    dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed" \
      || missing+=("$pkg")
  done
  if ((${#missing[@]})); then
    info "Installing: ${missing[*]}"
    sudo apt-get update -qq
    # --no-install-recommends: only what is listed above, no surprise extras.
    sudo apt-get install -y --no-install-recommends "${missing[@]}"
  fi
  ok "All system packages present"
}

clone_repo() {
  info "Repository"
  if [[ -d "$DOTFILES_DIR/.git" ]]; then
    ok "Already at $DOTFILES_DIR"
  else
    mkdir -p "$(dirname "$DOTFILES_DIR")"
    git clone "$REPO_URL" "$DOTFILES_DIR"
    ok "Cloned into $DOTFILES_DIR"
  fi
  git -C "$DOTFILES_DIR" remote set-url --push origin "$REPO_PUSH_URL"
  ok "Push over SSH"
  # Secret-scanning pre-commit hook.
  git -C "$DOTFILES_DIR" config core.hooksPath .githooks
  ok "Pre-commit hook configured"
}

link_private() {
  info "Private repo"
  if [[ ! -d "$PRIVATE_DIR/.git" ]]; then
    if [[ -z "$PRIVATE_REPO_URL" ]]; then
      ok "Skipped (no PRIVATE_REPO_URL)"
      return
    fi
    # BatchMode: no password prompt, just skip when there is no access.
    if ! GIT_SSH_COMMAND="ssh -o BatchMode=yes" \
        git clone -q "$PRIVATE_REPO_URL" "$PRIVATE_DIR" 2>/dev/null; then
      ok "Skipped (cannot clone $PRIVATE_REPO_URL)"
      return
    fi
    ok "Cloned into $PRIVATE_DIR"
  fi
  # Every top-level folder is a Stow package, like in this repo.
  local dir
  for dir in "$PRIVATE_DIR"/*/; do
    [[ -d "$dir" ]] || continue
    stow --dir="$PRIVATE_DIR" --target="$HOME" --no-folding --restow "$(basename "$dir")"
    ok "$(basename "$dir") (private)"
  done
}

install_rust() {
  info "Rust"
  # rustup may not be in PATH yet: a fresh install only affects new shells.
  local rustup="$HOME/.cargo/bin/rustup"
  [[ -x "$rustup" ]] || rustup="$(command -v rustup || true)"
  if [[ -z "$rustup" ]]; then
    curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y
    rustup="$HOME/.cargo/bin/rustup"
  fi
  # Language server and the std sources it needs. No-op when already there.
  "$rustup" component add rust-analyzer rust-src
  ok "Toolchain and rust-analyzer"
}

install_font() {
  info "Fonts"
  if fc-list | grep -qi "${NERD_FONT} Nerd Font"; then
    ok "${NERD_FONT} Nerd Font already installed"
    return
  fi
  local dest="$HOME/.local/share/fonts/${NERD_FONT}NerdFont" tmp
  tmp="$(mktemp -d)"
  curl -fsSL "$NERD_FONT_URL" -o "$tmp/font.tar.xz"
  mkdir -p "$dest"
  tar -xJf "$tmp/font.tar.xz" -C "$dest"
  rm -rf "$tmp"
  fc-cache -f >/dev/null
  ok "${NERD_FONT} Nerd Font installed"
}

link_configs() {
  info "Config links"
  if ((${#STOW_PACKAGES[@]} == 0)); then
    ok "Nothing to link yet"
    return
  fi
  for pkg in "${STOW_PACKAGES[@]}"; do
    # --no-folding: link individual files, so runtime state (packages,
    # caches) is written to a real ~/.config/... directory, not the repo.
    stow --dir="$DOTFILES_DIR" --target="$HOME" --no-folding --restow "$pkg"
    ok "$pkg"
  done
}

set_default_terminal() {
  info "Default terminal"
  # Ctrl+Alt+T runs xdg-terminal-exec, which reads these lists (first match wins).
  local f
  for f in xdg-terminals.list ubuntu-xdg-terminals.list \
           gnome-xdg-terminals.list GNOME-xdg-terminals.list; do
    printf 'com.mitchellh.ghostty.desktop\n' > "$HOME/.config/$f"
  done
  ok "Ghostty"
}

setup_presets() {
  info "Presets"
  fish -c 'preset sync'
  ok "App grid entries for ~/.config/presets"

  command -v gsettings >/dev/null || { ok "No GNOME: skipped the shortcut"; return; }
  local schema="org.gnome.settings-daemon.plugins.media-keys"
  local path="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/preset/"
  local list
  list="$(gsettings get "$schema" custom-keybindings)"
  if [[ "$list" != *"'$path'"* ]]; then
    if [[ "$list" == "@as []" || "$list" == "[]" ]]; then
      list="['$path']"
    else
      list="${list%]}, '$path']"
    fi
    gsettings set "$schema" custom-keybindings "$list"
  fi
  local key="$schema.custom-keybinding:$path"
  gsettings set "$key" name "Preset picker"
  gsettings set "$key" command "fish -c preset"
  gsettings set "$key" binding "$PRESET_KEYBINDING"
  ok "Shortcut ${PRESET_KEYBINDING}"
}

configure_gnome() {
  info "GNOME"
  command -v gsettings >/dev/null || { ok "No GNOME: skipped"; return; }
  # Dock and Alt+Tab show only the current workspace's windows, so clicking
  # an app never jumps to another workspace (it opens a window here instead).
  gsettings set org.gnome.shell.extensions.dash-to-dock isolate-workspaces true
  gsettings set org.gnome.shell.app-switcher current-workspace-only true
  ok "Dock and Alt+Tab per workspace"
}

update_tldr() {
  info "tldr pages"
  tldr --update >/dev/null
  ok "Cache updated"
}

main() {
  check_os
  install_apt_packages
  update_tldr
  clone_repo
  install_rust
  install_font
  link_configs
  link_private
  set_default_terminal
  configure_gnome
  setup_presets
  info "Done."
}

main "$@"
