#!/usr/bin/env python3
#
#  remove_unused_strings.py
#  MySwiftUIProject
#
#  Created by Antigravity on 16/07/26.
#

import os
import sys
import re
import subprocess

# ANSI Color codes for output formatting
COLOR_GREEN = "\033[92m"
COLOR_YELLOW = "\033[93m"
COLOR_RED = "\033[91m"
COLOR_BOLD = "\033[1m"
COLOR_END = "\033[0m"

def print_success(message):
    print(f"{COLOR_GREEN}✅ {message}{COLOR_END}")

def print_info(message):
    print(f"{COLOR_YELLOW}ℹ️ {message}{COLOR_END}")

def print_error(message):
    print(f"{COLOR_RED}❌ {message}{COLOR_END}")

def to_camel_case(key):
    # Split key by non-alphanumeric characters (underscores, dots, dashes)
    parts = re.split(r'[^a-zA-Z0-9]+', key)
    parts = [p for p in parts if p]
    if not parts:
        return ""
        
    # Convert first word to camelCase (lowercase first letter/acronym)
    first = parts[0]
    if first.isupper():
        first = first.lower()
    else:
        first = first[0].lower() + first[1:] if len(first) > 0 else ""
        
    result = first
    for part in parts[1:]:
        result += part[0].upper() + part[1:] if len(part) > 0 else ""
    return result

def parse_strings_keys(filepath):
    """Parses keys from a Localizable.strings file."""
    keys = []
    if not os.path.exists(filepath):
        return keys
        
    # Regex to match key-value lines: "key" = "value";
    pattern = re.compile(r'^\s*"([^"]+)"\s*=')
    with open(filepath, 'r', encoding='utf-8') as f:
        for line in f:
            match = pattern.match(line)
            if match:
                keys.append(match.group(1))
    return keys

def remove_keys_from_strings_file(filepath, unused_keys):
    """Removes unused keys from the Localizable.strings file while preventing consecutive blank lines."""
    if not os.path.exists(filepath):
        return
        
    new_lines = []
    pattern = re.compile(r'^\s*"([^"]+)"\s*=')
    deleted_count = 0
    
    with open(filepath, 'r', encoding='utf-8') as f:
        for line in f:
            match = pattern.match(line)
            if match and match.group(1) in unused_keys:
                deleted_count += 1
                continue
                
            is_blank = line.strip() == ""
            if is_blank and len(new_lines) > 0 and new_lines[-1].strip() == "":
                continue
                
            new_lines.append(line)
            
    # Clean up trailing blank lines if any
    while len(new_lines) > 0 and new_lines[-1].strip() == "":
        new_lines.pop()
        
    with open(filepath, 'w', encoding='utf-8') as f:
        f.writelines(new_lines)
        
    print_success(f"Updated {os.path.basename(filepath)}: Deleted {deleted_count} unused keys.")

def main():
    print(f"{COLOR_BOLD}=== Unused Localizable Strings Cleaner ==={COLOR_END}\n")
    
    script_dir = os.path.dirname(os.path.realpath(__file__))
    workspace_root = os.path.dirname(script_dir)
    
    # Locate project directory
    # Find all folder matching .xcodeproj to find the source root folder name
    proj_folder_name = "MySwiftUIProject"
    for item in os.listdir(workspace_root):
        if item.endswith(".xcodeproj"):
            proj_folder_name = item[:-10]  # strip '.xcodeproj'
            break
            
    src_root = os.path.join(workspace_root, proj_folder_name)
    
    # Find Localizable.strings files
    strings_files = []
    for root, dirs, files in os.walk(src_root):
        for file in files:
            if file == "Localizable.strings":
                strings_files.append(os.path.join(root, file))
                
    if not strings_files:
        print_error("No Localizable.strings files found in the project.")
        sys.exit(1)
        
    # We will use the first one (usually en.lproj) as the master key list
    master_strings_path = strings_files[0]
    for sf in strings_files:
        if "en.lproj" in sf:
            master_strings_path = sf
            break
            
    print_info(f"Using master strings file: {os.path.relpath(master_strings_path, workspace_root)}")
    all_keys = parse_strings_keys(master_strings_path)
    if not all_keys:
        print_error("No keys found in the master Localizable.strings file.")
        sys.exit(1)
        
    print_info(f"Found {len(all_keys)} keys to scan.")

    # Gather all Swift files (excluding Generated folder)
    swift_files = []
    exclude_folders = {"Generated", ".git", "DerivedData", ".gemini", "build"}
    for root, dirs, files in os.walk(src_root):
        dirs[:] = [d for d in dirs if d not in exclude_folders]
        for file in files:
            if file.endswith(".swift"):
                swift_files.append(os.path.join(root, file))
                
    print_info(f"Scanning {len(swift_files)} Swift source files (excluding Generated folder)...")
    
    # Read all Swift contents in memory
    swift_contents = []
    for sf in swift_files:
        try:
            with open(sf, 'r', encoding='utf-8', errors='ignore') as f:
                swift_contents.append(f.read())
        except Exception as e:
            print_error(f"Error reading {sf}: {str(e)}")
            
    # Check each key usage
    unused_keys = []
    for key in all_keys:
        l10n_symbol = f"L10n.{to_camel_case(key)}"
        
        # Check if the symbol is used in any swift file
        is_used = False
        for content in swift_contents:
            if l10n_symbol in content:
                is_used = True
                break
                
        if not is_used:
            unused_keys.append(key)
            
    if not unused_keys:
        print_success("Awesome! All localizable strings are currently in use.")
        sys.exit(0)
        
    print_info(f"\nFound {len(unused_keys)} unused localization key(s):")
    for key in sorted(unused_keys):
        print(f"  - {COLOR_YELLOW}{key}{COLOR_END} (generates: {to_camel_case(key)})")
        
    # Ask for confirmation
    confirm = input(f"\n{COLOR_BOLD}Do you want to delete these {len(unused_keys)} unused keys? (y/N): {COLOR_END}").strip().lower()
    if confirm != 'y' and confirm != 'yes':
        print_info("Cancelled.")
        sys.exit(0)
        
    print_info("\nStarting removal...")
    for sf in strings_files:
        remove_keys_from_strings_file(sf, unused_keys)
        
    # Regenerate SwiftGen
    print_info("Regenerating SwiftGen assets/strings...")
    try:
        swiftgen_script = os.path.join(workspace_root, "Scripts", "swiftgen.sh")
        if os.path.exists(swiftgen_script):
            env = os.environ.copy()
            env["SRCROOT"] = workspace_root
            subprocess.run(["/bin/bash", swiftgen_script], env=env, check=True)
            print_success("SwiftGen regenerated successfully.")
        else:
            print_error("swiftgen.sh script not found. Please run SwiftGen manually.")
    except Exception as e:
        print_error(f"Failed to run SwiftGen: {str(e)}")
        
    print_success(f"\nFinished cleaning unused keys successfully!")

if __name__ == "__main__":
    main()
