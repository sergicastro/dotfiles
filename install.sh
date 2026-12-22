#!/bin/bash
# Set up this Mac from ~/.dotfiles. Safe to run again: every step skips when done.
#
#   ~/.dotfiles/install.sh [--dry-run] [--work]
#
# Written for the bash 3.2 that ships with macOS (no associative arrays, no mapfile).

set -euo pipefail

DOTFILES="$HOME/.dotfiles"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
OMZ_DIR="$HOME/.oh-my-zsh"
OMZ_REPO="git@github.com:ohmyzsh/ohmyzsh.git"
ASDF_GOLANG_REPO="git@github.com:asdf-community/asdf-golang.git"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

DRY_RUN=0
WORK=0
CHANGES=0          # actions taken (or, with --dry-run, that would be taken)
MANUAL=()          # manual steps left, printed at the end

usage() {
  cat <<EOF
Usage: $(basename "$0") [--dry-run] [--work] [--help]

Idempotent macOS setup from $DOTFILES:
  1. check macOS and that the repo lives at $DOTFILES
  2. check Xcode Command Line Tools and Homebrew (offers to install Homebrew)
  3. brew bundle: Brewfile, plus Brewfile.work with --work
  4. check GitHub SSH access (git is used over ssh only)
  5. clone oh-my-zsh over ssh if missing
  6. symlink zsh, git and gpg config (existing files go to ~/.dotfiles-backup/)
  7. nvm: install Node LTS; asdf: add the golang plugin
  8. list the manual steps left

Options:
  --dry-run  print every action, change nothing
  --work     also install Brewfile.work and list the work tools' manual steps
  --help     show this help
EOF
}

# --- output helpers --------------------------------------------------------

step() { printf '\n==> %s\n' "$*"; }
ok()   { printf '  ok: %s\n' "$*"; }
note() { printf '  note: %s\n' "$*"; }
die()  { printf '\nerror: %s\n' "$*" >&2; exit 1; }

