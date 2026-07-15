#!/usr/bin/env python3
#
#  remove_feature.py
#  MySwiftUIProject
#
#  Created by Antigravity on 15/07/26.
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

def parse_feature_path(raw_name):
    # Splits by '/' to handle sub-features / feature grouping
    parts = [p.strip() for p in raw_name.split('/') if p.strip()]
    if not parts:
        return "", "", ""
        
    formatted_parts = []
    for part in parts:
        words = re.findall(r'[A-Z]?[a-z0-9]+|[A-Z]+(?=[A-Z][a-z0-9]|\b)', part)
        if not words:
            words = [part]
        formatted_parts.append("".join(w.capitalize() for w in words))
        
    parent_path = os.path.join(*formatted_parts[:-1]) if len(formatted_parts) > 1 else ""
    
    # Format the actual feature (the last part)
    feature_raw = parts[-1]
    words = re.findall(r'[A-Z]?[a-z0-9]+|[A-Z]+(?=[A-Z][a-z0-9]|\b)', feature_raw)
    if not words:
        words = [feature_raw]
    pascal = "".join(w.capitalize() for w in words)
    camel = pascal[0].lower() + pascal[1:]
    
    return pascal, camel, parent_path

def clean_empty_directories(path, root_limit):
    """Recursively deletes empty directories up to the root_limit."""
    if not os.path.isdir(path) or path == root_limit:
        return
    
    # Clean children first
    for item in os.listdir(path):
        item_path = os.path.join(path, item)
        if os.path.isdir(item_path):
            clean_empty_directories(item_path, root_limit)
            
    # Check if empty now
    if not os.listdir(path):
        try:
            os.rmdir(path)
            print_success(f"Removed empty directory: {os.path.relpath(path, root_limit)}")
        except Exception:
            pass

def remove_from_file(filepath, pattern, description):
    if not os.path.exists(filepath):
        return False
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
            
        new_content, count = re.subn(pattern, '', content, flags=re.MULTILINE)
        if count > 0:
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(new_content)
            print_success(f"Removed {description} from {os.path.basename(filepath)}")
            return True
        return False
    except Exception as e:
        print_error(f"Error modifying {filepath}: {str(e)}")
        return False

def count_cases_in_enum(filepath, enum_name):
    """Simple parser to count the number of cases in a Swift enum."""
    if not os.path.exists(filepath):
        return 0
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # Find the enum body content
        match = re.search(r'public\s+enum\s+' + enum_name + r'\s*:[^\{]+\{([^\}]+)\}', content, flags=re.MULTILINE)
        if not match:
            return 0
        
        body = match.group(1)
        # Find all occurrences of "case " in the body
        cases = re.findall(r'\bcase\b', body)
        return len(cases)
    except Exception:
        return 0

