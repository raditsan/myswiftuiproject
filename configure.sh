#!/bin/bash
# Shortcut to execute the python configurator

# Ensure execution permission
chmod +x "$(dirname "$0")/Scripts/rename_project.py"

# Run the python script passing all arguments
python3 "$(dirname "$0")/Scripts/rename_project.py" "$@"
