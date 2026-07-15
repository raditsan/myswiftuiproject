#!/bin/bash
# Shortcut to execute the python feature generator script

# Ensure execution permission
chmod +x "$(dirname "$0")/Scripts/create_feature.py"

# Run the python script passing all arguments
python3 "$(dirname "$0")/Scripts/create_feature.py" "$@"
