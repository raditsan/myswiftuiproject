#!/bin/bash
# Shortcut to execute the python feature remover script

# Ensure execution permission
chmod +x "$(dirname "$0")/Scripts/remove_feature.py"

# Run the python script passing all arguments
python3 "$(dirname "$0")/Scripts/remove_feature.py" "$@"
