#!/usr/bin/env python3
#
#  rename_project.py
#  MySwiftUIProject
#
#  Created by raditsan on 15/07/26.
#

import os
import sys
import re
import shutil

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

def main():
    print(f"{COLOR_BOLD}=== Xcode Project Configurator & Renamer ==={COLOR_END}\n")
    
    # 1. Gather Inputs
    if len(sys.argv) >= 4:
        new_proj_name = sys.argv[1].strip()
        new_app_name = sys.argv[2].strip()
        new_bundle_id = sys.argv[3].strip()
    else:
        new_proj_name = input("Enter new Xcode Project Name (e.g. MyNewApp, no spaces): ").strip()
        new_app_name = input("Enter new App Display Name (e.g. My New App): ").strip()
        new_bundle_id = input("Enter new Bundle Identifier (e.g. com.company.mynewapp): ").strip()
    
    if not new_proj_name or not new_app_name or not new_bundle_id:
        print_error("All arguments are required. Configuration cancelled.")
        sys.exit(1)
        
    if " " in new_proj_name:
        print_error("Project Name cannot contain spaces.")
        sys.exit(1)
        
    old_proj_name = "MySwiftUIProject"
    old_bundle_id = "id.kucingoyen.myswiftuiproject"
    
    # Absolute paths
    script_dir = os.path.dirname(os.path.realpath(__file__))
    workspace_root = os.path.dirname(script_dir)
    
    print_info(f"Root path: {workspace_root}")
    print_info(f"Renaming project: '{old_proj_name}' -> '{new_proj_name}'")
    print_info(f"Setting App Name: '{new_app_name}'")
    print_info(f"Setting Bundle Identifier: '{new_bundle_id}'")
    print("")
    
    # Ask for confirmation if running interactively
    if len(sys.argv) < 4:
        confirm = input(f"{COLOR_BOLD}Are you sure you want to proceed? (y/N): {COLOR_END}").strip().lower()
        if confirm != 'y' and confirm != 'yes':
            print_info("Cancelled by user.")
            sys.exit(0)
            
    # 2. Modify text contents in files recursively
    print_info("Processing text replacements in files...")
    
    # Exclude certain file patterns and directories
    exclude_dirs = {'.git', '.build', 'DerivedData', '.gemini', 'build', 'xcuserdata'}
    exclude_files = {'rename_project.py', 'rename_project.sh', '.DS_Store', 'project.xcworkspace'}
    
    extensions_to_replace = {
        '.swift', '.plist', '.strings', '.yml', '.yaml', '.json', '.sh', '.md', 
        '.xcconfig', '.pbxproj', '.xcscheme', '.storyboard', '.xib', '.claudemd', '.cursorrules'
    }
    
    for root, dirs, files in os.walk(workspace_root):
        # Prune excluded directories
        dirs[:] = [d for d in dirs if d not in exclude_dirs]
        
        for file in files:
            if file in exclude_files:
                continue
                
            _, ext = os.path.splitext(file)
            if ext in extensions_to_replace or file in ('Podfile', 'Fastfile', '.cursorrules', '.claudemd'):
                filepath = os.path.join(root, file)
                
                try:
                    with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                        content = f.read()
                        
                    modified = False
                    
                    # Replace project name references
                    if old_proj_name in content:
                        content = content.replace(old_proj_name, new_proj_name)
                        modified = True
                        
                    # Replace bundle ID references (for main app)
                    if old_bundle_id in content:
                        content = content.replace(old_bundle_id, new_bundle_id)
                        modified = True
                        
                    # Replace test bundle identifiers specifically in project.pbxproj
                    if file == 'project.pbxproj':
                        if "info.radits.myswiftuiproject.MySwiftUIProjectTests" in content:
                            content = content.replace("info.radits.myswiftuiproject.MySwiftUIProjectTests", f"{new_bundle_id}Tests")
                            modified = True
                        if "info.radits.myswiftuiproject.MySwiftUIProjectUITests" in content:
                            content = content.replace("info.radits.myswiftuiproject.MySwiftUIProjectUITests", f"{new_bundle_id}UITests")
                            modified = True
                            
                    # Modify APP_NAME configurations inside Config files
                    if file in ('Debug.xcconfig', 'Release.xcconfig'):
                        # Replace APP_NAME = ...
                        content = re.sub(r'APP_NAME\s*=\s*.*', f'APP_NAME = {new_app_name}', content)
                        modified = True
                        
                    if modified:
                        with open(filepath, 'w', encoding='utf-8') as f:
                            f.write(content)
                        # print(f"Updated: {os.path.relpath(filepath, workspace_root)}")
                except Exception as e:
                    print_error(f"Error updating file {file}: {str(e)}")
                    
    print_success("Text replacements completed.")

    # 3. Rename files and folders physical paths
    print_info("Renaming folders and files...")
    
    renames = [
        # Rename scheme file
        (
            os.path.join(workspace_root, f"{old_proj_name}.xcodeproj/xcshareddata/xcschemes/{old_proj_name}.xcscheme"),
            os.path.join(workspace_root, f"{old_proj_name}.xcodeproj/xcshareddata/xcschemes/{new_proj_name}.xcscheme")
        ),
        # Rename project-named files inside source directories first
        (os.path.join(workspace_root, f"{old_proj_name}/{old_proj_name}App.swift"), os.path.join(workspace_root, f"{old_proj_name}/{new_proj_name}App.swift")),
        (os.path.join(workspace_root, f"{old_proj_name}/{old_proj_name}.storekit"), os.path.join(workspace_root, f"{old_proj_name}/{new_proj_name}.storekit")),
        (os.path.join(workspace_root, f"{old_proj_name}Tests/{old_proj_name}Tests.swift"), os.path.join(workspace_root, f"{old_proj_name}Tests/{new_proj_name}Tests.swift")),
        (os.path.join(workspace_root, f"{old_proj_name}UITests/{old_proj_name}UITests.swift"), os.path.join(workspace_root, f"{old_proj_name}UITests/{new_proj_name}UITests.swift")),
        (os.path.join(workspace_root, f"{old_proj_name}UITests/{old_proj_name}UITestsLaunchTests.swift"), os.path.join(workspace_root, f"{old_proj_name}UITests/{new_proj_name}UITestsLaunchTests.swift")),
        # Rename main source code directories
        (os.path.join(workspace_root, old_proj_name), os.path.join(workspace_root, new_proj_name)),
        (os.path.join(workspace_root, f"{old_proj_name}Tests"), os.path.join(workspace_root, f"{new_proj_name}Tests")),
        (os.path.join(workspace_root, f"{old_proj_name}UITests"), os.path.join(workspace_root, f"{new_proj_name}UITests")),
        # Rename xcodeproj directory last
        (os.path.join(workspace_root, f"{old_proj_name}.xcodeproj"), os.path.join(workspace_root, f"{new_proj_name}.xcodeproj")),
    ]
    
    for old_path, new_path in renames:
        if os.path.exists(old_path):
            # Avoid self-rename collision if old_path == new_path
            if os.path.abspath(old_path) == os.path.abspath(new_path):
                print_info(f"Source and destination are the same (skipping): {os.path.relpath(old_path, workspace_root)}")
                continue
                
            try:
                # Ensure parent directories exist
                os.makedirs(os.path.dirname(new_path), exist_ok=True)
                
                # If destination already exists, remove it first to avoid nesting or collisions
                if os.path.exists(new_path):
                    if os.path.isdir(new_path):
                        shutil.rmtree(new_path)
                    else:
                        os.remove(new_path)
                    print_info(f"Removed pre-existing destination: {os.path.relpath(new_path, workspace_root)}")
                
                shutil.move(old_path, new_path)
                print_info(f"Moved: {os.path.relpath(old_path, workspace_root)} -> {os.path.relpath(new_path, workspace_root)}")
            except Exception as e:
                print_error(f"Failed to move {old_path} to {new_path}: {str(e)}")
        else:
            # We check if it is already renamed
            alt_new_path = old_path.replace(old_proj_name, new_proj_name)
            if not os.path.exists(alt_new_path):
                print_info(f"Path not found (skipping): {os.path.relpath(old_path, workspace_root)}")
                
    # 4. Clean user-specific build workspace settings (xcuserdata) to prevent Xcode caching issues
    print_info("Cleaning Xcode user state files to prevent indexing conflicts...")
    new_xcodeproj_path = os.path.join(workspace_root, f"{new_proj_name}.xcodeproj")
    
    # Remove userdata / workspaces
    userdata_dir = os.path.join(new_xcodeproj_path, "xcuserdata")
    if os.path.exists(userdata_dir):
        try:
            shutil.rmtree(userdata_dir)
            print_info("Removed Xcode local user cache configurations.")
        except Exception as e:
            print_error(f"Failed to remove {userdata_dir}: {str(e)}")
            
    workspace_dir = os.path.join(new_xcodeproj_path, "project.xcworkspace/xcuserdata")
    if os.path.exists(workspace_dir):
        try:
            shutil.rmtree(workspace_dir)
        except Exception:
            pass
            
    # 5. Create new Generated folder and run SwiftGen to generate updated localization & asset files
    new_generated_dir = os.path.join(workspace_root, f"{new_proj_name}/Generated")
    os.makedirs(new_generated_dir, exist_ok=True)
    with open(os.path.join(new_generated_dir, ".gitkeep"), 'w') as f:
        f.write("# Placeholder to force Git tracking of this Generated folder\n")
        
    print_info("Running SwiftGen to generate updated localization and asset files...")
    swiftgen_cmd = None
    for path in ['/opt/homebrew/bin/swiftgen', '/usr/local/bin/swiftgen', 'swiftgen']:
        if shutil.which(path) or os.path.exists(path):
            swiftgen_cmd = path
            break
            
    if swiftgen_cmd:
        import subprocess
        try:
            result = subprocess.run([swiftgen_cmd, 'config', 'run', '--config', 'swiftgen.yml'], 
                                   cwd=workspace_root, capture_output=True, text=True)
            if result.returncode == 0:
                print_success("SwiftGen execution completed successfully.")
            else:
                print_error(f"SwiftGen run failed:\n{result.stderr}")
        except Exception as e:
            print_error(f"Failed to execute SwiftGen: {str(e)}")
    else:
        print_error("SwiftGen not found in PATH or standard homebrew location. Please run 'swiftgen' manually.")

    print_success(f"Project configuration successfully updated to '{new_proj_name}'!")
    print_info(f"Please open '{new_proj_name}.xcodeproj' in Xcode and build.")
    
if __name__ == "__main__":
    main()