def main():
    print(f"{COLOR_BOLD}=== Clean Architecture & MVVM-R Feature Remover ==={COLOR_END}\n")
    
    # 1. Gather Inputs
    feature_raw = ""
    if len(sys.argv) > 1:
        feature_raw = sys.argv[1].strip()
    else:
        feature_raw = input("Enter Feature Name to delete (e.g. ChatRoom, BookingDetail/BookingDetailReceipt): ").strip()
        
    if not feature_raw:
        print_error("Feature Name cannot be empty.")
        sys.exit(1)
        
    pascal, camel, parent_path = parse_feature_path(feature_raw)
    if not pascal:
        print_error("Invalid Feature Name.")
        sys.exit(1)
        
    # Get Workspace Root
    script_dir = os.path.dirname(os.path.realpath(__file__))
    workspace_root = os.path.dirname(script_dir)
    src_root = os.path.join(workspace_root, "MySwiftUIProject")
    
    # Determine files to delete
    feature_dir = os.path.join(src_root, "Presentation", "Feature", parent_path, pascal)
    
    # Confirmation
    confirm = input(f"\n{COLOR_BOLD}Are you sure you want to delete and deregister '{feature_raw}'? (y/N): {COLOR_END}").strip().lower()
    if confirm != 'y' and confirm != 'yes':
        print_info("Cancelled.")
        sys.exit(0)
        
    print_info(f"Removing feature: '{pascal}'...")

    # 2. Delete Feature Directory
    if os.path.exists(feature_dir):
        try:
            shutil.rmtree(feature_dir)
            print_success(f"Deleted feature directory: {os.path.relpath(feature_dir, workspace_root)}")
        except Exception as e:
            print_error(f"Failed to delete {feature_dir}: {str(e)}")
    else:
        print_info(f"Feature directory not found at: {os.path.relpath(feature_dir, workspace_root)}")

    # 3. Clean up Domain and Data files
    ca_files = [
        os.path.join(src_root, "Domain", "Entity", parent_path, f"{pascal}.swift"),
        os.path.join(src_root, "Domain", "Repository", parent_path, f"{pascal}Repository.swift"),
        os.path.join(src_root, "Domain", "UseCase", parent_path, f"Fetch{pascal}UseCase.swift"),
        os.path.join(src_root, "Data", "Repository", parent_path, f"{pascal}RepositoryImpl.swift"),
        os.path.join(src_root, "Data", "Mapper", parent_path, f"{pascal}Mapper.swift")
    ]
    
    for filepath in ca_files:
        if os.path.exists(filepath):
            try:
                os.remove(filepath)
                print_success(f"Deleted: {os.path.relpath(filepath, workspace_root)}")
            except Exception as e:
                print_error(f"Failed to delete {filepath}: {str(e)}")

    # Clean up empty directories recursively in each architecture layer
    clean_empty_directories(os.path.join(src_root, "Presentation", "Feature"), src_root)
    clean_empty_directories(os.path.join(src_root, "Domain", "Entity"), src_root)
    clean_empty_directories(os.path.join(src_root, "Domain", "Repository"), src_root)
    clean_empty_directories(os.path.join(src_root, "Domain", "UseCase"), src_root)
    clean_empty_directories(os.path.join(src_root, "Data", "Repository"), src_root)
    clean_empty_directories(os.path.join(src_root, "Data", "Mapper"), src_root)

    # 4. Routing & DI Deregistrations
    print_info("Starting deregistrations...")

    has_parent = len(parent_path) > 0
    parent_pascal = parent_path if has_parent else ""
    parent_camel = parent_pascal[0].lower() + parent_pascal[1:] if has_parent else ""
    parent_route_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "Routes", f"{parent_pascal}Route.swift") if has_parent else ""
    parent_dest_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "Destinations", f"{parent_pascal}Destination.swift") if has_parent else ""

    delete_parent_route = False

    if has_parent and os.path.exists(parent_route_path):
        # We need to remove from the parent route file
        remove_from_file(
            parent_dest_path,
            rf'^\s*case {camel}\n?',
            f"case {camel} from destination"
        )
        # Handle trailing/leading commas if destinations are comma-separated
        remove_from_file(parent_dest_path, rf',\s*{camel}', f"case comma from destination")
        remove_from_file(parent_dest_path, rf'{camel}\s*,', f"case comma from destination")

        remove_from_file(
            parent_route_path,
            rf'^\s*case {camel}\n?',
            f"case {camel} from route enum"
        )
        remove_from_file(
            parent_route_path,
            rf'^\s*case \.{camel}:\s*(?:\n\s*)?return\s+\.{camel}\n?',
            "case mapping from destination mapper"
        )
        remove_from_file(
            parent_route_path,
            rf'^\s*case \.{camel}:\s*(?:\n\s*)?factory\.make{pascal}View\(\)\n?',
            "case builder from makeView mapper"
        )
        
        # Check if parent route enum has no other cases left
        cases_left = count_cases_in_enum(parent_route_path, f"{parent_pascal}Route")
        if cases_left == 0:
            print_info(f"Parent route '{parent_pascal}' has no remaining sub-features. Deleting parent route files...")
            delete_parent_route = True
            try:
                os.remove(parent_route_path)
                os.remove(parent_dest_path)
                print_success(f"Deleted parent route: {os.path.relpath(parent_route_path, workspace_root)}")
                print_success(f"Deleted parent destination: {os.path.relpath(parent_dest_path, workspace_root)}")
            except Exception as e:
                print_error(f"Failed to delete parent route files: {str(e)}")

    # Clean up empty parent route subdirectories
    clean_empty_directories(os.path.join(src_root, "Presentation", "Shared", "Navigation", "Routes"), src_root)
    clean_empty_directories(os.path.join(src_root, "Presentation", "Shared", "Navigation", "Destinations"), src_root)

    # 5. Global Router Deregistration (if it was a standalone route OR parent route is deleted)
    if not has_parent or delete_parent_route:
        target_pascal = parent_pascal if delete_parent_route else pascal
        target_camel = parent_camel if delete_parent_route else camel
        
        print_info(f"Removing global route registration for '{target_pascal}'...")
        
        dest_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "AppRouteDestination.swift")
        remove_from_file(
            dest_path,
            rf'^\s*case {target_camel}\({target_pascal}Destination\)\n?',
            "global destination mapping"
        )
        
        route_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "Routes", "AppRoute.swift")
        remove_from_file(
            route_path,
            rf'^\s*case {target_camel}\({target_pascal}Route\)\n?',
            "global route enum case"
        )
        remove_from_file(
            route_path,
            rf'^\s*case \.{target_camel}\(let subRoute\):\s*return \.{target_camel}\(subRoute\.{target_camel}Destination\)\n?',
            "global route destination mapper"
        )
        remove_from_file(
            route_path,
            rf'^\s*case \.{target_camel}\(let subRoute\):\s*subRoute\.makeView\(factory: factory\)\n?',
            "global route view builder"
        )
        
        # If it was a standalone route (not a sub-feature), delete its route/destination files
        if not has_parent:
            standalone_route_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "Routes", f"{pascal}Route.swift")
            standalone_dest_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "Destinations", f"{pascal}Destination.swift")
            for fp in (standalone_route_path, standalone_dest_path):
                if os.path.exists(fp):
                    try:
                        os.remove(fp)
                        print_success(f"Deleted: {os.path.relpath(fp, workspace_root)}")
                    except Exception as e:
                        print_error(f"Failed to delete {fp}: {str(e)}")

    # 6. Remove ViewFactory builder method
    factory_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "ViewFactory.swift")
    remove_from_file(
        factory_path,
        r'^\s*@ViewBuilder\s+public\s+func\s+make' + pascal + r'View\(\)\s*->\s*some\s+View\s*\{\s*' + pascal + r'View\(viewModel:\s*' + pascal + r'ViewModel\(\)\)\s*\}\n?',
        "ViewFactory builder method"
    )

    # 7. Remove DI Resolving registrations
    di_usecase_path = os.path.join(src_root, "Core", "DI", "DiContainer+UseCase.swift")
    remove_from_file(
        di_usecase_path,
        r'^\s*public\s+var\s+fetch' + pascal + r'UseCase:\s*Factory<Fetch' + pascal + r'UseCase>\s*\{\s*Factory\s*\{\s*Fetch' + pascal + r'UseCaseImpl\(\)\s*\}\s*\}\n?',
        "DI UseCase registration"
    )
    
    di_repo_path = os.path.join(src_root, "Core", "DI", "DiContainer+Repository.swift")
    remove_from_file(
        di_repo_path,
        r'^\s*public\s+var\s+' + camel + r'Repository:\s*Factory<' + pascal + r'Repository>\s*\{\s*Factory\(cached:\s*true\)\s*\{\s*' + pascal + r'RepositoryImpl\(\)\s*\}\s*\}\n?',
        "DI Repository registration"
    )

    di_mapper_path = os.path.join(src_root, "Core", "DI", "DiContainer+Mapper.swift")
    remove_from_file(
        di_mapper_path,
        r'^\s*public\s+var\s+' + camel + r'Mapper:\s*Factory<' + pascal + r'Mapper>\s*\{\s*Factory\(cached:\s*true\)\s*\{\s*' + pascal + r'Mapper\(\)\s*\}\s*\}\n?',
        "DI Mapper registration"
    )

    print_success(f"\n{COLOR_BOLD}Feature '{feature_raw}' has been successfully removed and clean-up completed!{COLOR_END}")

if __name__ == "__main__":
    main()
