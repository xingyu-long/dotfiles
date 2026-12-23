# Dotfiles

Development environment configuration for macOS and Linux, managed with [chezmoi](https://www.chezmoi.io).

![CI](https://github.com/xingyu-long/dotfiles/actions/workflows/test.yml/badge.svg)

## Quick Start

**New machine, one command** (installs chezmoi, clones this repo, applies it):

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply xingyu-long
```

It asks once whether this is a work machine, installs Homebrew if missing, runs `brew bundle`, and writes the config files.

**Already have chezmoi:**

```bash
chezmoi init --apply xingyu-long
```

**Already have a clone of this repo:** point chezmoi at it once; the location is saved in `~/.config/chezmoi/chezmoi.toml`.

```bash
chezmoi init --apply --source ~/path/to/dotfiles
```

## Daily use

Files in `$HOME` are copies of the ones in this repo. Edit either side, then sync: `chezmoi apply` copies repo to `$HOME`, `chezmoi re-add` copies `$HOME` to repo.

| Command | What it does |
|---|---|
| `chezmoi update` | pull the repo and apply it on this machine |
| `chezmoi diff` | preview what would change on this machine |
| `chezmoi apply` | apply the repo to this machine |
| `chezmoi edit --apply ~/.zshrc` | edit the repo's copy and apply it when you save and quit |
| `chezmoi re-add ~/.zshrc` | copy a change made directly in `$HOME` back into the repo (not for templates) |
| `chezmoi cd` | open a shell in the repo to commit and push |

**Edit on one machine, apply on another:** commit and push from the first machine, then run `chezmoi update` on the other (`ssh host 'chezmoi update'`; on a Linuxbrew host without a login shell use `/home/linuxbrew/.linuxbrew/bin/chezmoi`).

If a managed file was edited by hand on a machine, chezmoi asks before overwriting it.

## What's Included

| Tool | Description |
|---|---|
| **Zsh + sheldon** | Shell with plugins (autosuggestions, syntax highlighting); per-machine overrides in `~/.zshrc.local` |
| **Neovim** | Modern Vim with LazyVim configuration |
| **Starship** | Fast, customizable shell prompt |
| **LazyGit** | Terminal UI for Git |
| **Rex** | Terminal + multiplexer; keybindings in `home/dot_config/rex/init.lua` |

## Repository Structure

```
dotfiles/
├── .chezmoiroot            # "home": chezmoi's source files live in home/
├── Brewfile                # Homebrew packages, casks and fonts
├── Dockerfile.test         # Linux install smoke test
└── home/
    ├── .chezmoi.toml.tmpl  # per-machine questions (asked once)
    ├── .chezmoiscripts/    # run on apply: brew bundle, sheldon lock
    ├── dot_zshrc           # ~/.zshrc
    └── dot_config/         # ~/.config/{nvim,sheldon,starship,rex,lazygit}
```

File names carry the meaning: `dot_` becomes `.` and `.tmpl` marks a [template](https://www.chezmoi.io/user-guide/templating/).

| Source | Destination |
|---|---|
| `home/dot_zshrc` | `~/.zshrc` |
| `home/dot_config/nvim/` | `~/.config/nvim` |
| `home/dot_config/sheldon/plugins.toml` | `~/.config/sheldon/plugins.toml` |
| `home/dot_config/starship/starship.toml` | `~/.config/starship/starship.toml` |
| `home/dot_config/rex/init.lua` | `~/.config/rex/init.lua` |
| `home/dot_config/lazygit/config.yml` | `~/.config/lazygit/config.yml` |

On macOS, `LG_CONFIG_FILE` in `.zshrc` points lazygit at `~/.config` instead of `~/Library/Application Support`.

## Scripts

Scripts in `home/.chezmoiscripts/` are templates that embed a hash of their input, so they re-run only when it changes:

- `run_onchange_before_10-brew-bundle.sh` installs Homebrew if needed and runs `brew bundle` when the `Brewfile` changes.
- `run_onchange_after_20-sheldon.sh` runs `sheldon lock` when `plugins.toml` changes.

## Machine-specific settings

- **Per-machine answers** are stored in `~/.config/chezmoi/chezmoi.toml` (for example `work`). Use them in templates as `{{ .work }}`; the OS is `{{ .chezmoi.os }}`.
- **`~/.zshrc.local`** is sourced last, is never tracked or overwritten, and can override anything. Use it for secrets and one-off paths:

```zsh
# ~/.zshrc.local
export PATH="$HOME/work/bin:$PATH"
alias k="kubectl"
```

## Testing

### Local (Docker)

```bash
docker build -f Dockerfile.test -t dotfiles-test .
docker run --rm -it dotfiles-test zsh
```

### Without installing anything

```bash
chezmoi apply --source "$PWD" --destination "$(mktemp -d)" --dry-run --verbose
```

### CI Pipeline

Every push and pull request to `main` runs two jobs:

| Job | What it does |
|---|---|
| `templates` | Renders every template and shellchecks the rendered run scripts |
| `test-linux` | Full `chezmoi init --apply` inside Docker, then checks brew / sheldon / starship / config files |

## Customization

**Add a package:** edit the `Brewfile`.

```ruby
brew "your-package-name"
cask "your-app"            # macOS only: put inside `if OS.mac?`
```

**Add a config file:** `chezmoi add ~/.config/tool/config.toml` copies it into the repo with the right name.

**Make a file differ per OS or machine:** rename it to end in `.tmpl` and use `{{ if eq .chezmoi.os "darwin" }}…{{ end }}`, or list it in a `home/.chezmoiignore` file.

## Troubleshooting

**nvim-treesitter error?**
Run `:TSInstall lua` to reinstall the parser.

**Shell prompt not showing correctly?**
Run `source ~/.zshrc` or restart your terminal.

**Homebrew not found after install?**
Run `eval "$(/opt/homebrew/bin/brew shellenv)"` (macOS) or `eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"` (Linux).

**`lazy-lock.json` keeps showing in `chezmoi diff`?**
Neovim rewrites it when plugins update. Run `chezmoi re-add ~/.config/nvim/lazy-lock.json` to keep the new versions, or `chezmoi apply` to restore the repo's.

## Requirements

- macOS or Linux
- `curl` and `git`
- Internet connection
