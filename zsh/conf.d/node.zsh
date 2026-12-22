# Node, through nvm only.

export NVM_DIR=$HOME/.nvm  # installed Node versions live here either way

# Homebrew's nvm keeps its scripts under opt/nvm; a manual install keeps them in $NVM_DIR.
_nvm_home=$HOMEBREW_PREFIX/opt/nvm
if [[ -s $_nvm_home/nvm.sh ]]; then
  source $_nvm_home/nvm.sh
  [[ -s $_nvm_home/etc/bash_completion.d/nvm ]] && source $_nvm_home/etc/bash_completion.d/nvm
elif [[ -s $NVM_DIR/nvm.sh ]]; then
  source $NVM_DIR/nvm.sh
  [[ -s $NVM_DIR/bash_completion ]] && source $NVM_DIR/bash_completion
fi
unset _nvm_home
