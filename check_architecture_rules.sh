#!/bin/bash
# Shortcut to execute the python architecture checker script

# Ensure execution permission
chmod +x "$(dirname "$0")/Scripts/check_architecture_rules.py"

# Run the python script passing all arguments
python3 "$(dirname "$0")/Scripts/check_architecture_rules.py" "$@"
