#!/bin/bash
# Shortcut to execute the python UseCase boilerplate generator script

# Ensure execution permission
chmod +x "$(dirname "$0")/Scripts/create_usecase.py"

# Run the python script passing all arguments
python3 "$(dirname "$0")/Scripts/create_usecase.py" "$@"
