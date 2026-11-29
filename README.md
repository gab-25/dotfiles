# dotfiles

My personal dotfiles, for [Bluefin](https://projectbluefin.io/) (Fedora Atomic).

## install

```bash
./install.sh
```

The system image is read-only, so `install.sh` only installs things in
`$HOME`: CLI tools from Homebrew (listed in `brew-packages.txt`), fonts,
uv, rustup, nvm, Claude Code and opencode. GUI apps come from Flatpak.

## developer mode (docker, vscode)

Docker and VS Code ship with the developer image (bluefin-dx). Switch to
it once, then reboot:

```bash
ujust devmode
```

After the reboot, add your user to the `docker` group, then log out and
back in:

```bash
ujust dx-group
```

## copy dotfiles

After running `install.sh`, copy the dotfiles into place:

```bash
DOTFILES="$(pwd)"
cp "$DOTFILES/.bashrc" "$HOME/.bashrc"
cp "$DOTFILES/.gitconfig" "$HOME/.gitconfig"
cp "$DOTFILES/starship.toml" "$HOME/.config/starship.toml"
```

Then restart your shell or run `source ~/.bashrc`.

## tailscale

Tailscale ships with the Bluefin image. Connect the machine to the
tailnet with:

```bash
sudo tailscale up
```

## save dotfiles

Copy the dotfiles currently in use back into this repo, ready to commit
(the reverse of the "copy dotfiles" step above):

```bash
./save.sh         # save the live dotfiles into the repo
./save.sh --diff  # only show what changed, copy nothing
```

Then review with `git diff` and commit the changes.

## update

Bluefin updates the system image, Flatpak apps and Homebrew packages on
its own. To update everything right away:

```bash
ujust update
```

## backup

Back up the home folder with [restic](https://restic.net/):

```bash
./backup.sh          # run the backup
./backup.sh --prune  # run the backup, then apply the retention policy
```

The repository defaults to `~/restic-repo` (override with
`RESTIC_REPOSITORY`). Set the password via `RESTIC_PASSWORD`,
`RESTIC_PASSWORD_FILE`, or `~/.config/restic/password`. Initialize the
repository first with `restic init`.
