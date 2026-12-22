# dotfiles

My macOS setup: zsh with [oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh) and the `scastro` theme, git (GPG-signed commits, a pre-push hook that blocks force pushes to `master`/`main`), gpg-agent with `pinentry-mac`, Homebrew packages, Node through nvm and Go through asdf. macOS on Apple Silicon only.

![scastro zsh theme](.screenshots/zhs-theme-1.0.png)

## New-Mac setup

1. Install the Xcode Command Line Tools: `xcode-select --install`
2. [Create an SSH key and add it to GitHub](https://docs.github.com/en/authentication/connecting-to-github-with-ssh), then check it with `ssh -T git@github.com`. Git uses SSH only, never https.
3. Clone the repo into `~/.dotfiles` (it must live there):

   ```sh
   git clone git@github.com:sergicastro/dotfiles.git ~/.dotfiles
   cd ~/.dotfiles
   ```

4. Run the install script. It's safe to run again: every step is skipped once it's done.

   ```sh
   ./install.sh --dry-run   # show what would change
   ./install.sh             # add --work for the work tools in Brewfile.work
   ```

5. Do the manual steps the script prints at the end. Only the ones that apply are listed:
   - Import the GPG signing key (`user.signingkey` in `git/.gitconfig`). Commits and tags are signed and **fail** without it.
   - `gh auth login --git-protocol ssh`
   - Install a Go version: `asdf install golang latest && asdf set -u golang latest`
   - With `--work`: Pulumi ESC, the GKE auth plugin and rapture

Then open a new terminal.

## What goes where

| Link                                           | Repo file                      |
|------------------------------------------------|--------------------------------|
| `~/.zshrc`                                     | `zsh/.zshrc`                   |
| `~/.oh-my-zsh/custom/themes/scastro.zsh-theme` | `zsh/themes/scastro.zsh-theme` |
| `~/.gitconfig`                                 | `git/.gitconfig`               |
| `~/.gittemplate`                               | `git/templatedir`              |
| `~/.gnupg/gpg-agent.conf`                      | `gpg/gpg-agent.conf`           |

Files already in the way are moved to `~/.dotfiles-backup/<timestamp>/`.

## Customizing

- **`~/.zshrc.local`**: machine-specific settings, sourced last and not versioned. Start from `local.example/zshrc.local`.
- **`~/.zsh-custom-aliases`**: extra aliases, as one file or a directory of files.
- **Theme**: set `ZSH_THEME_GIT_REMOTES=(origin upstream)` in `~/.zshrc.local` to choose the remotes the git prompt compares with (default `origin`).
- **New tool config**: add a `zsh/conf.d/<topic>.zsh` file. Only set the tool up if it's present, for example with `(( $+commands[mytool] ))`, so machines without it don't get errors.
- **New package**: add it to `Brewfile` if every machine needs it, or to `Brewfile.work` if it's an optional work tool.

## Updating

```sh
cd ~/.dotfiles && git pull && ./install.sh
```

## More

- [Troubleshooting](docs/troubleshooting.md)
- [Development](docs/development.md)
