#!/bin/bash
# Shortcut to execute the python unused assets remover script

# Ensure execution permission
chmod +x "$(dirname "$0")/Scripts/remove_unused_assets.py"

# Run the python script passing all arguments
python3 "$(dirname "$0")/Scripts/remove_unused_assets.py" "$@"
