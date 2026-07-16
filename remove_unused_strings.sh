#!/bin/bash
# Shortcut to execute the python unused strings remover script

# Ensure execution permission
chmod +x "$(dirname "$0")/Scripts/remove_unused_strings.py"

# Run the python script passing all arguments
python3 "$(dirname "$0")/Scripts/remove_unused_strings.py" "$@"
