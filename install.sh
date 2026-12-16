#!/bin/sh
# Fallback entry point for tools with their own dotfiles hook (DevPod
# --dotfiles, VS Code "dotfiles.installCommand"). The DCC dev container image
# does not need it: it runs `chezmoi init --apply` itself when DOTFILES_REPO
# is set (see README.md).
set -eu

export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"
if command -v chezmoi >/dev/null 2>&1; then
  chezmoi init --apply --force https://github.com/swordbreaker/dotfiles-bs-dev.git
else
  command -v mise >/dev/null 2>&1 || curl -fsSL https://mise.run | sh
  mise x chezmoi@latest -- chezmoi init --apply --force https://github.com/swordbreaker/dotfiles-bs-dev.git
fi
