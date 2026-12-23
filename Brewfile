# Base packages for this machine (macOS, Apple Silicon).
#   brew bundle --file=~/.dotfiles/Brewfile
# Optional work tools live in Brewfile.work.
#
# Not in Homebrew, install by hand:
#   - oh-my-zsh (zsh/.zshrc), cloned over ssh (its installer would also rewrite ~/.zshrc):
#       git clone git@github.com:ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
#   - Go, through asdf (zsh/conf.d/go.zsh, theme's go prompt):
#       asdf plugin add golang git@github.com:asdf-community/asdf-golang.git && asdf install golang latest && asdf set -u golang latest
#   - Node, through nvm (zsh/conf.d/node.zsh):  nvm install --lts

# --- Git and signing (git/.gitconfig signs commits and tags; gpg/gpg-agent.conf) ---
brew "git"
brew "gh"
brew "gnupg"
brew "pinentry-mac"   # pinentry-program in gpg/gpg-agent.conf

# --- Editor (EDITOR=nvim, alias vim=nvim) ---
brew "neovim"

# --- GNU tools put ahead of the BSD ones in PATH (zsh/conf.d/path.zsh) ---
brew "coreutils"
brew "gnu-sed"
brew "make"
brew "curl"

# --- Language version managers ---
brew "nvm"    # Node (zsh/conf.d/node.zsh); also needs: mkdir -p ~/.nvm
brew "asdf"   # Go only (oh-my-zsh asdf plugin, zsh/conf.d/go.zsh, theme)

# --- Dev checks (.github/workflows/test.yml, docs/development.md) ---
brew "shellcheck"

# --- Java (zsh/conf.d/path.zsh adds openjdk/bin when present) ---
brew "openjdk"
