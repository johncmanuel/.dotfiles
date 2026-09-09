#!/bin/sh
# Based off of: https://github.com/guptarohit/dotfiles/blob/main/install.sh

# Function to check if a command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# use this repo's zshrc file instead of an existing one
remove_existing_zshrc() {
  if [ -f "$HOME/.zshrc" ]; then
    echo "Removing existing .zshrc file..."
    rm "$HOME/.zshrc"
  fi
}

clone_or_pull() {
  repo_url=$1
  directory=$2

  if [ ! -d "$directory" ]; then
    git clone "$repo_url" "$directory" || exit 1
  else
    cd "$directory" && git pull "$repo_url" || exit 1
  fi
}

install_package() {
  if command_exists apt-get; then
    sudo apt-get install -y "$1"
  elif command_exists yum; then
    sudo yum install -y "$1"
  elif command_exists pacman; then
    sudo pacman -S --noconfirm "$1"
  elif command_exists dnf; then
    sudo dnf install -y "$1"
  else
    echo "Unsupported package manager. Please install $1 manually."
    exit 1
  fi
}

install_pkg() {
  if ! command_exists "$1"; then
    echo "Installing $1..."
    install_package "$1"
  else
    echo "$1 is already installed."
  fi
}

install_brew() {
  if command_exists brew; then
    echo "Homebrew is already installed."
    return
  fi
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  echo "eval '$(/opt/homebrew/bin/brew shellenv)'" >>"$HOME/.zprofile"
  eval "$(/opt/homebrew/bin/brew shellenv)"
}

setup_brew_dependencies() {
  if command_exists brew; then
    echo "Installing brew dependencies..."
    brew update
    brew tap homebrew/bundle
    brew tap homebrew/cask-fonts
    brew bundle --file ./Brewfile
  fi
}

setup_agent_harnesses() {
  agent_instructions="$HOME/.dotfiles/AGENTS.md"

  mkdir -p "$HOME/.codex" "$HOME/.claude" "$HOME/.gemini"
  ln -sfn "$agent_instructions" "$HOME/.codex/AGENTS.md"
  ln -sfn "$agent_instructions" "$HOME/.claude/CLAUDE.md"
  ln -sfn "$agent_instructions" "$HOME/.gemini/GEMINI.md"
}

main() {
  echo "Starting installation process..."

  mkdir -p "$HOME/.config"
  remove_existing_zshrc

  # check if OS is a mac. if mac, install brew and setup brew dependencies
  if [ "$(uname)" = "Darwin" ]; then
    echo "Mac OS detected, use brew to install dependencies"
    install_brew
    setup_brew_dependencies
  # else
  #   # not sure if this will work, don't wanna test it rn haha
  #   # TODO: read from a txt or csv file containing pkgs and flatpaks
  #   install_pkg "stow"
  #   install_pkg "git"
  #   install_pkg "neovim"
  fi

  echo "Setup config files with stow"
  cd "$HOME/.dotfiles" || exit 1

  setup_agent_harnesses

  stow stow
  stow zsh
  stow git
  stow fastfetch
  stow nvim
  stow ripgrep

  echo "Installation process completed!"
}

main
