# Terminal Setup

A personal reference repo for bash/terminal commands, shell configuration, and environment setup across macOS and Linux.

## Purpose

This repo is a knowledge base for:
- Shell commands and one-liners for daily use
- Terminal environment setup (bash, zsh, oh-my-zsh, p10k, dotfiles)
- Tool installation and configuration (brew, apt, nvm, cargo, uv, etc.)
- Useful aliases, functions, and scripts
- Cross-platform tips (macOS + Linux)
- Linux server/dev machine setup and administration

## How to Use This Repo

- Ask Claude about any bash/terminal command, syntax, or setup task
- Claude should provide concise, copy-pasteable commands
- **Always show both macOS and Linux variants** when commands differ between platforms
- When a command is the same on both, just show it once
- When saving commands/scripts, use markdown files organized by topic

## Conventions

- Files use `.md` format with fenced code blocks (` ```bash `)
- Organize by topic: one file per subject area (e.g., `git.md`, `networking.md`, `package-managers.md`)
- Each command entry should include: the command, a one-line description, and an example if non-obvious
- When commands differ by OS, use labeled sections:
  ```
  **macOS:**
  ```bash
  brew install ripgrep
  ```
  **Linux (Debian/Ubuntu):**
  ```bash
  sudo apt install ripgrep
  ```
  ```
- Keep it practical -- no theory dumps, just working commands

## Target Platforms

### macOS (primary dev machine)
- macOS (Darwin 25.3.0, Apple Silicon)
- Shell: zsh with oh-my-zsh + powerlevel10k
- Package manager: Homebrew

### Linux
- Debian/Ubuntu (apt) -- primary Linux target
- Also cover RHEL/Fedora (dnf) and Arch (pacman) when relevant
- Shell: bash (default) or zsh
- Note systemd vs non-systemd differences when applicable

### Shared Tools
- Node: nvm
- Python: uv / conda
- Rust: rustup/cargo
- Editor: Cursor / VS Code

## Response Style

- Lead with the command, then explain briefly
- Use `bash` code blocks for all commands
- Flag destructive commands with a warning
- Flag commands that require `sudo` or root
- Note platform differences clearly (macOS vs Linux)
- Prefer POSIX-compatible commands when possible for portability
- When multiple approaches exist, show the simplest first
- For Linux package installs, default to apt but mention alternatives
