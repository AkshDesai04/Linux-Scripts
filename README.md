# Linux Device Setup Scripts

Provisions a fresh Ubuntu machine with a complete development environment, productivity apps and GNOME desktop preferences. It detects the machine, recommends what fits it, lets you choose, and then installs everything unattended.

## Prerequisites

- **Ubuntu** 22.04 LTS or newer (other Debian-based systems work for most components)
- A normal user account with **sudo** access (do not run as root)
- **Internet connection**

## Quick Start

```bash
git clone https://github.com/AkshDesai04/Linux-Scripts.git
cd Linux-Scripts
bash main.sh
```

Without git:

```bash
sudo apt install -y curl && \
TEMP_DIR=$(mktemp -d) && \
curl -sL https://github.com/AkshDesai04/Linux-Scripts/archive/refs/heads/main.tar.gz | tar -xz -C "$TEMP_DIR" --strip-components=1 && \
bash "$TEMP_DIR/main.sh"; \
rm -rf "$TEMP_DIR"
```

## How It Works

1. **Detect** — OS release, CPU architecture, desktop (GNOME or not), laptop/desktop, VM/WSL, NVIDIA GPU, RAM, free disk, and what is already installed.
2. **Choose** — one question per category. Nothing is installed until every question is answered and you confirm the plan.
3. **Install** — runs unattended. A failing component is reported and the rest continue.
4. **Summary** — what was installed, what failed (with a ready-made retry command), follow-up notes and the log file path.

Each category shows its components with a status marker:

| Marker | Meaning |
|--------|---------|
| `[*]` | Recommended for this machine |
| `[ ]` | Optional (off by default, with the reason) |
| `[=]` | Already installed, skipped |
| `[x]` | Unavailable here (wrong architecture, no desktop, ...) |

and asks:

```
Install? [Y]es (recommended: 9) / [a]ll (11) / [n]o / [c]hoose each:
```

`y` takes the recommended items, `a` everything supported, `n` nothing, and `c` asks y/n for each item.

### Examples of automatic recommendations

- GUI apps are unavailable on headless machines and optional under WSL.
- NVIDIA drivers are offered only when an NVIDIA GPU is present.
- Laptop power tools are recommended only when a battery is detected.
- VirtualBox and lm-sensors are not recommended inside a VM.
- Ollama is not recommended with less than 8 GB of RAM.
- Large creative apps are not recommended when disk space is low.
- amd64-only apps (Chrome, Zoom, Slack, Wine) are unavailable on arm64.
- GNOME settings require a running GNOME session.

## Options

```
bash main.sh [options]

  -a, --auto         No questions: install everything recommended for this machine
      --all          No questions: install everything this machine supports
      --only LIST    Install only these components/categories (comma-separated)
      --skip LIST    Leave out these components/categories (comma-separated)
  -n, --dry-run      Show what would be installed and exit
  -l, --list         List all components with their status and exit
      --reboot       Reboot when finished (default with --auto: no reboot)
      --no-reboot    Never reboot or ask about it
  -h, --help         Show help
```

```bash
bash main.sh --list                         # see every component id and its status
bash main.sh --auto                         # unattended, recommended set
bash main.sh --auto --skip creative,mysql   # unattended, minus a category and a component
bash main.sh --only docker,languages        # just these
bash main.sh --auto --dry-run               # preview
```

The exit code is non-zero when any component failed. Logs are written to `~/.local/state/linux-setup/`.

## What Can Be Installed

| Category (id) | Components |
|---------------|------------|
| System foundation (`system`) | Package upgrade, essentials (git, curl, jq, pipx, ...), NVIDIA driver |
| Command-line & system tools (`cli`) | htop/btop/glances, nmap/mtr/iftop, OpenSSH server, ripgrep/fzf/bat/fd/eza, tmux/fastfetch, GParted/Timeshift/BleachBit, lm-sensors, laptop power tools |
| Development tools (`dev_tools`) | gdb/lldb/valgrind/strace/shellcheck/neovim, Meld, GitHub CLI, zoxide, thefuck, lazydocker |
| Languages & runtimes (`languages`) | C/C++, Python (+ pipx, uv), Java, Go, Ruby, PHP, Rust (rustup), Node.js LTS (nvm), yq, fx |
| Editors & IDEs (`ides`) | VS Code, PyCharm Community, Cursor |
| Development environment (`dev_env`) | Docker, Redis, PostgreSQL, MySQL, pgAdmin, Postman, Ollama, VirtualBox, Wine, FFmpeg |
| Cloud CLIs (`cloud`) | AWS CLI v2, Google Cloud CLI |
| Productivity & communication (`apps`) | Chrome, LibreOffice, draw.io, VLC, OBS, Zoom, Slack, Remmina, AnyDesk, qBittorrent, Transmission, FileZilla, Wireshark |
| Creative & media production (`creative`) | GIMP, Inkscape, Blender, Kdenlive, Audacity, Calibre |
| AI command-line assistants (`ai`) | Gemini CLI, Claude Code |
| GNOME desktop setup (`desktop`) | Profile picture, wallpaper, dark mode and clock, dock, keyboard shortcuts, shell extensions |

Ollama is installed without models. `ollama_model_pulls.sh` is a separate, optional script for pulling them.

## Customization

Personal settings live in [`config.sh`](config.sh) and can also be set as environment variables:

- `GITHUB_USER` — account whose avatar becomes the profile picture (empty disables it)
- `WALLPAPER_FILE` — wallpaper image
- `GNOME_EXTENSIONS` — extension UUIDs to install
- `GNOME_EXTENSIONS_DCONF` — dconf dump with the extensions' settings

```bash
GITHUB_USER=octocat bash main.sh
```

## Project Layout

```
main.sh              entry point: arguments, selection, run, summary
config.sh            personal settings
lib/common.sh        logging and small helpers
lib/detect.sh        system detection and preflight checks
lib/pkg.sh           apt / snap / .deb / repository / npm / pipx helpers
lib/components.sh    component registry, recommendations, selection prompts
lib/run.sh           execution, summary, reboot
modules/NN_*.sh      the components, grouped by category, in install order
```

### Adding a component

Add to the matching file in `modules/`:

```bash
# Plain apt packages ('a|b' picks the first one this release offers):
apt_component htop on 'htop process viewer' htop

# Anything else:
component mytool on 'My tool' requires=lang_node   # default: on | off
advise_mytool()    { need_gui; need_arch amd64; }  # optional: gate or adjust the recommendation
installed_mytool() { have mytool; }                # optional: skip when present
install_mytool()   { npm_global mytool; }          # required: any failing command fails the component
```

## After Setup

- Log out and back in (or reboot) for Docker/Wireshark group membership and GNOME extensions.
- Open a new terminal to pick up nvm, cargo, zoxide and thefuck shell setup.
