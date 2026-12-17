# Optional work tools: each is skipped when not installed.

(( $+commands[rapture] )) && eval "$(command rapture shell-init)"

path_append $HOME/.lmstudio/bin  # LM Studio CLI (lms)
path_prepend $HOME/.antigravity/antigravity/bin

# bun
if [[ -d $HOME/.bun ]]; then
  export BUN_INSTALL=$HOME/.bun
  path_prepend $BUN_INSTALL/bin
  [[ -s $BUN_INSTALL/_bun ]] && source $BUN_INSTALL/_bun
fi