# $1 with a leading $HOME shown as ~.
pretty() {
  case $1 in
    "$HOME"/*) printf '%s/%s' '~' "${1#"$HOME"/}" ;;
    *) printf '%s' "$1" ;;
  esac
}

# Run a command that changes the system, or only print it with --dry-run.
# A failure stops the script, also where set -e is off (inside if, || and &&).
run() {
  if (( DRY_RUN )); then
    printf '  would run: %s\n' "$*"
  else
    printf '  + %s\n' "$*"
    "$@" || die "failed (exit $?): $*"
  fi
  CHANGES=$((CHANGES + 1))
}

manual() { MANUAL+=("$1"); }

# Ask a yes/no question; "no" when there is no terminal to answer from.
confirm() {
  local answer=""
  [[ -t 0 ]] || return 1
  read -r -p "  $1 [y/N] " answer || return 1
  [[ $answer == [yY] || $answer == [yY][eE][sS] ]]
}

# --- 1. platform and repo location -----------------------------------------

check_platform() {
  step "Platform and repo location"
  [[ $(uname -s) == Darwin ]] || die "macOS only (uname -s: $(uname -s))."
  ok "macOS $(sw_vers -productVersion)"

  # git/.gitconfig (core.excludesfile) and the symlinks below point at ~/.dotfiles.
  if [[ ! -e $DOTFILES/.git || ! -f $DOTFILES/zsh/.zshrc ]]; then
    die "the dotfiles repo must be cloned at $DOTFILES:
    git clone git@github.com:sergicastro/dotfiles.git $DOTFILES
git/.gitconfig (core.excludesfile) and the symlinks this script makes point there."
  fi
  ok "repo at $(pretty "$DOTFILES")"
  if [[ $SCRIPT_DIR != "$(cd "$DOTFILES" && pwd -P)" ]]; then
    note "running from $(pretty "$SCRIPT_DIR"): Brewfiles are read from there, links point at $(pretty "$DOTFILES")"
  fi
}

# --- 2. Xcode Command Line Tools and Homebrew ------------------------------

find_brew() {
  local b
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x $b ]]; then
      printf '%s\n' "$b"
      return 0
    fi
  done
  command -v brew 2>/dev/null
}

check_prerequisites() {
  step "Xcode Command Line Tools and Homebrew"
  if xcode-select -p >/dev/null 2>&1; then
    ok "Command Line Tools at $(xcode-select -p)"
  elif (( DRY_RUN )); then
    run xcode-select --install
    note "a real run stops here until the install finishes"
  else
    CHANGES=$((CHANGES + 1))
    printf '  + xcode-select --install\n'
    xcode-select --install || true
    die "finish the Command Line Tools install in the dialog, then run this script again."
  fi

  local brew_bin
  if brew_bin=$(find_brew); then
    ok "Homebrew at $brew_bin"
    eval "$("$brew_bin" shellenv)"
    return
  fi

  local url=https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh
  if (( DRY_RUN )); then
    CHANGES=$((CHANGES + 1))
    printf '  would offer to install Homebrew from %s\n' "$url"
    note "the brew steps below assume Homebrew is installed"
    return
  fi
  confirm "Homebrew is missing. Install it now?" \
    || die "Homebrew is required. Install it with:
    /bin/bash -c \"\$(curl -fsSL $url)\""
  local script
  script=$(curl -fsSL "$url") || die "could not download the Homebrew installer from $url"
  # shellcheck disable=SC2016  # the $(...) is printed, not run
  printf '  + /bin/bash -c "$(curl -fsSL %s)"\n' "$url"
  /bin/bash -c "$script" || die "the Homebrew installer failed"
  CHANGES=$((CHANGES + 1))
  brew_bin=$(find_brew) || die "Homebrew installed, but brew was not found."
  eval "$("$brew_bin" shellenv)"
}

# --- 3. brew bundle ----------------------------------------------------------

bundle() {
  local file=$1
  [[ -f $file ]] || die "missing $file"
  if ! command -v brew >/dev/null 2>&1; then
    run brew bundle install --no-upgrade --file "$file"
  # HOMEBREW_NO_AUTO_UPDATE: "bundle" would otherwise update Homebrew, even in --dry-run.
  elif HOMEBREW_NO_AUTO_UPDATE=1 brew bundle check --no-upgrade --file "$file" >/dev/null 2>&1; then
    ok "${file##*/}: everything installed"
  else
    if (( DRY_RUN )); then
      HOMEBREW_NO_AUTO_UPDATE=1 brew bundle check --no-upgrade --verbose --file "$file" 2>&1 \
        | sed 's/^/  /' || true
    fi
    run brew bundle install --no-upgrade --file "$file"
  fi
}

install_packages() {
  step "Homebrew packages"
  bundle "$SCRIPT_DIR/Brewfile"
  if (( WORK )); then
    bundle "$SCRIPT_DIR/Brewfile.work"
  fi
}

# --- 4. GitHub over SSH --------------------------------------------------------

check_github_ssh() {
  step "GitHub SSH access"
  local out known_hosts=() tmp=""
  # accept-new trusts github.com's host key the first time (a new Mac has none yet).
  # --dry-run writes that key to a temporary file instead of ~/.ssh/known_hosts.
  if (( DRY_RUN )); then
    tmp=$(mktemp)
    known_hosts=(-o "UserKnownHostsFile=$tmp")
  fi
  # ssh -T exits 1 even on success; the greeting says whether the key was accepted.
  out=$(ssh -T -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new \
    -o LogLevel=ERROR ${known_hosts[@]+"${known_hosts[@]}"} git@github.com 2>&1 || true)
  [[ -z $tmp ]] || rm -f "$tmp"
  if [[ $out == *"successfully authenticated"* ]]; then
    ok "${out%%!*}"
    return
  fi
  local help="GitHub over SSH does not work (ssh -T git@github.com):
    ${out:-no output}
Git is used over ssh only. If your key has a passphrase, load it first:
    ssh-add --apple-use-keychain ~/.ssh/id_ed25519
Otherwise create a key and add it to GitHub, then run this again:
    ssh-keygen -t ed25519 -C \"\$(whoami)@\$(hostname -s)\"
    pbcopy < ~/.ssh/id_ed25519.pub   # paste at https://github.com/settings/ssh/new
    ssh -T git@github.com"
  if (( DRY_RUN )); then
    printf '  warning: %s\n' "$help"
    note "a real run stops here"
  else
    die "$help"
  fi
}

