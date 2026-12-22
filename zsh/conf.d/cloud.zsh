# Cloud tools: Google Cloud SDK, OrbStack, Pulumi.

# Google Cloud SDK: the Homebrew gcloud-cli cask first, then a manual install in ~.
for _gcloud_sdk in $HOMEBREW_PREFIX/share/google-cloud-sdk $HOME/google-cloud-sdk; do
  [[ -d $_gcloud_sdk ]] || continue
  [[ -f $_gcloud_sdk/path.zsh.inc ]] && source $_gcloud_sdk/path.zsh.inc
  [[ -f $_gcloud_sdk/completion.zsh.inc ]] && source $_gcloud_sdk/completion.zsh.inc
  break
done
unset _gcloud_sdk

# OrbStack's docker socket, so tools like grype can use it.
[[ -d $HOME/.orbstack ]] && export DOCKER_HOST=unix://$HOME/.orbstack/run/docker.sock

path_append $HOME/.pulumi/bin  # Pulumi ESC
