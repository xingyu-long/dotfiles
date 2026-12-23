# Brewfile - installed by `chezmoi apply` via `brew bundle`
#
#   brew bundle check --file=Brewfile     # what is missing?
#   brew bundle --file=Brewfile           # install everything
#   brew bundle list --file=Brewfile      # list entries

# Shell
brew "sheldon"          # plugin manager (home/dot_config/sheldon/plugins.toml)
brew "starship"         # prompt (home/dot_config/starship/starship.toml)
brew "fzf"
brew "chezmoi"          # dotfiles manager (this repo)

# Editor and git
brew "neovim"
brew "tree-sitter-cli"  # needed by LazyVim v15
brew "lazygit"
brew "git-delta"        # pager used by lazygit

# General tools
brew "gnupg"
brew "node"
brew "ripgrep"
brew "tree"
brew "uv"
brew "wget"

# macOS apps and fonts (casks do not exist on Linux)
if OS.mac?
  cask "font-jetbrains-mono-nerd-font"
  cask "rex-app"        # terminal + multiplexer (home/dot_config/rex/init.lua)
  brew "mole"
end
