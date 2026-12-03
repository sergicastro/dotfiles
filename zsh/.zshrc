# Path to your oh-my-zsh configuration.
ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load.
# Look in ~/.oh-my-zsh/themes/
# Optionally, if you set this to "random", it'll load a random theme each
# time that oh-my-zsh is loaded.
ZSH_THEME="scastro"

# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# Set to this to use case-sensitive completion
# CASE_SENSITIVE="true"

# Uncomment this to disable bi-weekly auto-update checks
# DISABLE_AUTO_UPDATE="true"

# Uncomment to change how often before auto-updates occur? (in days)
# export UPDATE_ZSH_DAYS=13

# Uncomment following line if you want to disable colors in ls
# DISABLE_LS_COLORS="true"

# Uncomment following line if you want to disable autosetting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment following line if you want to disable command autocorrection
# DISABLE_CORRECTION="true"

# Uncomment following line if you want red dots to be displayed while waiting for completion
# COMPLETION_WAITING_DOTS="true"

# Uncomment following line if you want to disable marking untracked files under
# VCS as dirty. This makes repository status check for large repositories much,
# much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
plugins=(git colored-man-pages colorize golang docker asdf)
autoload -U compinit && compinit

source $ZSH/oh-my-zsh.sh

#### Customize to your needs...
setopt no_share_history

# source ~/.zsh/aliases
source ~/.dotfiles/zsh/aliases
local custom_aliases="$HOME/.zsh-custom-aliases"
if [[ -f "$custom_aliases" ]]; then
  source $custom_aliases
elif [[ -d "$custom_aliases" ]]; then
  for f in $(ls $custom_aliases/*); do
    source $f
  done
fi

# autocomplete ..
zstyle ':completion:*' special-dirs true

# Define the PATH
#export M2_HOME=~/Programs/maven
export PATH=$PATH:$M2_HOME/bin:/usr/local/mysql/bin:$HOME/scripts
#export MAVEN_OPTS="-Xms512m -Xmx1024m"
# java 8 deprecated
# "-XX:PermSize=256m -XX:MaxPermSize=1024m"
export TERM=xterm-256color
export DOTFILES_PATH="$HOME/.dotfiles"
#export MY_WORKSPACE="$HOME/"
export PATH="/opt/homebrew/opt/gnu-sed/libexec/gnubin:$PATH"
export PATH="/opt/homebrew/opt/make/libexec/gnubin:$PATH"

### Go
export GOPATH=$HOME/go
export GOPRIVATE=github.com/tetrateio/*,github.com/sergicastro/*
export GOPROXY=https://proxy.golang.org,direct
export PATH=$PATH:$GOPATH/bin

### TILIX VTE (terminal emulator)
if ([ $TILIX_ID ] || [ $VTE_VERSION ]) && [ -f /etc/profile.d/vte.sh ] ; then
  source /etc/profile.d/vte.sh
fi

export EDITOR=nvim
alias vim='nvim'
export GPG_TTY=`tty`

## k8s
export USE_GKE_GCLOUD_AUTH_PLUGIN=True
source <(kubectl completion zsh)
alias k=kubectl
complete -o default -F __start_kubectl k
source <(helm completion zsh)
#source $HOME/kube-ps1/kube-ps1.sh

source "/opt/homebrew/opt/kube-ps1/share/kube-ps1.sh"

export PATH=$PATH:/opt/protoc/bin
export PATH="$PATH:/usr/local/opt/node@10/bin"

# asdf
. /opt/homebrew/opt/asdf/libexec/asdf.sh
export PATH="/opt/homebrew/opt/curl/bin:$PATH"
export PATH="$PATH:/Users/sergicastro/Library/Python/3.8/bin"
export PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:$PATH"
export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"
eval "$( command rapture shell-init )"

alias kshell='kubectl run tmp-shell --rm -i --tty --image nicolaka/netshoot -- /bin/bash'

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# add Pulumi ESC to the PATH
export PATH=$PATH:$HOME/.pulumi/bin

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/sergicastro/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/sergicastro/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/Users/sergicastro/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/sergicastro/google-cloud-sdk/completion.zsh.inc'; fi

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/sergicastro/.lmstudio/bin"
# End of LM Studio CLI section

export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# Added by Antigravity
export PATH="/Users/sergicastro/.antigravity/antigravity/bin:$PATH"

# Claude
export PATH="$HOME/.local/bin:$PATH"

# Export orbstack docker socket so tools like grype can work with it
export DOCKER_HOST=unix:///Users/sergicastro/.orbstack/run/docker.sock

# Added by Antigravity
export PATH="/Users/sergicastro/.antigravity/antigravity/bin:$PATH"

# bun completions
[ -s "/Users/sergicastro/.bun/_bun" ] && source "/Users/sergicastro/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
