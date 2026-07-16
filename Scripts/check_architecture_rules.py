#!/usr/bin/env python3
#
#  check_architecture_rules.py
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
    print(f"{COLOR_BOLD}=== Clean Architecture Boundary Checker ==={COLOR_END}\n")
    
    script_dir = os.path.dirname(os.path.realpath(__file__))
    workspace_root = os.path.dirname(script_dir)
    
    # Locate project directory
    proj_name = "MySwiftUIProject"
    for item in os.listdir(workspace_root):
        if item.endswith(".xcodeproj"):
            proj_name = item[:-10]
            break
            
    src_root = os.path.join(workspace_root, proj_name)
    
    domain_dir = os.path.join(src_root, "Domain")
    presentation_dir = os.path.join(src_root, "Presentation")
    data_dir = os.path.join(src_root, "Data")
    
    violations = []
    
    # ----------------------------------------------------
    # Rule 1: Domain layer must not import UI (SwiftUI, UIKit) or Data Layer
    # ----------------------------------------------------
    if os.path.exists(domain_dir):
        print_info("Scanning Domain Layer...")
        for root, dirs, files in os.walk(domain_dir):
            for file in files:
                if file.endswith(".swift"):
                    filepath = os.path.join(root, file)
                    with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                        for line_idx, line in enumerate(f, 1):
                            # Check UI imports
                            if re.search(r'import\s+(SwiftUI|UIKit)', line):
                                violations.append((file, line_idx, "Domain Layer must not import SwiftUI or UIKit."))
                            
                            # Check reference to Data layer suffixes
                            if re.search(r'\b(RepositoryImpl|Mapper|RemoteDataSource|LocalDataSource|APIClient)\b', line):
                                violations.append((file, line_idx, f"Domain Layer must not reference Data Layer implementations ({line.strip()})."))
                                
    # ----------------------------------------------------
    # Rule 2: Presentation layer must not reference Data Layer implementations directly
    # ----------------------------------------------------
    if os.path.exists(presentation_dir):
        print_info("Scanning Presentation Layer...")
        for root, dirs, files in os.walk(presentation_dir):
            # Skip shared components that might contain helper logic, but scan features
            for file in files:
                if file.endswith(".swift"):
                    filepath = os.path.join(root, file)
                    with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                        for line_idx, line in enumerate(f, 1):
                            # Direct usage of RepositoryImpl, APIClient, Mapper, RemoteDataSource, LocalDataSource
                            if re.search(r'\b(RepositoryImpl|Mapper|RemoteDataSource|LocalDataSource|APIClient)\b', line):
                                violations.append((file, line_idx, f"Presentation Layer must only access UseCases, never Data Layer directly ({line.strip()})."))

    # ----------------------------------------------------
    # Rule 3: Data layer must not access Domain UseCases
    # ----------------------------------------------------
    if os.path.exists(data_dir):
        print_info("Scanning Data Layer...")
        for root, dirs, files in os.walk(data_dir):
            for file in files:
                if file.endswith(".swift"):
                    filepath = os.path.join(root, file)
                    with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
                        for line_idx, line in enumerate(f, 1):
                            # Reference to UseCases
                            if re.search(r'\b[A-Za-z0-9_]+UseCase\b', line) and not "import" in line:
                                violations.append((file, line_idx, f"Data Layer must not access UseCases ({line.strip()})."))
                                
    # ----------------------------------------------------
    # Print Results
    # ----------------------------------------------------
    print("")
    if not violations:
        print_success("Architectural verification passed successfully! No boundary violations found.")
        sys.exit(0)
    else:
        print_error(f"Found {len(violations)} architectural boundary violations:")
        for file, line_num, msg in violations:
            print(f"  ⚠️  {COLOR_BOLD}{file}:{line_num}{COLOR_END} -> {msg}")
        sys.exit(1)

if __name__ == "__main__":
    main()