# --- 5. oh-my-zsh ----------------------------------------------------------------

install_oh_my_zsh() {
  step "oh-my-zsh"
  if [[ -f $OMZ_DIR/oh-my-zsh.sh ]]; then
    ok "installed at $(pretty "$OMZ_DIR")"
  elif [[ -e $OMZ_DIR ]]; then
    die "$OMZ_DIR exists but is not oh-my-zsh; move it away and run this again."
  else
    # Never the curl installer: it rewrites ~/.zshrc.
    run git clone "$OMZ_REPO" "$OMZ_DIR"
  fi
}

# --- 6. symlinks -------------------------------------------------------------------

# Point $2 at $1. A file or directory already there is moved to $BACKUP_DIR first.
# Sets LINK_CHANGED=1 when the link was (or would be) changed, 0 when it was already
# right. Not a return code: calling it under if or || would turn off set -e inside.
LINK_CHANGED=0
link() {
  local src=$1 dest=$2
  LINK_CHANGED=0
  [[ -e $src ]] || die "missing $src"
  if [[ -L $dest && $(readlink "$dest") == "$src" ]]; then
    ok "$(pretty "$dest") -> $(pretty "$src")"
    return 0
  fi
  LINK_CHANGED=1
  [[ -d $(dirname "$dest") ]] || run mkdir -p "$(dirname "$dest")"
  if [[ -L $dest ]]; then
    note "$(pretty "$dest") points at $(readlink "$dest"); replacing it"
    run rm "$dest"
  elif [[ -e $dest ]]; then
    local backup="$BACKUP_DIR/${dest#"$HOME"/}"
    [[ -d $(dirname "$backup") ]] || run mkdir -p "$(dirname "$backup")"
    run mv "$dest" "$backup"
  fi
  # -n: never follow $dest into a directory it may still point at.
  run ln -sn "$src" "$dest"
}

link_configs() {
  step "Symlinks"
  link "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
  link "$DOTFILES/zsh/themes/scastro.zsh-theme" \
    "${ZSH_CUSTOM:-$OMZ_DIR/custom}/themes/scastro.zsh-theme"
  link "$DOTFILES/git/.gitconfig" "$HOME/.gitconfig"
  link "$DOTFILES/git/templatedir" "$HOME/.gittemplate"

  [[ -d $HOME/.gnupg ]] || run mkdir -p "$HOME/.gnupg"
  # /usr/bin/stat: GNU coreutils (Brewfile) may come first in PATH, with another syntax.
  if [[ ! -d $HOME/.gnupg || $(/usr/bin/stat -f %Lp "$HOME/.gnupg") != 700 ]]; then
    run chmod 700 "$HOME/.gnupg"
  fi
  link "$DOTFILES/gpg/gpg-agent.conf" "$HOME/.gnupg/gpg-agent.conf"
  if (( LINK_CHANGED )); then
    # Restart the agent so it reads the new pinentry-program.
    if (( DRY_RUN )) || command -v gpgconf >/dev/null 2>&1; then
      run gpgconf --kill gpg-agent
    fi
  fi
}

# --- 7. Node and Go ----------------------------------------------------------------

setup_node() {
  local nvm_sh="" prefix
  [[ -d $HOME/.nvm ]] || run mkdir -p "$HOME/.nvm"
  if command -v brew >/dev/null 2>&1; then
    prefix=$(brew --prefix)
    [[ -s $prefix/opt/nvm/nvm.sh ]] && nvm_sh="$prefix/opt/nvm/nvm.sh"
  fi
  if [[ -z $nvm_sh && -s $HOME/.nvm/nvm.sh ]]; then
    nvm_sh="$HOME/.nvm/nvm.sh"
  fi
  if [[ -z $nvm_sh ]]; then
    if (( DRY_RUN )); then
      run nvm install --lts
      note "nvm comes from the Brewfile, installed above in a real run"
    else
      note "nvm not found; skipping Node"
    fi
    return
  fi

  export NVM_DIR="$HOME/.nvm"
  local lts rc=0
  # nvm.sh is not written for set -eu.
  set +eu
  # shellcheck source=/dev/null
  source "$nvm_sh"
  lts=$(nvm version 'lts/*' 2>/dev/null)
  set -eu
  if [[ -n $lts && $lts != N/A ]]; then
    ok "Node LTS $lts (nvm)"
    return
  fi
  CHANGES=$((CHANGES + 1))
  if (( DRY_RUN )); then
    printf '  would run: nvm install --lts\n'
    return
  fi
  printf '  + nvm install --lts\n'
  set +eu
  nvm install --lts || rc=$?
  set -eu
  (( rc == 0 )) || die "nvm install --lts failed"
}

