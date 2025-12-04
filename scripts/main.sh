#!/bin/bash

# This script executes all the setup scripts in a logical order.

set +e

# Get the directory of the script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source utility functions
source "$SCRIPT_DIR/../lib/utils.sh"

# Execute scripts
log "Updating and upgrading system"
"$SCRIPT_DIR/update_and_upgrade.sh"

log "Installing Linux tools"
"$SCRIPT_DIR/linux_tools.sh"

log "Setting up user"
"$SCRIPT_DIR/user_setup.sh"

log "Installing development tools"
"$SCRIPT_DIR/dev_tools.sh"

log "Installing development languages and compilers"
"$SCRIPT_DIR/dev_langs_comps.sh"

log "Installing code editors and IDEs"
"$SCRIPT_DIR/code_ide.sh"

log "Setting up development environment"
"$SCRIPT_DIR/dev_env.sh"

log "Installing cloud development tools"
"$SCRIPT_DIR/dev_cloud_env.sh"

log "Installing productivity tools"
"$SCRIPT_DIR/productivity_tools.sh"

log "Installing other tools and software"
"$SCRIPT_DIR/other_tools_and_software.sh"

log "Pulling Ollama models"
"$SCRIPT_DIR/ollama_model_pulls.sh"

log "Starting services"
"$SCRIPT_DIR/service_startup.sh"

log "Applying ricing"
"$SCRIPT_DIR/ricing.sh"

log "All scripts executed successfully!"
log "Rebooting in 30 secs."

sudo reboot
