# Development

Work in a git worktree, not in `~/.dotfiles`: your live shell reads its config from there.

## CI

`.github/workflows/test.yml` runs on every push and pull request. To run the same checks locally (`brew install shellcheck` first):

```sh
shellcheck --severity=warning git/templatedir/hooks/pre-push git/test/pre-push-test.sh install.sh
bash -n install.sh && ./install.sh --help
git/test/pre-push-test.sh
```

## Pre-push hook

`git/templatedir/hooks/pre-push` blocks these pushes to `master` or `main`:

- force pushes
- deleting the branch
- pushes that lack the remote's newer commits

The rejection message shows the `git push --no-verify ...` command that skips the hook. `git/test/pre-push-test.sh` tests the hook with real pushes to a temporary local remote.

The hook reaches new repos through `init.templatedir`. For a repo that existed before, run `git init` inside it to copy the hook in.
