# dotfiles

My shell and git setup for macOS, plus a script that installs it on a new Mac.

It sets up:

- **zsh** with [oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh) and the `scastro` theme ([screenshot](#theme)), split into topic files in `zsh/conf.d/`
- **git**: config, global gitignore, and a `pre-push` hook template that blocks force pushes to `master`/`main`. Commits and tags are GPG-signed.
- **gpg-agent** using `pinentry-mac` for the passphrase dialog
- **Homebrew packages** from `Brewfile`, plus optional work tools from `Brewfile.work`
- **Node** through nvm and **Go** through asdf

macOS on Apple Silicon only. `install.sh` refuses to run anywhere but macOS, and `gpg/gpg-agent.conf` expects Homebrew under `/opt/homebrew`.

## Contents

1. [New-Mac setup](#new-mac-setup)
2. [What goes where](#what-goes-where)
3. [Customizing](#customizing)
4. [Updating](#updating)
5. [Troubleshooting](#troubleshooting)
6. [Development](#development)
7. [Theme](#theme)

## New-Mac setup

Follow these steps in order. Git uses SSH only, for this repo and for oh-my-zsh, never https (`git/.gitconfig` rewrites `https://github.com/` URLs to `git@github.com:`). That's why the SSH key comes before the clone.

### 1. Xcode Command Line Tools

These provide `git`, which you need to clone the repo.

```sh
xcode-select --install
```

Finish the install in the dialog. `xcode-select -p` prints a path once they're installed.

### 2. GitHub SSH key

Create a key, copy the public half, and add it at <https://github.com/settings/ssh/new>:

```sh
ssh-keygen -t ed25519 -C "$(whoami)@$(hostname -s)"
pbcopy < ~/.ssh/id_ed25519.pub
```

Then check it works. The first time, answer `yes` to trust github.com's host key:

```sh
ssh -T git@github.com
# Hi <user>! You've successfully authenticated, ...
```

If you gave the key a passphrase, load it into the macOS keychain so later SSH calls (including `install.sh`) don't need it:

```sh
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

### 3. Clone into `~/.dotfiles`

The repo **must** be at `~/.dotfiles`: the symlinks and `core.excludesfile` in `git/.gitconfig` point there, and `install.sh` stops if it's anywhere else.

```sh
git clone git@github.com:sergicastro/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

### 4. Run `install.sh`

Do a dry run first. It prints every action and changes nothing:

```sh
./install.sh --dry-run
```

Then run it for real. Add `--work` to also install `Brewfile.work` and list the work tools' manual steps:

```sh
./install.sh          # base setup
./install.sh --work   # base setup + work tools
```

| Option      | Effect                                                             |
|-------------|--------------------------------------------------------------------|
| `--dry-run` | Print every action, change nothing                                 |
| `--work`    | Also install `Brewfile.work` and list the work tools' manual steps |
| `--help`    | Show usage                                                         |

The script is idempotent: every step is skipped once it's done, so you can run it again at any time. In order, it:

1. Checks you're on macOS and that the repo is at `~/.dotfiles`.
2. Checks the Command Line Tools (starts their install and stops if they're missing) and Homebrew (offers to install it if missing).
3. Runs `brew bundle install --no-upgrade` on `Brewfile`, and on `Brewfile.work` with `--work`.
4. Checks GitHub SSH access (`ssh -T git@github.com`) and stops with instructions if it fails.
5. Clones oh-my-zsh over SSH into `~/.oh-my-zsh` if it's missing. It never uses the curl installer, which would rewrite `~/.zshrc`.
6. Creates the symlinks listed in [What goes where](#what-goes-where). Any file already in the way is moved to `~/.dotfiles-backup/<timestamp>/`. If the `gpg-agent.conf` link changed, it restarts `gpg-agent`.
7. Creates `~/.nvm` and installs the Node LTS with nvm. Adds the asdf `golang` plugin.
8. Prints a summary and the manual steps left.

Open a new terminal (or run `exec zsh`) to load the new shell config.

### 5. Manual steps

The summary at the end lists the steps still to do on this machine. Only the ones that apply are shown:

- **Import the GPG signing key.** `git/.gitconfig` sets `commit.gpgsign` and `tag.gpgsign`, so commits and tags **fail** without the key. `user.signingkey` in that file is the key to import:

  ```sh
  gpg --import <private-key-file>
  gpg --edit-key <signing-key-id> trust
  ```

- **Log in to the GitHub CLI**:

  ```sh
  gh auth login --git-protocol ssh
  ```

- **Install a Go version** with asdf (this step is listed when no version is installed yet):

  ```sh
  asdf install golang latest && asdf set -u golang latest
  ```

- **Work extras** (with `--work` only), none of which come from Homebrew:
  - Pulumi ESC: `curl -fsSL https://get.pulumi.com/esc/install.sh | sh` (installs into `~/.pulumi/bin`)
  - GKE auth plugin for kubectl: `gcloud components install gke-gcloud-auth-plugin`
  - `tctl`: install it from its vendor
  - `rapture`: install it from its vendor

## What goes where

`install.sh` creates these symlinks, each pointing into `~/.dotfiles`:

| Link                                           | Repo file                      |
|------------------------------------------------|--------------------------------|
| `~/.zshrc`                                     | `zsh/.zshrc`                   |
| `~/.oh-my-zsh/custom/themes/scastro.zsh-theme` | `zsh/themes/scastro.zsh-theme` |
| `~/.gitconfig`                                 | `git/.gitconfig`               |
| `~/.gittemplate`                               | `git/templatedir`              |
| `~/.gnupg/gpg-agent.conf`                      | `gpg/gpg-agent.conf`           |

The theme link goes under `$ZSH_CUSTOM/themes/` instead when `ZSH_CUSTOM` is set. The script also sets `~/.gnupg` to mode `700`.

Some files aren't linked, only referenced where they are:

- `zsh/conf.d/*.zsh` and `zsh/aliases` are sourced by `zsh/.zshrc`, which finds them next to itself.
- `git/gitignore_global` is the `core.excludesfile` in `git/.gitconfig`.
- `git/templatedir/hooks/pre-push` reaches new repos through `init.templatedir = ~/.gittemplate`.

**Backups.** When a link would replace a real file or directory, that file is moved first to `~/.dotfiles-backup/<YYYYmmdd-HHMMSS>/`, under the same path relative to `$HOME` (for example `~/.dotfiles-backup/20260101-120000/.zshrc`). A wrong symlink is replaced without a backup. The summary prints the backup folder when the run used one.

## Customizing

### Machine-specific settings: `~/.zshrc.local`

`~/.zshrc.local` is sourced last, so it can override anything set before it. It isn't versioned. Start from the template:

```sh
cp ~/.dotfiles/local.example/zshrc.local ~/.zshrc.local
```

### Extra aliases: `~/.zsh-custom-aliases`

This can be a single file, or a directory whose files are all sourced. It loads after `zsh/aliases` and before `zsh/conf.d/`, so topic aliases like `k=kubectl` still win.

### Theme settings

Set these in `~/.zshrc.local`. The theme sets some defaults when it loads, which happens earlier.

| Variable                | Default    | Effect                                                                                     |
|-------------------------|------------|--------------------------------------------------------------------------------------------|
| `ZSH_THEME_GIT_REMOTES` | `(origin)` | Remotes the git prompt compares the current branch with (array or space-separated string) |
| `OHMYZSH_GIT`           | `on`       | Git info in the right prompt                                                               |
| `ASDF_GOLANG`           | `on`       | `go@<version>` in the right prompt inside a repo with a `go.mod`                           |
| `KUBE_PS1_ENABLED`      | unset      | `on` shows the kube-ps1 context (work tools)                                               |
| `TCTL_PS1_ENABLED`      | unset      | `on` adds tctl to the kube prompt                                                          |
| `OHMYZSH_DEBUG`         | unset      | `true` logs prompt timings (see [Troubleshooting](#slow-prompt-theme-debug-log))           |

For example:

```sh
ZSH_THEME_GIT_REMOTES=(origin upstream)
```

### Adding a `zsh/conf.d/*.zsh` file

`zsh/.zshrc` sources `conf.d/path.zsh` first, then every other `conf.d/*.zsh` in alphabetical order. To add a topic, create `zsh/conf.d/<topic>.zsh`.

**Guard rule: only set up a tool if it's present.** A missing tool must never cause errors on a machine that doesn't have it, such as one installed without `--work`. Follow the pattern of the existing files:

```zsh
# zsh/conf.d/example.zsh
if (( $+commands[mytool] )); then        # command on PATH
  source <(mytool completion zsh)
fi
[[ -d $HOME/.mytool ]] && export MYTOOL_HOME=$HOME/.mytool   # directory exists
path_append $HOME/.mytool/bin            # adds to PATH only if the directory exists
```

`path_prepend` and `path_append` come from `path.zsh`. They're available while `conf.d/` loads and are removed afterwards.

### Adding a package: `Brewfile` or `Brewfile.work`

- **`Brewfile`** is for anything every machine needs. Most of these are referenced by `zsh/.zshrc`, `zsh/conf.d/`, the theme, or the git and gpg config.
- **`Brewfile.work`** is for optional work tools. Keep their `conf.d` setup guarded (see above), because base installs don't have them.

Add a `brew "name"` or `cask "name"` line with a short comment on what uses it, then run `./install.sh` (with `--work` for `Brewfile.work`). If a tool isn't in Homebrew, note its install command in the Brewfile's header comment.

## Updating

```sh
cd ~/.dotfiles
git pull
./install.sh            # add --work if this machine uses the work tools
exec zsh
```

The script only adds what's missing: new packages, links and plugins. It installs with `--no-upgrade`, so run `brew upgrade` yourself to upgrade existing packages.

## Troubleshooting

### `install.sh` stops at "GitHub SSH access"

The script runs `ssh -T git@github.com` without prompts (`BatchMode=yes`), so it can't ask for a key passphrase.

- **Passphrase key:** load it into the keychain, then run the script again:

  ```sh
  ssh-add --apple-use-keychain ~/.ssh/id_ed25519
  ```

- **No key, or the key isn't on GitHub:** see [step 2](#2-github-ssh-key).
- Run `ssh -T git@github.com` yourself to see the full error. `ssh -vT git@github.com` shows which keys are tried.

### Commits fail to sign / no pinentry dialog

- Check that the signing key is imported: `gpg --list-secret-keys`. If it's missing, see [Manual steps](#5-manual-steps).
- Restart the agent so it rereads `~/.gnupg/gpg-agent.conf` (which sets `pinentry-program /opt/homebrew/bin/pinentry-mac`):

  ```sh
  gpgconf --kill gpg-agent
  ```

- Test signing outside git: `echo test | gpg --clearsign`.
- Check that `~/.gnupg/gpg-agent.conf` is the symlink into the repo and that `pinentry-mac` is installed (`brew list pinentry-mac`).

### A command behaves differently from the macOS docs

`zsh/conf.d/path.zsh` puts the GNU versions of `coreutils`, `sed` and `make` (plus Homebrew's `curl`) ahead of the BSD ones in `PATH`. So `sed -i ''`, `stat -f` and similar BSD-only syntax fail. Work around it:

- Call the BSD tool by its full path: `/usr/bin/sed`, `/usr/bin/stat`.
- Run `which -a sed` to see which one wins.
- To drop the GNU tools from `PATH` on one machine, add this to `~/.zshrc.local`:

  ```zsh
  path=(${path:#*/gnubin})
  ```

### Slow prompt: theme debug log

```sh
export OHMYZSH_DEBUG=true
tail -f /tmp/ohmyzsh-debug.log
```

Each prompt logs how long its parts took (git, kube, asdf golang). Run `unset OHMYZSH_DEBUG` to stop. To also log shell startup, set the variable in `~/.zshrc.local` or before starting a new `zsh`.

## Development

### CI

`.github/workflows/test.yml` runs on every push and pull request:

1. `shellcheck --severity=warning` on `git/templatedir/hooks/pre-push`, `git/test/pre-push-test.sh` and `install.sh`
2. `bash -n install.sh` and `./install.sh --help`
3. `git/test/pre-push-test.sh`

To run the same checks locally (shellcheck isn't in the Brewfile, so install it with `brew install shellcheck`):

```sh
shellcheck --severity=warning git/templatedir/hooks/pre-push git/test/pre-push-test.sh install.sh
bash -n install.sh && ./install.sh --help
git/test/pre-push-test.sh
```

### The pre-push hook

`git/templatedir/hooks/pre-push` protects the `master` and `main` branches on the remote. It **blocks**:

- **Force pushes** (non-fast-forward updates)
- **Deleting** the branch
- **Pushes that lack the remote's newer commits.** Fetch and integrate them first.

New branches and normal fast-forward pushes go through. When you really mean to force push or delete, the rejection message shows the `git push --no-verify ...` command that skips the hook. Git doesn't pass `git push --mirror` deletions to the hook, so the hook can't block those.

`git/test/pre-push-test.sh` tests the hook with real pushes to a temporary local bare remote.

The hook reaches repos through `init.templatedir`. That only applies to repos created or cloned after `~/.gittemplate` exists. For an existing repo, run `git init` inside it to copy the hook in.

### Working on the repo

Work in a git worktree, not in `~/.dotfiles` itself, because your live shell reads its config from there. To try a worktree's shell config, start a zsh from it with `ZDOTDIR=<worktree>/zsh zsh`: it loads that worktree's `conf.d/`. `install.sh` run from a worktree reads that worktree's Brewfiles, but its links still point at `~/.dotfiles`.

## Theme

The `scastro` oh-my-zsh theme (`zsh/themes/scastro.zsh-theme`):

![scastro zsh theme](.screenshots/zhs-theme-1.0.png)
