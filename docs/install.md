# Install, migration and restore

## What `install.sh` does

1. **Packages** (skip with `--no-packages`)
   - macOS: installs Homebrew if missing, asks whether to include Karabiner-Elements, then runs
     `brew bundle --file=packages/Brewfile`.
   - Linux: base packages (`packages/<apt|dnf|pacman>.txt`), the optional Sway desktop (`*-desktop.txt`),
     Linuxbrew for current CLI tools (not on Arch), and JetBrainsMono Nerd Font. It asks before each one.
     See [linux.md](linux.md).
2. **Migrate personal settings** from your existing files into `*.local` files (see below).
3. **Link configs.** Every entry in `home/` is symlinked into `$HOME`. Each directory in `home/.config/` is linked
   as a whole (for example `~/.config/zsh`), and other entries in your `~/.config` are left alone.
   Anything already at a target path is moved to the backup first.
4. **Git hooks.** Points this repo's `core.hooksPath` at `.githooks/` (affects this repo only).
5. **macOS desktop** (macOS only, asks first): applies `macos/defaults.sh`, saving the old values, and starts
   SketchyBar, borders and AeroSpace. Non-interactive runs (`--yes`) skip both. See [macos.md](macos.md).
6. **Login shell.** Offers to switch your login shell to zsh. The default is no.

## Options

| Option | Effect |
|---|---|
| `-n`, `--dry-run` | Print every action; change nothing |
| `-y`, `--yes` | Non-interactive; safe defaults (auto-migrate, keep login shell) |
| `--no-packages` | Only migrate and link; never needs admin rights |
| `--migrate auto\|interactive\|skip` | Choose the migration mode up front |
| `--restore [ID\|all]` | Undo the latest run, a specific run, or every run |
| `--list-backups` | List runs you can restore |

## Migration

The repo only contains generic config. Personal settings from your current files are moved into files that git
never tracks:

| From | To | How |
|---|---|---|
| `~/.zshrc` | `~/.zshrc.local` | block by block |
| `~/.zprofile` | `~/.zprofile.local` | block by block |
| `~/.zshenv` | `~/.zshenv.local` | block by block, **Linux only** (on macOS your `~/.zshenv` is left alone) |
| `~/.gitconfig` | `~/.gitconfig.local` | copied as-is (name, email, credential helpers, URL rewrites) |
| `~/.profile` | `~/.zprofile.local` | only when your current shell is bash (POSIX sh, so it's safe in zsh) |
| `~/.bashrc`, `~/.bash_profile` | `~/.zshrc.local` | only in `interactive` mode and only when your current shell is bash; these files are left in place |

How a file is split and filtered:

- The file is split into **blocks** at blank lines. Functions, `if … fi` and loops are never split apart.
- Lines the repo already provides are dropped so they don't override it: Homebrew `shellenv`, `compinit`,
  oh-my-zsh setup, `PROMPT`/`PS1`, `starship`/`zoxide` init.
- Blocks with only comments are left out.
- Blocks that look like **credentials** (`*TOKEN*=`, `*SECRET*=`, `*PASSWORD*=`, `*API_KEY*=`, AWS/GitHub/Slack
  key formats) are flagged. They still go only to your `.local` file, and the installer suggests moving them to a
  secret store.

Modes:

- **auto** (default): keep every remaining block.
- **interactive**: each block is shown with secret values masked. Choose `k` keep, `s` skip, `K` keep all the rest
  or `S` skip all the rest.
- **skip**: migrate nothing. Your git name and email are still carried over so commits keep working.

Nothing is ever lost. The full original files are in the backup, and `.local` files are created with `chmod 600`.

Load order: the repo's `~/.zshrc` sources `~/.zshrc.local` **last**, so your local settings always win.
`~/.gitconfig` includes `~/.gitconfig.local` last for the same reason.

## Backups and restore

Each run that changes something writes `~/.dotfiles-backup/<timestamp>/`:

```
files/            originals that were replaced, with paths relative to $HOME
manifest.tsv      every backup, link and .local file the run created
```

```bash
./install.sh --list-backups
./install.sh --restore                   # undo the latest run
./install.sh --restore 20261216-153000   # undo a specific run
./install.sh --restore all               # back to how things were before the first run
```

Restore removes only the symlinks that run created, moves the originals back, puts your previous macOS defaults
back and stops the Homebrew services it started. Your `.local` files are kept, because they hold your settings.
Delete them yourself if you want them gone. Installed packages are not uninstalled.

### Removing packages

Restore leaves packages alone, because Homebrew is shared with everything else on the machine and some of these
tools may have been there before. To remove only what the installer added, take a snapshot **before** installing:

```bash
brew list --formula -1 > ~/brew-before-formulae.txt
brew list --cask -1    > ~/brew-before-casks.txt
```

Later, list what's new, review it, then remove it:

```bash
brew list --formula -1 | sort | comm -13 <(sort ~/brew-before-formulae.txt) -
brew list --cask -1    | sort | comm -13 <(sort ~/brew-before-casks.txt) -
```

Pass the names you want gone to `brew uninstall` (add `--cask` for casks). Don't use `brew bundle cleanup --force`:
it removes everything that isn't in the Brewfile, including your own packages.

## Privileges

Everything is per-user. The only steps that touch anything outside `$HOME`:

| Step | Why | Avoid it with |
|---|---|---|
| Installing Homebrew (macOS) | Homebrew's installer creates `/opt/homebrew` once | `--no-packages` |
| `apt`/`dnf`/`pacman` (Linux) | System package managers need sudo | `--no-packages` |
| Linuxbrew (Linux) | Its installer creates `/home/linuxbrew` once | answer "no", or `--no-packages` |
| `chsh` | Changes *your* account's login shell | answer "no" (the default) |

The installer refuses to run as root.

## Recording the demos

The terminal GIFs are scripted, so they can be re-recorded whenever the config changes. The desktop clip is
recorded by hand.

```bash
brew bundle --file=packages/Brewfile.demo   # vhs + ffmpeg
scripts/make-demos.sh                       # docs/demos/*.tape -> docs/assets/*.gif
scripts/record-desktop.sh ~/Desktop/rec.mov # screen recording -> silent mp4 + gif
```
