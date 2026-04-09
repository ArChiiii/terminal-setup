#!/usr/bin/env bash
# ============================================================================
# setup-zsh.sh — Portable Zsh + Oh My Zsh + Powerlevel10k + Plugins installer
# ============================================================================
# Audits the current system and installs only what's missing.
# Safe to re-run — skips components that are already installed.
#
# Usage:
#   bash setup-zsh.sh          # interactive (prompts before each step)
#   bash setup-zsh.sh --auto   # non-interactive (installs everything missing)
#   bash setup-zsh.sh --audit  # audit only, no changes
#
# Supports: macOS (Homebrew), Debian/Ubuntu (apt), Fedora/RHEL (dnf), Arch (pacman)
# Compatible with bash 3.2+ (macOS default)
# ============================================================================

set -eo pipefail

# ---------------------------------------------------------------------------
# Config (bash 3.2 compatible — no associative arrays)
# ---------------------------------------------------------------------------
AUTO_MODE=false
if [ "${1:-}" = "--auto" ]; then AUTO_MODE=true; fi

ZSH_DIR="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$ZSH_DIR/custom}"

NERD_FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Meslo.tar.xz"

# Plugins: parallel arrays (bash 3.2 compatible)
PLUGIN_NAMES=(
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-z
  zsh-completions
  you-should-use
)
PLUGIN_URLS=(
  "https://github.com/zsh-users/zsh-autosuggestions"
  "https://github.com/zsh-users/zsh-syntax-highlighting"
  "https://github.com/agkozak/zsh-z"
  "https://github.com/zsh-users/zsh-completions"
  "https://github.com/MichaelAquilina/zsh-you-should-use"
)

P10K_REPO="https://github.com/romkatv/powerlevel10k"

DESIRED_PLUGINS="git zsh-autosuggestions zsh-syntax-highlighting zsh-z zsh-completions you-should-use"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

ok()   { printf "${GREEN}[OK]${NC} %s\n" "$1"; }
skip() { printf "${BLUE}[SKIP]${NC} %s — already installed\n" "$1"; }
info() { printf "${YELLOW}[INFO]${NC} %s\n" "$1"; }
err()  { printf "${RED}[ERROR]${NC} %s\n" "$1"; }

confirm() {
  if $AUTO_MODE; then return 0; fi
  printf "${YELLOW}[?]${NC} %s [Y/n] " "$1"
  read -r ans
  case "$ans" in
    ''|[Yy]*) return 0 ;;
    *) return 1 ;;
  esac
}

detect_os() {
  case "$OSTYPE" in
    darwin*) echo "macos" ;;
    linux*)
      if [ -f /etc/os-release ]; then
        . /etc/os-release
        case "$ID" in
          ubuntu|debian|pop|linuxmint|elementary) echo "debian" ;;
          fedora|rhel|centos|rocky|alma)          echo "fedora" ;;
          arch|manjaro|endeavouros)               echo "arch"   ;;
          *)                                      echo "unknown" ;;
        esac
      else
        echo "unknown"
      fi
      ;;
    *) echo "unknown" ;;
  esac
}

detect_pkg_manager() {
  case "$1" in
    macos)  echo "brew" ;;
    debian) echo "apt" ;;
    fedora) echo "dnf" ;;
    arch)   echo "pacman" ;;
    *)      echo "unknown" ;;
  esac
}

# Portable sed -i (macOS requires '' after -i, Linux doesn't)
sed_inplace() {
  if [ "$(detect_os)" = "macos" ]; then
    sed -i '' "$@"
  else
    sed -i "$@"
  fi
}

# ---------------------------------------------------------------------------
# Checks
# ---------------------------------------------------------------------------
check_zsh()    { command -v zsh >/dev/null 2>&1; }
check_git()    { command -v git >/dev/null 2>&1; }
check_curl()   { command -v curl >/dev/null 2>&1; }
check_omz()    { [ -d "$HOME/.oh-my-zsh" ]; }
check_p10k()   { [ -d "$ZSH_CUSTOM_DIR/themes/powerlevel10k" ]; }
check_plugin() { [ -d "$ZSH_CUSTOM_DIR/plugins/$1" ]; }

