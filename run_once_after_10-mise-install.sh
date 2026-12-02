#!/bin/sh
set -eu

mise install

# Editor language servers (helix: python via uv tools, web via npm)
mise exec -- uv tool install ruff ty 2>/dev/null || true

mise exec -- npm i -g typescript typescript-language-server \
  @vue/language-server @biomejs/biome \
  @tailwindcss/language-server vscode-langservers-extracted

# Stable path for @vue/typescript-plugin (see helix languages.toml)
ln -sfn "$(mise exec -- npm root -g)" "$HOME/.local/node_modules"


#   CHSH                   - 'no' means the installer will not change the default shell (default: yes)
#   RUNZSH                 - 'no' means the installer will not run zsh after the install (default: yes)
#   KEEP_ZSHRC             - 'yes' means the installer will not replace an existing .zshrc (default: no)
#
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  ZSH= CHSH=no RUNZSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ]; then
  git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
fi
