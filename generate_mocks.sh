#!/bin/bash
# Shortcut to execute the python test mocks generator script

# Ensure execution permission
chmod +x "$(dirname "$0")/Scripts/generate_mocks.py"

# Run the python script passing all arguments
python3 "$(dirname "$0")/Scripts/generate_mocks.py" "$@"
