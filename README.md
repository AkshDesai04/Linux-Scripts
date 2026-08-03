# Linux Device Setup Scripts

Automated setup scripts for provisioning a fresh Ubuntu machine with a complete development environment, productivity tools, and desktop customization.

## Prerequisites

- **Ubuntu** (22.04 LTS or newer recommended)
- **sudo** access
- **Internet connection**

## Quick Start

Run the entire setup with a single command:

```bash
sudo apt install -y curl && \
TEMP_DIR=$(mktemp -d) && \
curl -sL https://github.com/AkshDesai04/Linux-Scripts/archive/refs/heads/main.tar.gz | tar -xz -C $TEMP_DIR --strip-components=1 && \
chmod +x $TEMP_DIR/*.sh && \
$TEMP_DIR/main.sh && \
rm -rf $TEMP_DIR
```

Or clone the repo and run manually:

```bash
git clone https://github.com/AkshDesai04/Linux-Scripts.git
cd Linux-Scripts
chmod +x *.sh
./main.sh
```

## What Gets Installed

The scripts execute in five phases to ensure dependencies are met:

### Phase 1 — System Foundation
| Script | Description |
|--------|-------------|
| `update_and_upgrade.sh` | Updates package lists and upgrades all installed packages |
| `dev_tools.sh` | Core tools: git, curl, wget, neovim, shellcheck, zoxide, lazydocker |
| `dev_langs_comps.sh` | Languages: Python, C/C++, Java, Go, Ruby, PHP, Rust, Node.js |

### Phase 2 — System & User Configuration
| Script | Description |
|--------|-------------|
| `linux_tools.sh` | System monitoring (htop, btop), file tools (ripgrep, fzf, bat), networking |
| `user_setup.sh` | Profile picture from GitHub, wallpaper, GNOME dark mode, dock, keyboard shortcuts |

### Phase 3 — Development Environment
| Script | Description |
|--------|-------------|
| `code_ide.sh` | VS Code, PyCharm Community, Cursor |
| `dev_env.sh` | Docker, Redis, PostgreSQL + pgAdmin, MySQL, Ollama, VirtualBox |
| `dev_cloud_env.sh` | AWS CLI, Google Cloud CLI |

### Phase 4 — Applications & Services
| Script | Description |
|--------|-------------|
| `productivity_tools.sh` | Chrome, LibreOffice, draw.io, OBS, Zoom, Slack, VLC |
| `other_tools_and_software.sh` | AnyDesk, Blender, GIMP, Wireshark, Remmina |
| `ollama_model_pulls.sh` | Pulls embedding, reasoning, coding, and general LLM models |
| `service_startup.sh` | Enables Redis and SSH services |

### Phase 5 — Desktop Polish
| Script | Description |
|--------|-------------|
| `ricing.sh` | GNOME Shell extensions (Vitals), top bar customization |

## Customization

- **Skip a script**: Comment out its line in `main.sh`
- **Modify package lists**: Edit individual scripts to add/remove packages
- **Wallpaper**: Replace `wallpaper.jpg` with your own image (keep the filename)
- **GitHub avatar**: Change the `GITHUB_USER` variable in `user_setup.sh`
- **Ollama models**: Edit `ollama_model_pulls.sh` to change which models are pulled

## After Setup

The system will prompt to reboot after all scripts complete. Press **Ctrl+C** during the 30-second countdown to cancel the reboot.

After rebooting:
- Log out and back in for Docker group changes to take effect
- GNOME Shell extensions will be active after the first login
