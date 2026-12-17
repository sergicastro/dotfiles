# Cloud tools: Google Cloud SDK, OrbStack, Pulumi.

[[ -f $HOME/google-cloud-sdk/path.zsh.inc ]] && source $HOME/google-cloud-sdk/path.zsh.inc
[[ -f $HOME/google-cloud-sdk/completion.zsh.inc ]] && source $HOME/google-cloud-sdk/completion.zsh.inc

# OrbStack's docker socket, so tools like grype can use it.
[[ -d $HOME/.orbstack ]] && export DOCKER_HOST=unix://$HOME/.orbstack/run/docker.sock

path_append $HOME/.pulumi/bin  # Pulumi ESC