setup_go() {
  if ! command -v asdf >/dev/null 2>&1; then
    if (( DRY_RUN )); then
      run asdf plugin add golang "$ASDF_GOLANG_REPO"
      note "asdf comes from the Brewfile, installed above in a real run"
    else
      note "asdf not found; skipping Go"
    fi
    return
  fi
  if grep -qx golang <<<"$(asdf plugin list 2>/dev/null)"; then
    ok "asdf golang plugin"
  else
    run asdf plugin add golang "$ASDF_GOLANG_REPO"
  fi
  if ! grep -q '[0-9]' <<<"$(asdf list golang 2>/dev/null)"; then
    manual "Go: asdf install golang latest && asdf set -u golang latest"
  fi
}

setup_languages() {
  step "Node (nvm) and Go (asdf)"
  setup_node
  setup_go
}

# --- 8. manual steps -----------------------------------------------------------------

check_manual_steps() {
  local key
  key=$(git config -f "$DOTFILES/git/.gitconfig" user.signingkey 2>/dev/null || true)
  if [[ -n $key ]] && ! { command -v gpg >/dev/null 2>&1 \
      && gpg --list-secret-keys "$key" >/dev/null 2>&1; }; then
    manual "GPG: import the signing key $key (commits and tags must be signed):
      gpg --import <private-key-file> && gpg --edit-key $key trust"
  fi
  if ! { command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; }; then
    manual "GitHub CLI: gh auth login --git-protocol ssh"
  fi

  (( WORK )) || return 0
  if [[ ! -x $HOME/.pulumi/bin/esc ]]; then
    manual "Pulumi ESC: curl -fsSL https://get.pulumi.com/esc/install.sh | sh"
  fi
  if ! command -v gke-gcloud-auth-plugin >/dev/null 2>&1; then
    manual "GKE auth plugin: gcloud components install gke-gcloud-auth-plugin"
  fi
  if ! command -v tctl >/dev/null 2>&1; then
    manual "tctl: install from its vendor"
  fi
  if ! command -v rapture >/dev/null 2>&1; then
    manual "rapture: install from its vendor (no Homebrew package)"
  fi
}

summary() {
  check_manual_steps
  step "Summary"
  if (( CHANGES == 0 )); then
    printf '  Nothing to do: everything is already set up.\n'
  elif (( DRY_RUN )); then
    printf '  Dry run: %d action(s) would run; nothing was changed.\n' "$CHANGES"
  else
    printf '  Done: %d action(s) ran.\n' "$CHANGES"
  fi
  if [[ -d $BACKUP_DIR ]]; then
    printf '  Replaced files were moved to %s\n' "$(pretty "$BACKUP_DIR")"
  fi
  if (( ${#MANUAL[@]} )); then
    printf '\n  Manual steps left:\n'
    local m
    for m in "${MANUAL[@]}"; do
      printf '  - %s\n' "$m"
    done
  fi
  return 0
}

# --- main ----------------------------------------------------------------------------

main() {
  while (( $# )); do
    case $1 in
      --dry-run) DRY_RUN=1 ;;
      --work) WORK=1 ;;
      -h|--help) usage; exit 0 ;;
      *) usage >&2; die "unknown option: $1" ;;
    esac
    shift
  done
  if (( DRY_RUN )); then
    printf 'Dry run: nothing will be changed.\n'
  fi

  check_platform
  check_prerequisites
  install_packages
  check_github_ssh
  install_oh_my_zsh
  link_configs
  setup_languages
  summary
}

main "$@"
