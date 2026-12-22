# Troubleshooting

## `install.sh` stops at "GitHub SSH access"

The script checks `ssh -T git@github.com` without prompts, so it can't ask for a key passphrase. Load the key into the macOS keychain, then run the script again:

```sh
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

If there's no key, or GitHub doesn't know it, follow [GitHub's SSH guide](https://docs.github.com/en/authentication/connecting-to-github-with-ssh). Run `ssh -vT git@github.com` to see which keys are tried.

## Commits fail to sign / no pinentry dialog

- Check that the signing key is imported: `gpg --list-secret-keys`.
- Restart the agent so it rereads `~/.gnupg/gpg-agent.conf`: `gpgconf --kill gpg-agent`
- Test signing outside git: `echo test | gpg --clearsign`

## A command behaves differently from the macOS docs

`zsh/conf.d/path.zsh` puts the GNU versions of `coreutils`, `sed` and `make` ahead of the BSD ones in `PATH`, so BSD-only syntax like `sed -i ''` fails. Call the BSD tool by its full path (`/usr/bin/sed`). To drop the GNU tools on one machine, add `path=(${path:#*/gnubin})` to `~/.zshrc.local`.

## Slow prompt

Turn on the theme's debug log, then watch the timings of each prompt part:

```sh
export OHMYZSH_DEBUG=true
tail -f /tmp/ohmyzsh-debug.log
```
