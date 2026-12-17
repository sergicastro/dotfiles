# PATH and shell basics. Sourced first by .zshrc; the helpers below are removed after conf.d.

typeset -U path  # keep PATH entries unique

# Add a directory to PATH only if it exists.
path_prepend() { [[ -d $1 ]] && path=("$1" $path); return 0 }
path_append()  { [[ -d $1 ]] && path+=("$1"); return 0 }

HOMEBREW_PREFIX=${HOMEBREW_PREFIX:-/opt/homebrew}

# GNU tools over the BSD ones, plus Homebrew keg-only formulae.
path_prepend $HOMEBREW_PREFIX/opt/gnu-sed/libexec/gnubin
path_prepend $HOMEBREW_PREFIX/opt/make/libexec/gnubin
path_prepend $HOMEBREW_PREFIX/opt/coreutils/libexec/gnubin
path_prepend $HOMEBREW_PREFIX/opt/curl/bin
path_prepend $HOMEBREW_PREFIX/opt/openjdk/bin
path_prepend $HOMEBREW_PREFIX/opt/libpq/bin

path_prepend $HOME/.local/bin  # Claude and other user-installed tools
path_append $HOME/scripts

# Shell options and environment
setopt no_share_history
zstyle ':completion:*' special-dirs true  # complete ..

export TERM=xterm-256color
export EDITOR=nvim
export GPG_TTY=$(tty)
