# Entrypoint: oh-my-zsh setup, then topic files in zsh/conf.d/, then ~/.zshrc.local.

# Directory of this file, following the ~/.zshrc symlink, so conf.d/ is found next to
# whichever .zshrc is loaded (e.g. a worktree copy):
#   %x       path of the file being sourced (prompt escape)
#   (%):-%x  expand that escape in a parameter expansion with no variable name
#   :A       absolute path, symlinks resolved;  :h  its directory (dirname)
_zshrc_dir=${${(%):-%x}:A:h}
export DOTFILES_PATH=${_zshrc_dir:h}

# oh-my-zsh
ZSH=$HOME/.oh-my-zsh
ZSH_THEME="scastro"
# asdf is kept only for Go (the theme's go prompt uses it).
plugins=(git colored-man-pages colorize golang docker asdf)
source $ZSH/oh-my-zsh.sh

# Aliases (before conf.d, so topic aliases such as k=kubectl win).
source "$DOTFILES_PATH/zsh/aliases"
if [[ -f $HOME/.zsh-custom-aliases ]]; then
  source $HOME/.zsh-custom-aliases
elif [[ -d $HOME/.zsh-custom-aliases ]]; then
  for f in $HOME/.zsh-custom-aliases/*(N); do source $f; done
fi
alias vim='nvim'

# Topic files: path.zsh first (the others rely on PATH and its helpers), then the rest.
source $_zshrc_dir/conf.d/path.zsh
for f in $_zshrc_dir/conf.d/*.zsh(N); do
  [[ ${f:t} == path.zsh ]] || source $f
done
unfunction path_prepend path_append 2>/dev/null
unset f _zshrc_dir

# Machine-specific overrides, not versioned.
[[ -f $HOME/.zshrc.local ]] && source $HOME/.zshrc.local
