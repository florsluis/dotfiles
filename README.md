# Chezmoi Dotfiles

macOS system configuration & development environment manager using [chezmoi](https://www.chezmoi.io).

## TL;DR: What Problem Does This Solve?

**The Problem:** Setting up a new macOS machine takes hours—manually installing 100+ tools, configuring shell settings, managing API keys, and syncing configurations. Every reinstall means repeating this tedious process. Mistakes introduce inconsistencies across machines.

**The Solution:** Infrastructure-as-code for your personal machine. Version-control your entire macOS setup (dotfiles, tool configs, installed apps) in a Git repository. Run one command—`chezmoi init`—and get a fully configured development environment in as little as 30 minutes instead of hours.

**The Benefit:**
- **For individuals:** New machine? Full setup in as little as 20 minutes instead of 4+ hours. No forgotten tools or configs.
- **Consulting/Contracting: Multiple projects or clients:** Jump between client projects with different tool requirements without environment conflicts.

## How It Works

**Three-layer installation system:**

1. **Universal packages** (git, vim, curl, chezmoi) — installed on every profile
2. **Profile-based tools** (work/personal/server/light) — choose once at init, installs profile-specific packages
3. **Optional features** (Docker, Xcode, Spotify, media tools) — toggle individually per profile

**Supports all installation methods:**
- **Homebrew formulas** (CLI tools): `brew "speedtest"`, `brew "nmap"`
- **Homebrew Casks** (GUI apps): `cask "docker-desktop"`, `cask "spotify"`
- **Mac App Store apps** via `mas` CLI: `mas "Xcode", id: 497799835`

**Batch installation by feature:** each feature is a named group in one file, so ticking "iosDeveloper" installs the whole set:

```yaml
# .chezmoidata/packages.yaml
iosDeveloper:
  mas:
    - {name: Developer, id: 640199958}
    - {name: TestFlight, id: 899247664}
    - {name: Xcode, id: 497799835}
```

## Quick Start

### New Mac
```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply --keep-going florsluis
```

1. Pick a profile and features.
2. Sign in when asked: the App Store, GitHub (`florsluis`), then 1Password. In 1Password, also turn on **Settings > Developer > Integrate with 1Password CLI**.
3. Leave it running. Some apps ask for your Mac password.

Each question skips itself after 2 minutes, and each sign-in after 5. When you're back, run `chezmoi apply --keep-going`: it asks only for the sign-ins still missing and retries only what didn't finish. To wait longer, set the seconds first: `SIGN_IN_WAIT=900 chezmoi apply --keep-going`.

GitHub unlocks the private skills in `~/.agents`. 1Password holds three private files, which are fetched only when missing, so update the 1Password copy yourself after changing one.

### Manual setup
```bash
# Clone and initialize
chezmoi init
# → Select profile: work, personal, server, light
# → Enter email & name
# → Select features to install (multi-select)

# Apply to your system
chezmoi apply

# After editing dotfiles
chezmoi edit ~/.zshrc
chezmoi apply
```

## Profiles

| Profile | Use Case | Theme | GUI |
|---------|----------|-------|-----|
| **work** | Multiple client projects | ✅ Powerlevel10k | ✅ IDE, editors |
| **personal** | Personal projects | ✅ Powerlevel10k | ✅ Similar to work |
| **server** | Remote machines | ❌ Minimal | ❌ CLI only |
| **light** | Temporary setup | ❌ Barebones | ❌ CLI only |

## Tools Installed

[`.chezmoidata/packages.yaml`](.chezmoidata/packages.yaml) lists every package by group. All Macs get `all`; work and personal ones also get `desktop`. The other groups are features you pick during `chezmoi init`, with the usual ones already ticked.

## Shortcuts & Workflows

### Aliases
```bash
g status                    # → git status
k get pods                  # → kubectl get pods
dc ps                       # → docker compose ps
pivot                       # → fuzzy-search & switch to project
```

### Project Management
```bash
# Switch to a client project
pivot                       # fzf over ~/codebase, cd there

# Manage runtimes per project
cd ~/codebase/client-a
mise install                # read versions from mise.toml
node --version              # uses project's pinned version
```

### Editing Dotfiles
```bash
# Edit a dotfile (opens in your editor)
chezmoi edit ~/.zshrc

# Preview changes before applying
chezmoi diff

# Apply changes
chezmoi apply

# Reload shell
source ~/.zshrc
```

## Project Structure

```
.
├── dot_zshrc.tmpl                    # Main shell config
├── dot_bashrc.tmpl                   # Bash config
├── dot_vimrc                         # Vim config
├── dot_gitconfig.tmpl                # Git config (templated)
├── dot_justfile.tmpl                 # (if using just globally)
├── .chezmoi.toml.tmpl                # Init prompts (profile + features)
├── .chezmoidata/packages.yaml        # What gets installed, by group
├── .chezmoiscripts/darwin/           # Install Homebrew and the packages
├── CLAUDE.md                         # Detailed architecture docs
└── README.md                         # This file
```

## Common Tasks

### Change Profile or Features
```bash
nano ~/.config/chezmoi/chezmoi.toml
# Edit [data] section: profile, features list
chezmoi apply
```

### Add a New Tool
Add it to a group in `.chezmoidata/packages.yaml`, then run `chezmoi apply`. For a new group, also add its name to the menu in `.chezmoi.toml.tmpl`.

### Migrate from nvm/pyenv to mise
```bash
cd ~/codebase/project
mise use node@20              # creates mise.toml
mise use python@3.12
mise install
rm .nvmrc .python-version    # if they exist
```

## Tips

- **Chezmoi is idempotent** — safe to run `chezmoi apply` repeatedly
- **Use `chezmoi status`** before `chezmoi apply` to see what changed
- **Template files need `.tmpl`** if they use chezmoi syntax (`{{ }}`)
- **Shell functions live in `dot_zshrc.tmpl`** — they're loaded on startup
- **mise is per-directory** — each repo with `mise.toml` uses its own versions

## Links

- [chezmoi docs](https://www.chezmoi.io)
- [mise docs](https://mise.jdx.dev)
- [just docs](https://just.systems)
- [fzf docs](https://github.com/junegunn/fzf)

See **CLAUDE.md** for detailed architecture & templating patterns.

## Next Steps

- Add 1Password integration for credential management
- Set up GitHub SSH key auto-generation on first init
- Create project-level `just` task templates
- Add shell function to switch git email per profile
- Automate daily dotfiles sync checks