check_nerd_font() {
  if [ "$(detect_os)" = "macos" ]; then
    ls ~/Library/Fonts/*Meslo*Nerd* >/dev/null 2>&1 || \
    ls /Library/Fonts/*Meslo*Nerd* >/dev/null 2>&1 || \
    brew list --cask font-meslo-lg-nerd-font >/dev/null 2>&1
  else
    fc-list 2>/dev/null | grep -qi "meslo.*nerd" 2>/dev/null
  fi
}

zshrc_has_plugin() {
  grep -qE "plugins=\(.*$1" "$HOME/.zshrc" 2>/dev/null || \
  grep -qE "^[[:space:]]+$1[[:space:]]*$" "$HOME/.zshrc" 2>/dev/null
}

# ---------------------------------------------------------------------------
# Installers
# ---------------------------------------------------------------------------
install_prerequisites() {
  local os="$1" pkg="$2"
  local need_zsh=false need_git=false need_curl=false
  local pkgs=""

  check_zsh  || { need_zsh=true; pkgs="$pkgs zsh"; }
  check_git  || { need_git=true; pkgs="$pkgs git"; }
  check_curl || { need_curl=true; pkgs="$pkgs curl"; }

  if [ -z "$pkgs" ]; then
    skip "Prerequisites (zsh, git, curl)"
    return
  fi

  info "Need to install:$pkgs"

  case "$pkg" in
    brew)   brew install $pkgs ;;
    apt)    sudo apt update && sudo apt install -y $pkgs ;;
    dnf)    sudo dnf install -y $pkgs ;;
    pacman) sudo pacman -Sy --noconfirm $pkgs ;;
    *)      err "Unknown package manager. Install$pkgs manually."; exit 1 ;;
  esac
  ok "Prerequisites installed"
}

set_default_shell() {
  if [ "$(basename "$SHELL")" = "zsh" ]; then
    skip "Default shell is already zsh"
    return
  fi
  if confirm "Set zsh as default shell?"; then
    chsh -s "$(which zsh)"
    ok "Default shell set to zsh (log out and back in to take effect)"
  fi
}

install_omz() {
  if check_omz; then
    skip "Oh My Zsh"
    return
  fi
  if confirm "Install Oh My Zsh?"; then
    RUNZSH=no KEEP_ZSHRC=yes \
      sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    ok "Oh My Zsh installed"
  fi
}

install_nerd_font() {
  if check_nerd_font; then
    skip "MesloLGS Nerd Font"
    return
  fi
  if confirm "Install MesloLGS Nerd Font?"; then
    if [ "$1" = "macos" ]; then
      brew install --cask font-meslo-lg-nerd-font
    else
      mkdir -p ~/.local/share/fonts
      curl -fLo /tmp/Meslo.tar.xz "$NERD_FONT_URL"
      tar -xf /tmp/Meslo.tar.xz -C ~/.local/share/fonts
      rm -f /tmp/Meslo.tar.xz
      fc-cache -fv
    fi
    ok "MesloLGS Nerd Font installed"
    info "Set your terminal font to 'MesloLGS Nerd Font' in terminal preferences"
  fi
}

install_p10k() {
  if check_p10k; then
    skip "Powerlevel10k theme"
    return
  fi
  if confirm "Install Powerlevel10k theme?"; then
    git clone --depth=1 "$P10K_REPO" \
      "$ZSH_CUSTOM_DIR/themes/powerlevel10k"
    ok "Powerlevel10k installed"
  fi
}

install_plugin() {
  local name="$1" url="$2"
  if check_plugin "$name"; then
    skip "Plugin: $name"
    return
  fi
  if confirm "Install plugin: $name?"; then
    git clone --depth=1 "$url" "$ZSH_CUSTOM_DIR/plugins/$name"
    ok "Plugin: $name installed"
  fi
}

# ---------------------------------------------------------------------------
# .zshrc configuration
# ---------------------------------------------------------------------------
configure_zshrc() {
  local zshrc="$HOME/.zshrc"

  if [ ! -f "$zshrc" ]; then
    info "No .zshrc found — creating from oh-my-zsh template"
    cp "$HOME/.oh-my-zsh/templates/zshrc.zsh-template" "$zshrc"
  fi

  # Set theme to powerlevel10k
  if grep -q 'ZSH_THEME="powerlevel10k/powerlevel10k"' "$zshrc"; then
    skip "Theme already set to powerlevel10k"
  else
    info "Setting ZSH_THEME to powerlevel10k"
    sed_inplace 's|^ZSH_THEME=.*|ZSH_THEME="powerlevel10k/powerlevel10k"|' "$zshrc"
    ok "Theme set to powerlevel10k/powerlevel10k"
  fi

  # Check which plugins are missing from the config
  local current_plugins
  current_plugins=$(sed -n '/^plugins=(/,/)/p' "$zshrc" | tr '\n' ' ')

  local missing=""
  for p in $DESIRED_PLUGINS; do
    if ! echo "$current_plugins" | grep -qw "$p"; then
      missing="$missing $p"
    fi
  done

  if [ -z "$missing" ]; then
    skip "All plugins already in .zshrc plugins=()"
  else
    info "Adding missing plugins to .zshrc:$missing"
    # Remove existing plugins block and rebuild
    local tmp_file
    tmp_file=$(mktemp)
    awk '
      /^plugins=\(/ {
        if (/\)/) { next }
        in_plugins=1; next
      }
      in_plugins && /\)/ { in_plugins=0; next }
      in_plugins { next }
      { print }
    ' "$zshrc" > "$tmp_file"

    # Find insertion point: before "source $ZSH/oh-my-zsh.sh"
    local insert_line
    insert_line=$(grep -n 'source.*oh-my-zsh.sh' "$tmp_file" | head -1 | cut -d: -f1)

    if [ -n "$insert_line" ]; then
      local head_end=$((insert_line - 1))
      {
        head -n "$head_end" "$tmp_file"
        echo 'plugins=('
        echo '  git'
        echo '  zsh-autosuggestions'
        echo '  zsh-syntax-highlighting'
        echo '  zsh-z'
        echo '  zsh-completions'
        echo '  you-should-use'
        echo ')'
        echo ''
        tail -n +"$insert_line" "$tmp_file"
      } > "$zshrc"
    else
      # Fallback: append
      cat "$tmp_file" > "$zshrc"
      echo '' >> "$zshrc"
      echo 'plugins=(git zsh-autosuggestions zsh-syntax-highlighting zsh-z zsh-completions you-should-use)' >> "$zshrc"
    fi
    rm -f "$tmp_file"
    ok "Plugins configured in .zshrc"
  fi

  # Add zsh-completions fpath if missing
  if ! grep -q 'zsh-completions/src' "$zshrc"; then
    # Insert before source $ZSH/oh-my-zsh.sh
    local tmp_file
    tmp_file=$(mktemp)
    awk -v line='fpath+=${ZSH_CUSTOM:-${ZSH:-~/.oh-my-zsh}/custom}/plugins/zsh-completions/src' '
      /^source.*oh-my-zsh\.sh/ { print "# zsh-completions: add to fpath"; print line; print "" }
      { print }
    ' "$zshrc" > "$tmp_file"
    mv "$tmp_file" "$zshrc"
    ok "Added zsh-completions fpath"
  else
    skip "zsh-completions fpath already configured"
  fi

  # Add p10k instant prompt if missing
  if ! grep -q 'p10k-instant-prompt' "$zshrc"; then
    local tmp_file
    tmp_file=$(mktemp)
    {
      echo '# Enable Powerlevel10k instant prompt.'
      echo 'if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then'
      echo '  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"'
      echo 'fi'
      echo ''
      cat "$zshrc"
    } > "$tmp_file"
    mv "$tmp_file" "$zshrc"
    ok "Added p10k instant prompt"
  else
    skip "p10k instant prompt already configured"
  fi

  # Add p10k source if missing
  if ! grep -q 'p10k.zsh' "$zshrc"; then
    echo '' >> "$zshrc"
    echo '# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.' >> "$zshrc"
    echo '[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh' >> "$zshrc"
    ok "Added p10k source line"
  else
    skip "p10k source already configured"
  fi
}

# ---------------------------------------------------------------------------
# Audit / Report
# ---------------------------------------------------------------------------
print_audit() {
  echo ""
  echo "============================================"
  echo "  Zsh Environment Audit Report"
  echo "============================================"
  echo ""

  local os pkg
  os=$(detect_os)
  pkg=$(detect_pkg_manager "$os")

  printf "%-30s %s\n" "OS:" "$os ($OSTYPE)"
  printf "%-30s %s\n" "Package manager:" "$pkg"
  printf "%-30s %s\n" "Zsh version:" "$(zsh --version 2>/dev/null || echo 'not installed')"
  echo ""

  local all_good=true

  check_item() {
    local label="$1" result="$2"
    if [ "$result" = "true" ]; then
      printf "  ${GREEN}✓${NC} %-35s %s\n" "$label" "installed"
    else
      printf "  ${RED}✗${NC} %-35s %s\n" "$label" "MISSING"
      all_good=false
    fi
  }

  echo "Components:"
  check_item "zsh"                  "$(check_zsh && echo true || echo false)"
  check_item "git"                  "$(check_git && echo true || echo false)"
  check_item "Oh My Zsh"           "$(check_omz && echo true || echo false)"
  check_item "Powerlevel10k theme" "$(check_p10k && echo true || echo false)"
  check_item "MesloLGS Nerd Font"  "$(check_nerd_font && echo true || echo false)"

  echo ""
  echo "Plugins (filesystem):"
  local i=0
  while [ $i -lt ${#PLUGIN_NAMES[@]} ]; do
    local name="${PLUGIN_NAMES[$i]}"
    check_item "  $name" "$(check_plugin "$name" && echo true || echo false)"
    i=$((i + 1))
  done

  echo ""
  echo "Shell config (~/.zshrc):"
  if [ -f "$HOME/.zshrc" ]; then
    local theme
    theme=$(grep '^ZSH_THEME=' "$HOME/.zshrc" 2>/dev/null | head -1)
    printf "  Theme: %s\n" "${theme:-not set}"

    echo "  Plugins in config:"
    for name in $DESIRED_PLUGINS; do
      if zshrc_has_plugin "$name"; then
        printf "    ${GREEN}✓${NC} %s\n" "$name"
      else
        printf "    ${RED}✗${NC} %s (not in plugins array)\n" "$name"
        all_good=false
      fi
    done

    if grep -q 'zsh-completions/src' "$HOME/.zshrc"; then
      printf "    ${GREEN}✓${NC} %s\n" "zsh-completions fpath"
    else
      printf "    ${RED}✗${NC} %s\n" "zsh-completions fpath (missing)"
      all_good=false
    fi
  else
    printf "  ${RED}✗${NC} ~/.zshrc not found\n"
    all_good=false
  fi

  echo ""
  if $all_good; then
    printf "${GREEN}All components installed and configured!${NC}\n"
  else
    printf "${YELLOW}Some components are missing. Run this script without --audit to install them.${NC}\n"
  fi
  echo ""
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
main() {
  echo "============================================"
  echo "  Zsh + Oh My Zsh + P10k Setup"
  echo "============================================"
  echo ""

  local os pkg
  os=$(detect_os)
  pkg=$(detect_pkg_manager "$os")

  info "Detected OS: $os | Package manager: $pkg"

  # Audit-only mode
  if [ "${1:-}" = "--audit" ]; then
    print_audit
    exit 0
  fi

  if [ "$pkg" = "unknown" ]; then
    err "Unsupported OS/package manager. Install zsh, git, curl manually, then re-run."
    exit 1
  fi

  echo ""

  # Step-by-step install
  install_prerequisites "$os" "$pkg"
  set_default_shell
  install_omz

  # Re-evaluate after omz install
  ZSH_DIR="${ZSH:-$HOME/.oh-my-zsh}"
  ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$ZSH_DIR/custom}"

  install_nerd_font "$os"
  install_p10k

  local i=0
  while [ $i -lt ${#PLUGIN_NAMES[@]} ]; do
    install_plugin "${PLUGIN_NAMES[$i]}" "${PLUGIN_URLS[$i]}"
    i=$((i + 1))
  done

  configure_zshrc

  echo ""
  echo "============================================"
  echo "  Setup Complete!"
  echo "============================================"
  echo ""

  # Final audit
  print_audit

  info "Run 'p10k configure' to set up your prompt theme"
  info "Open a new terminal or run: exec zsh"
}

main "$@"
