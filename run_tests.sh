#!/bin/bash
# Shortcut to execute the python test runner script

# Ensure execution permission
chmod +x "$(dirname "$0")/Scripts/run_tests.py"

# Run the python script passing all arguments
python3 "$(dirname "$0")/Scripts/run_tests.py" "$@"
