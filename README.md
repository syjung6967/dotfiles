# wed

Minimal Git + symlink dotfiles manager: a single POSIX `sh` script with git as its only dependency.
Moves files from `$HOME` into a Git repo (`~/.dotfiles`) and symlinks them back.
Works on any POSIX system (Linux, macOS, BSD, ...) and CPU architecture.

## Dotfiles Layout

```
~/.dotfiles/
├── wed                  # the manager itself
├── bootstrap.sh         # optional executable setup script, run by `wed bootstrap`
├── .lnk                 # files to link (paths relative to $HOME, one per line)
├── .gitconfig           # -> ~/.gitconfig
└── .config/nvim/
    └── init.lua         # -> ~/.config/nvim/init.lua
```

## Setting up the `wed` command

The script lives at `~/.dotfiles/wed`. Once it is there (see the sections below), make it callable as `wed` in one of two ways:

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

wed add ~/.gitconfig ~/.config/nvim/init.lua   # move into repo + symlink back
git -C ~/.dotfiles add wed              # files inside the repo are tracked with plain git
wed commit -m "initial dotfiles"
wed remote add origin <url>
wed push -u origin HEAD
```

## New machine setup

```bash
git clone <url> ~/.dotfiles

# set up the wed command (see above)

wed link        # restore symlinks
wed bootstrap   # optional: run bootstrap.sh

wed pull        # later: pull & restore symlinks
```

## Commands

| Command | Description |
| --- | --- |
| `add <files>` | Track files (move to repo + symlink + add to `.lnk`) |
| `rm <files>` | Untrack and restore the original file |
| `pull [git args]` | `git pull`, then restore symlinks |
| `link` | Restore symlinks from `.lnk` |
| `bootstrap` | Run `bootstrap.sh` |
| `<git command>` | Anything else runs as `git ...` inside `~/.dotfiles` (e.g. `wed status`, `wed commit`, `wed push`) |

**Notes:**

- `add` accepts regular files under `$HOME` only. Directories, existing symlinks, and files inside the repo are skipped or rejected.
- Linking skips `.lnk` entries that are not files tracked by git.
- Linking replaces existing symlinks only. If a real file or directory exists at the target, it is skipped with a warning: move it away and rerun `wed link`.
- `rm` restores the file only on the machine where it runs.
  - On other machines, `wed pull` leaves a broken symlink. Delete it with `rm ~/<path>`.
  - To keep the file there, delete the symlink first, then run `wed show <commit before rm>:<path> > ~/<path>`.
