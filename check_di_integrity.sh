#!/bin/bash
# Shortcut to execute the python DI integrity checker script

# Ensure execution permission
chmod +x "$(dirname "$0")/Scripts/check_di_integrity.py"

# Run the python script passing all arguments
python3 "$(dirname "$0")/Scripts/check_di_integrity.py" "$@"
