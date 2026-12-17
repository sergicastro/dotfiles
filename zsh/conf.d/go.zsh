# Go, with versions managed by asdf (the theme's go prompt reads `asdf current golang`).

# asdf < 0.16 needs its shell script; newer versions only need the oh-my-zsh asdf plugin.
[[ -f $HOMEBREW_PREFIX/opt/asdf/libexec/asdf.sh ]] && source $HOMEBREW_PREFIX/opt/asdf/libexec/asdf.sh

if (( $+commands[go] )); then
  export GOPATH=$HOME/go
  export GOPRIVATE=github.com/sergicastro/*
  export GOPROXY=https://proxy.golang.org,direct
  path_append $GOPATH/bin
fi
