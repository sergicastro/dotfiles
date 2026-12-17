# Kubernetes: kubectl, helm, kube-ps1 (used by the theme's prompt).

if (( $+commands[kubectl] )); then
  export USE_GKE_GCLOUD_AUTH_PLUGIN=True
  source <(kubectl completion zsh)
  alias k=kubectl
  compdef k=kubectl
  alias kshell='kubectl run tmp-shell --rm -i --tty --image nicolaka/netshoot -- /bin/bash'
fi

(( $+commands[helm] )) && source <(helm completion zsh)

[[ -f $HOMEBREW_PREFIX/opt/kube-ps1/share/kube-ps1.sh ]] && source $HOMEBREW_PREFIX/opt/kube-ps1/share/kube-ps1.sh
