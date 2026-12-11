# GEMINI.md

## Project Overview

Bash scripts that provision an Ubuntu workstation: system tools, languages, IDEs, databases, cloud CLIs, desktop apps and GNOME preferences. `main.sh` detects the machine, recommends components, lets the user choose per category (or takes the recommendations with `--auto`) and installs the selection unattended. See `README.md` for usage and options.

## Running

```bash
bash main.sh              # interactive
bash main.sh --auto       # unattended, recommended set
bash main.sh --list       # show every component and its status
bash main.sh --dry-run    # show the plan without installing
```

## Structure

* `main.sh` — argument parsing, selection, execution, summary.
* `config.sh` — personal settings (GitHub user, wallpaper, GNOME extensions).
* `lib/` — shared code: `common.sh` (logging), `detect.sh` (system detection), `pkg.sh` (apt/snap/deb/repo helpers), `components.sh` (registry, recommendations, prompts), `run.sh` (runner, summary).
* `modules/NN_*.sh` — component definitions, sourced in numeric order, which is also the install order.
* `ollama_model_pulls.sh` — standalone, not part of the main flow.

## Development Conventions

* **Components:** each installable unit is declared with `component <id> <on|off> <description>` (or `apt_component` for plain apt packages) and implements `install_<id>`, optionally `installed_<id>` and `advise_<id>`.
* **Error handling:** `install_<id>` runs in a subshell with `set -e`; the first failing command fails that component only, and the run continues. Wrap non-essential commands in `try`.
* **Idempotency:** every component must be safe to run twice. Use the helpers in `lib/pkg.sh` (`apt_install`, `apt_add_repo`, `deb_install_url`, `snap_install`, `bashrc_add`) rather than raw commands.
* **No prompts during install:** stdin is closed while components run. Pre-answer package questions with `debconf_set`.
* **Recommendations:** gate components on the `SYS_*` variables from `lib/detect.sh` via `need_gui`, `need_arch`, `recommend`, `discourage`, `unsupported`.
* **Dependencies:** declare cross-component needs with `requires=<id,...>`; order modules so dependencies come first.
* **Line endings:** shell files must stay LF (enforced by `.gitattributes`).
