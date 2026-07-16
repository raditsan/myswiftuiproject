#!/usr/bin/env python3
#
#  check_di_integrity.py
#  MySwiftUIProject
#
#  Created by Antigravity on 16/07/26.
#

import os
import sys
import re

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

def print_warning(message):
    print(f"{COLOR_YELLOW}⚠️ {message}{COLOR_END}")

def print_error(message):
    print(f"{COLOR_RED}❌ {message}{COLOR_END}")

def main():
    print(f"{COLOR_BOLD}=== Dependency Injection (DI) Integrity Checker ==={COLOR_END}\n")
    
    script_dir = os.path.dirname(os.path.realpath(__file__))
    workspace_root = os.path.dirname(script_dir)
    
    # Locate project directory
    proj_folder_name = "MySwiftUIProject"
    for item in os.listdir(workspace_root):
        if item.endswith(".xcodeproj"):
            proj_folder_name = item[:-10]
            break
            
    src_root = os.path.join(workspace_root, proj_folder_name)
    di_dir = os.path.join(src_root, "Core", "DI")
    
    if not os.path.exists(di_dir):
        print_error(f"DI directory not found at: {os.path.relpath(di_dir, workspace_root)}")
        sys.exit(1)
        
    # Read DI container registration files
    di_files = {}
    for filename in os.listdir(di_dir):
        if filename.endswith(".swift"):
            filepath = os.path.join(di_dir, filename)
            try:
                with open(filepath, 'r', encoding='utf-8') as f:
                    di_files[filename] = f.read()
            except Exception as e:
                print_error(f"Error reading DI file {filename}: {str(e)}")
                
    di_all_content = "\n".join(di_files.values())
    
    issues_found = False
    
    # ==========================================
    # Part 1: Check Missing DI Registrations
    # ==========================================
    print_info("Checking for missing DI registrations...")
    
    # 1. Check UseCases
    usecase_dir = os.path.join(src_root, "Domain", "UseCase")
    if os.path.exists(usecase_dir):
        for root, dirs, files in os.walk(usecase_dir):
            for file in files:
                if file.endswith("UseCase.swift"):
                    filepath = os.path.join(root, file)
                    with open(filepath, 'r', encoding='utf-8') as f:
                        content = f.read()
                    # Find implementation class name (e.g. FetchPostsUseCaseImpl)
                    classes = re.findall(r'public\s+final\s+class\s+([A-Za-z0-9_]+Impl)', content)
                    for cls in classes:
                        if cls not in di_all_content:
                            print_warning(f"UseCase implementation '{cls}' is defined but not registered in DI UseCase container.")
                            issues_found = True
                            
    # 2. Check Repositories
    repo_impl_dir = os.path.join(src_root, "Data", "Repository")
    if os.path.exists(repo_impl_dir):
        for root, dirs, files in os.walk(repo_impl_dir):
            for file in files:
                if file.endswith("RepositoryImpl.swift"):
                    filepath = os.path.join(root, file)
                    with open(filepath, 'r', encoding='utf-8') as f:
                        content = f.read()
                    classes = re.findall(r'public\s+final\s+class\s+([A-Za-z0-9_]+RepositoryImpl)', content)
                    for cls in classes:
                        if cls not in di_all_content:
                            print_warning(f"Repository implementation '{cls}' is defined but not registered in DI Repository container.")
                            issues_found = True

    # 3. Check Mappers
    mapper_dir = os.path.join(src_root, "Data", "Mapper")
    if os.path.exists(mapper_dir):
        for root, dirs, files in os.walk(mapper_dir):
            for file in files:
                if file.endswith("Mapper.swift"):
                    filepath = os.path.join(root, file)
                    with open(filepath, 'r', encoding='utf-8') as f:
                        content = f.read()
                    classes = re.findall(r'public\s+final\s+class\s+([A-Za-z0-9_]+Mapper)', content)
                    for cls in classes:
                        if cls not in di_all_content:
                            print_warning(f"Mapper class '{cls}' is defined but not registered in DI Mapper container.")
                            issues_found = True
                            
    # ==========================================
    # Part 2: Check Unused DI Factory Registrations
    # ==========================================
    print_info("\nChecking for registered but unused DI factories...")
    
    # Parse registered factory property names
    # Syntax: public var propertyName: Factory<Type>
    factories = []
    for filename, content in di_files.items():
        matches = re.findall(r'public\s+var\s+([A-Za-z0-9_]+)\s*:\s*Factory<', content)
        for m in matches:
            factories.append((m, filename))
            
    # Gather all Swift files excluding DI folder and Generated folder
    swift_files = []
    exclude_folders = {"Generated", "DI", ".git", "DerivedData", ".gemini", "build"}
    for root, dirs, files in os.walk(src_root):
        dirs[:] = [d for d in dirs if d not in exclude_folders]
        for file in files:
            if file.endswith(".swift"):
                swift_files.append(os.path.join(root, file))
                
    # Read Swift contents
    swift_contents = []
    for sf in swift_files:
        try:
            with open(sf, 'r', encoding='utf-8', errors='ignore') as f:
                swift_contents.append(f.read())
        except Exception:
            pass
            
    # Search each factory usage via @Injected(\.propertyName)
    for factory_name, filename in factories:
        # Search for pattern: \.factoryName
        injection_pattern = f"\\.{factory_name}"
        is_used = False
        for content in swift_contents:
            if injection_pattern in content:
                is_used = True
                break
                
        if not is_used:
            print_warning(f"Factory property '\\.{factory_name}' (registered in {filename}) is never injected/resolved in the app.")
            issues_found = True
            
    if not issues_found:
        print_success("DI Container check passed! All dependencies are properly registered and used.")
    else:
        print_info("\nFinished integrity check with warnings. Please verify your registrations.")

if __name__ == "__main__":
    main()
