# wed

A dotfiles manager built on Git and symlinks: a short POSIX `sh` script that keeps every Git command working as usual.
Moves files from `$HOME` into a Git repo (`~/.dotfiles`) and symlinks them back.
Runs on any system with POSIX `sh` and Git (Linux, macOS, BSD, ...).

## Dotfiles Layout

```
~/.dotfiles/
├── wed                  # the manager itself
├── bootstrap.sh         # optional package installer, run manually
├── .links               # files to link (paths relative to $HOME, one per line)
├── .gitconfig           # -> ~/.gitconfig
└── .config/nvim/
    └── init.lua         # -> ~/.config/nvim/init.lua
```

## Setting up the `wed` command

The script lives at `~/.dotfiles/wed`. Once it is there (see Quickstart or New machine setup), make it callable as `wed` in one of two ways:

```bash
# Option 1: alias (add to your shell rc, e.g. ~/.bashrc)
alias wed="$HOME/.dotfiles/wed"

# Option 2: symlink into ~/.local/bin (must be in $PATH)
mkdir -p ~/.local/bin
ln -sf ~/.dotfiles/wed ~/.local/bin/wed
```

## Quickstart (from scratch)

```bash
git init ~/.dotfiles
cp wed ~/.dotfiles/                     # place the wed script in the repo

# set up the wed command (see above)

wed track ~/.gitconfig ~/.config/nvim/init.lua # move into repo + symlink back
git -C ~/.dotfiles add wed              # files inside the repo are added with plain git
wed commit -m "initial dotfiles"
wed remote add origin <url>
wed push -u origin HEAD
```

## New machine setup

```bash
git clone <url> ~/.dotfiles

# set up the wed command (see above)

wed link        # create symlinks from .links
~/.dotfiles/bootstrap.sh   # optional: install packages

wed pull        # later: pull & restore symlinks
```

## Commands

| Command | Description |
| --- | --- |
| `track <file...>` | Track files (move to repo + symlink + add to `.links`) |
| `untrack <file...>` | Untrack files (move back to `$HOME` + remove from `.links`) |
| `link` | Restore symlinks from `.links` |
| `pull [git args]` | `git pull`, then `link` |
| `<git command>` | Anything else runs as `git ...` inside `~/.dotfiles` (e.g. `wed status`, `wed commit`, `wed push`) |

**Notes:**

- `track` accepts regular files under `$HOME` only.
  - Directories, existing symlinks, and files inside the repo are rejected.
- `untrack` restores the file only on the machine where it runs.
  - On other machines, `wed pull` leaves a broken symlink. Delete it with `rm ~/<path>`.
  - To keep the file there, delete the symlink first, then run `wed show <commit before untrack>:<path> > ~/<path>`.
- `link` and `pull` replace existing symlinks only and skip `.links` entries that are not files in the repo.
  - If a real file or directory exists at the target, it is skipped with a warning: move it away and rerun `wed link`.
