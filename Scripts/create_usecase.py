#!/usr/bin/env python3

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

def print_error(message):
    print(f"{COLOR_RED}❌ {message}{COLOR_END}")

def to_pascal_case(s):
    if not s:
        return ""
    if '_' in s or ' ' in s or '-' in s:
        words = re.split(r'[\s_\-]+', s)
        return "".join(w[0].upper() + w[1:] for w in words if w)
    else:
        return s[0].upper() + s[1:]

def to_camel_case(s):
    pascal = to_pascal_case(s)
    if not pascal:
        return ""
    return pascal[0].lower() + pascal[1:]

def parse_feature_path(feature_raw):
    # Splits sub-feature path if slash is present
    parts = [p.strip() for p in feature_raw.split('/') if p.strip()]
    if not parts:
        return None, None, ""
        
    pascal_parts = [to_pascal_case(p) for p in parts]
    camel_parts = [to_camel_case(p) for p in parts]
    
    pascal_name = pascal_parts[-1]
    camel_name = camel_parts[-1]
    
    parent_path = "/".join(pascal_parts[:-1])
    return pascal_name, camel_name, parent_path

def append_to_file_before_last_brace(filepath, new_code):
    if not os.path.exists(filepath):
        return False
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
            
        last_brace = content.rfind('}')
        if last_brace == -1:
            return False
            
        new_content = content[:last_brace] + new_code + content[last_brace:]
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(new_content)
        return True
    except Exception as e:
        print_error(f"Error updating {filepath}: {str(e)}")
        return False

def main():
    print(f"{COLOR_BOLD}=== Clean Architecture UseCase Generator ==={COLOR_END}\n")
    
    feature_raw = ""
    usecase_raw = ""
    
    if len(sys.argv) > 2:
        feature_raw = sys.argv[1].strip()
        usecase_raw = sys.argv[2].strip()
    else:
        feature_raw = input("Enter Feature Name (e.g. Post, BookingDetail/BookingReceipt): ").strip()
        usecase_raw = input("Enter UseCase Name (e.g. FetchPostDetail, CreateBooking): ").strip()
        
    if not (feature_raw and usecase_raw):
        print_error("Both Feature Name and UseCase Name are required.")
        sys.exit(1)
        
    # Clean UseCase suffix if typed
    usecase_cleaned = re.sub(r'(?i)UseCase$', '', usecase_raw).strip()
    if not usecase_cleaned:
        print_error("Invalid UseCase Name.")
        sys.exit(1)
        
    pascal_feature, camel_feature, parent_path = parse_feature_path(feature_raw)
    if not pascal_feature:
        print_error("Invalid Feature Name.")
        sys.exit(1)
        
    usecase_pascal = to_pascal_case(usecase_cleaned)
    usecase_camel = to_camel_case(usecase_cleaned)
    
    # Get Workspace Root
    script_dir = os.path.dirname(os.path.realpath(__file__))
    workspace_root = os.path.dirname(script_dir)
    
    # Locate project folder
    proj_folder_name = "MySwiftUIProject"
    for item in os.listdir(workspace_root):
        if item.endswith(".xcodeproj"):
            proj_folder_name = item[:-10]
            break
            
    src_root = os.path.join(workspace_root, proj_folder_name)
    
    # Validate feature existence (warn if not exists, but allow)
    feature_presentation_dir = os.path.join(src_root, "Presentation", "Feature", parent_path, pascal_feature)
    if not os.path.exists(feature_presentation_dir):
        print_info(f"Feature Presentation directory '{os.path.relpath(feature_presentation_dir, workspace_root)}' does not exist yet. You can still generate the UseCase standalone.")
        
    # File details
    usecase_filename = f"{usecase_pascal}UseCase.swift"
    usecase_dir = os.path.join(src_root, "Domain", "UseCase", parent_path)
    usecase_file_path = os.path.join(usecase_dir, usecase_filename)
    
    if os.path.exists(usecase_file_path):
        print_error(f"UseCase file already exists at: {os.path.relpath(usecase_file_path, workspace_root)}")
        sys.exit(1)
        
    # Determine guessed repository properties
    repository_type = f"{pascal_feature}Repository"
    repository_key = f"{camel_feature}Repository"
    
    # Build UseCase template
    usecase_code = f"""//
//  {usecase_pascal}UseCase.swift
//  {proj_folder_name}
//
//  Created by UseCase Generator.
//

import Foundation

public protocol {usecase_pascal}UseCase: Sendable {{
    func execute() async throws
}}

public final class {usecase_pascal}UseCaseImpl: {usecase_pascal}UseCase {{
    @Injected(\\.{repository_key}) private var repository: {repository_type}

    public init() {{}}

    public func execute() async throws {{
        // TODO: Implement your business logic
    }}
}}
"""
    
    # Write file
    os.makedirs(usecase_dir, exist_ok=True)
    try:
        with open(usecase_file_path, 'w', encoding='utf-8') as f:
            f.write(usecase_code)
        print_success(f"Generated UseCase File: {os.path.relpath(usecase_file_path, workspace_root)}")
    except Exception as e:
        print_error(f"Failed to write UseCase file: {str(e)}")
        sys.exit(1)
        
    # DI Registration
    di_usecase_path = os.path.join(src_root, "Core", "DI", "DiContainer+UseCase.swift")
    di_registration_code = f"""
    public var {usecase_camel}UseCase: Factory<{usecase_pascal}UseCase> {{
        Factory {{ {usecase_pascal}UseCaseImpl() }}
    }}
"""
    if append_to_file_before_last_brace(di_usecase_path, di_registration_code):
        print_success(f"Registered UseCase in: {os.path.relpath(di_usecase_path, workspace_root)}")
    else:
        print_error(f"Could not register in DiContainer+UseCase.swift automatically. Please register it manually.")

    print_success(f"\nUseCase '{usecase_pascal}UseCase' boilerplate generation completed!")

if __name__ == "__main__":
    main()
