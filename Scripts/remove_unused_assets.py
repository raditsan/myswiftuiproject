#!/usr/bin/env python3

import os
import sys
import re
import shutil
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

def to_camel_case(name):
    # Split by non-alphanumeric characters
    parts = re.split(r'[^a-zA-Z0-9]+', name)
    parts = [p for p in parts if p]
    if not parts:
        return ""
    
    first = parts[0]
    if first.isupper():
        first = first.lower()
    else:
        first = first[0].lower() + first[1:] if len(first) > 0 else ""
        
    result = first
    for part in parts[1:]:
        result += part[0].upper() + part[1:] if len(part) > 0 else ""
    return result

def main():
    print(f"{COLOR_BOLD}=== Unused Assets Cleaner ==={COLOR_END}\n")
    
    script_dir = os.path.dirname(os.path.realpath(__file__))
    workspace_root = os.path.dirname(script_dir)
    
    # Locate project directory
    proj_folder_name = "MySwiftUIProject"
    for item in os.listdir(workspace_root):
        if item.endswith(".xcodeproj"):
            proj_folder_name = item[:-10]
            break
            
    src_root = os.path.join(workspace_root, proj_folder_name)
    
    # Locate Assets.xcassets
    assets_path = None
    for root, dirs, files in os.walk(src_root):
        if root.endswith("Assets.xcassets"):
            assets_path = root
            break
            
    if not assets_path:
        print_error("Assets.xcassets not found in the project.")
        sys.exit(1)
        
    print_info(f"Scanning assets in: {os.path.relpath(assets_path, workspace_root)}")
    
    # Scan for imageset and colorset folders
    assets = []
    ignore_sets = {"AppIcon.appiconset", "AccentColor.colorset"}
    
    for root, dirs, files in os.walk(assets_path):
        for d in dirs:
            if d.endswith(".imageset") or d.endswith(".colorset"):
                if d not in ignore_sets:
                    assets.append(os.path.join(root, d))
                    
    if not assets:
        print_success("No customizable assets found in Assets.xcassets.")
        sys.exit(0)
        
    print_info(f"Found {len(assets)} asset(s) to check.")
    
    # Gather Swift source files (excluding Generated folder)
    swift_files = []
    exclude_folders = {"Generated", ".git", "DerivedData", ".gemini", "build"}
    for root, dirs, files in os.walk(src_root):
        dirs[:] = [d for d in dirs if d not in exclude_folders]
        for file in files:
            if file.endswith(".swift"):
                swift_files.append(os.path.join(root, file))
                
    print_info(f"Scanning {len(swift_files)} Swift source files...")
    
    # Read Swift files into memory
    swift_contents = []
    for sf in swift_files:
        try:
            with open(sf, 'r', encoding='utf-8', errors='ignore') as f:
                swift_contents.append(f.read())
        except Exception as e:
            print_error(f"Error reading {sf}: {str(e)}")
            
    # Check each asset usage
    unused_assets = []
    for asset_path in assets:
        basename = os.path.basename(asset_path)
        asset_name = os.path.splitext(basename)[0]
        camel_name = to_camel_case(asset_name)
        
        # Possible usage string patterns
        patterns = [
            f"Asset.Images.{camel_name}",
            f"Asset.Colors.{camel_name}",
            f".{camel_name}",
            f'"{asset_name}"'
        ]
        
        is_used = False
        for content in swift_contents:
            if any(p in content for p in patterns):
                is_used = True
                break
                
        if not is_used:
            unused_assets.append(asset_path)
            
    if not unused_assets:
        print_success("Awesome! All assets are currently in use.")
        sys.exit(0)
        
    print_info(f"\nFound {len(unused_assets)} unused asset(s):")
    for ap in sorted(unused_assets):
        rel = os.path.relpath(ap, assets_path)
        print(f"  - {COLOR_YELLOW}{rel}{COLOR_END}")
        
    # Ask for confirmation
    confirm = input(f"\n{COLOR_BOLD}Do you want to delete these {len(unused_assets)} unused asset folder(s)? (y/N): {COLOR_END}").strip().lower()
    if confirm != 'y' and confirm != 'yes':
        print_info("Cancelled.")
        sys.exit(0)
        
    print_info("\nStarting removal...")
    for ap in unused_assets:
        try:
            shutil.rmtree(ap)
            print_success(f"Deleted: {os.path.relpath(ap, workspace_root)}")
        except Exception as e:
            print_error(f"Failed to delete {ap}: {str(e)}")
            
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
        
    print_success(f"\nFinished cleaning unused assets successfully!")

if __name__ == "__main__":
    main()
