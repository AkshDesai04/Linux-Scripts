#!/bin/bash
# Main entry point for Ubuntu device setup.
# Executes all setup scripts in dependency order across five phases.

set +e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
START_TIME=$SECONDS

echo "========================================"
echo "  Ubuntu Device Setup"
echo "========================================"
echo ""

# Phase 1 — System Foundation
# Update packages first, then install core tools that all other scripts depend on.
"$SCRIPT_DIR/update_and_upgrade.sh"
"$SCRIPT_DIR/dev_tools.sh"
"$SCRIPT_DIR/dev_langs_comps.sh"

# Phase 2 — System & User Configuration
"$SCRIPT_DIR/linux_tools.sh"
"$SCRIPT_DIR/user_setup.sh"

# Phase 3 — Development Environment
"$SCRIPT_DIR/code_ide.sh"
"$SCRIPT_DIR/dev_env.sh"
"$SCRIPT_DIR/dev_cloud_env.sh"

# Phase 4 — Applications & Services
"$SCRIPT_DIR/productivity_tools.sh"
"$SCRIPT_DIR/other_tools_and_software.sh"
"$SCRIPT_DIR/ollama_model_pulls.sh"
"$SCRIPT_DIR/service_startup.sh"

# Phase 5 — Desktop Polish
"$SCRIPT_DIR/ricing.sh"

# --- Summary ---

ELAPSED=$(( SECONDS - START_TIME ))
MINUTES=$(( ELAPSED / 60 ))
SECS=$(( ELAPSED % 60 ))

echo ""
echo "========================================"
echo "  Setup Complete!"
echo "  Total time: ${MINUTES}m ${SECS}s"
echo "========================================"
echo ""

# Reboot countdown — press Ctrl+C to cancel
echo "The system will reboot in 30 seconds to apply all changes."
echo "Press Ctrl+C to cancel the reboot."
echo ""
for i in $(seq 30 -1 1); do
    printf "\rRebooting in %2d seconds... " "$i"
    sleep 1
done
echo ""
sudo reboot
