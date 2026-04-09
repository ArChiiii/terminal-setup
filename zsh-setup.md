# Zsh + Oh My Zsh + Powerlevel10k Setup

Complete setup guide for zsh with oh-my-zsh, powerlevel10k theme, and 5 essential plugins.

## Prerequisites

**macOS:**
```bash
# zsh is the default shell on macOS -- nothing to install
zsh --version
```

**Linux (Debian/Ubuntu):**
```bash
sudo apt update && sudo apt install -y zsh git curl
chsh -s $(which zsh)
# Log out and back in for the shell change to take effect
```

---

## 1. Install Oh My Zsh

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

---

## 2. Install Powerlevel10k Theme

### Install Nerd Font (required for icons)

**macOS:**
```bash
brew install --cask font-meslo-lg-nerd-font
```

**Linux:**
```bash
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
curl -fLO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Meslo.tar.xz
tar -xf Meslo.tar.xz
rm Meslo.tar.xz
fc-cache -fv
```

> Set your terminal font to **MesloLGS Nerd Font** (or **MesloLGS NF**) in your terminal preferences.

### Install the theme

```bash
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
```

Set in `~/.zshrc`:
```bash
ZSH_THEME="powerlevel10k/powerlevel10k"
```

Run the configuration wizard:
```bash
p10k configure
```

---

## 3. Install 5 Plugins

### Plugin 1: zsh-autosuggestions
Fish-like autosuggestions as you type. Suggests commands from history.

```bash
git clone https://github.com/zsh-users/zsh-autosuggestions \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
```

### Plugin 2: zsh-syntax-highlighting
Real-time syntax highlighting in the terminal. Valid commands turn green, errors turn red.

```bash
git clone https://github.com/zsh-users/zsh-syntax-highlighting \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
```

### Plugin 3: zsh-z
Smart directory jumping -- tracks your most-visited directories and lets you jump with `z <partial-name>`.

```bash
git clone https://github.com/agkozak/zsh-z \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-z
```

Usage:
```bash
cd ~/Documents/archii/terminal-setup   # visit a directory
# ... later, from anywhere:
z terminal     # jumps to ~/Documents/archii/terminal-setup
z archii       # also works with partial matches
```

### Plugin 4: zsh-completions
Additional completion definitions for many CLI tools (docker, brew, cargo, etc.).

```bash
git clone https://github.com/zsh-users/zsh-completions \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-completions
```

> Note: Also add this line **before** `source $ZSH/oh-my-zsh.sh` in `~/.zshrc`:
> ```bash
> fpath+=${ZSH_CUSTOM:-${ZSH:-~/.oh-my-zsh}/custom}/plugins/zsh-completions/src
> ```

### Plugin 5: you-should-use
Reminds you of existing aliases when you type the full command. Helps you learn your own aliases.

```bash
git clone https://github.com/MichaelAquilina/zsh-you-should-use \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/you-should-use
```

Usage example:
```
$ git status
Found existing alias for "git status". You should use: "gst"
```

---

## 4. Configure .zshrc

Add all 5 plugins to the `plugins` array in `~/.zshrc`:

```bash
plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-z
  zsh-completions
  you-should-use
)
```

### Full recommended .zshrc additions

```bash
# -- Powerlevel10k instant prompt (keep at top of .zshrc) --
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# -- Oh My Zsh config --
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

# -- Plugins --
plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-z
  zsh-completions
  you-should-use
)

# zsh-completions: add to fpath before sourcing omz
fpath+=${ZSH_CUSTOM:-${ZSH:-~/.oh-my-zsh}/custom}/plugins/zsh-completions/src

source $ZSH/oh-my-zsh.sh

# -- Powerlevel10k config --
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
```

### Optional tuning

```bash
# Autosuggestion highlight color (default is hard to see on some terminals)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#808080"

# Syntax highlighting: enable additional highlighters
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern)

# you-should-use: show message before command output (not after)
export YSU_MESSAGE_POSITION="before"
```

---

## 5. Apply Changes

```bash
source ~/.zshrc
# or just open a new terminal
```

---

## Quick Reference

| Plugin | What it does | Key command |
|---|---|---|
| zsh-autosuggestions | Ghost-text suggestions from history | `→` to accept |
| zsh-syntax-highlighting | Color-codes commands as you type | Automatic |
| zsh-z | Jump to frequent directories | `z <name>` |
| zsh-completions | Extra tab completions for CLI tools | `Tab` |
| you-should-use | Reminds you of existing aliases | Automatic |

---

## Updating Plugins

Update all custom plugins at once:

```bash
for plugin in ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/*/; do
  if [ -d "$plugin/.git" ]; then
    echo "Updating $(basename $plugin)..."
    git -C "$plugin" pull
  fi
done
```

Update powerlevel10k:
```bash
git -C ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k pull
```
