#!/usr/bin/env python3
#
#  run_tests.py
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

def get_available_simulator():
    """Finds a booted or first available iPhone simulator."""
    try:
        output = subprocess.check_output(["xcrun", "simctl", "list", "devices"], text=True)
        
        # Look for booted iPhone devices first
        booted_match = re.search(r'^\s*(iPhone\s+[^\(]+)\(([a-fA-F0-9\-]+)\)\s*\(Booted\)', output, re.MULTILINE)
        if booted_match:
            return booted_match.group(1).strip(), booted_match.group(2)
            
        # Fallback to any iPhone simulator under the latest iOS
        iphones = re.findall(r'^\s*(iPhone\s+[^\(]+)\(([a-fA-F0-9\-]+)\)\s*\(Shutdown\)', output, re.MULTILINE)
        if iphones:
            return iphones[0][0].strip(), iphones[0][1]
            
        return "iPhone 15", None
    except Exception:
        return "iPhone 15", None

def main():
    print(f"{COLOR_BOLD}=== Advanced iOS CLI Test Runner ==={COLOR_END}\n")
    
    script_dir = os.path.dirname(os.path.realpath(__file__))
    workspace_root = os.path.dirname(script_dir)
    
    # Locate project directory
    proj_name = "MySwiftUIProject"
    for item in os.listdir(workspace_root):
        if item.endswith(".xcodeproj"):
            proj_name = item[:-10]
            break
            
    print_info("Discovering simulator devices...")
    sim_name, sim_id = get_available_simulator()
    
    dest_clause = f"platform=iOS Simulator,name={sim_name}"
    if sim_id:
        dest_clause += f",id={sim_id}"
        print_success(f"Selected Simulator: {sim_name} (ID: {sim_id})")
    else:
        print_info(f"Using default simulator: {sim_name}")
        
    print_info(f"Running unit tests for scheme '{proj_name}'...\n")
    
    # Build the xcodebuild command
    cmd = [
        "xcodebuild", "test",
        "-project", f"{proj_name}.xcodeproj",
        "-scheme", proj_name,
        "-destination", dest_clause,
        "-quiet" # Reduce build noise, we'll parse the rest
    ]
    
    # Run the test command in a subprocess and stream stdout
    try:
        process = subprocess.Popen(cmd, cwd=workspace_root, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        
        test_case_start_pattern = re.compile(r"Test Case '-\[.*?\.([A-Za-z0-9_]+)\s+([A-Za-z0-9_]+)\]' started\.")
        test_case_pass_pattern = re.compile(r"Test Case '-\[.*?\.([A-Za-z0-9_]+)\s+([A-Za-z0-9_]+)\]' passed\s+\((.*?) seconds\)\.")
        test_case_fail_pattern = re.compile(r"Test Case '-\[.*?\.([A-Za-z0-9_]+)\s+([A-Za-z0-9_]+)\]' failed\s+\((.*?) seconds\)\.")
        error_pattern = re.compile(r"^(.*?):(\d+): error: (.*)")
        summary_pattern = re.compile(r"Executed (\d+) tests, with (\d+) failures")
        
        passed_count = 0
        failed_count = 0
        current_running_test = ""
        errors = []
        
        while True:
            line = process.stdout.readline()
            if not line:
                break
                
            line = line.strip()
            
            # Match started
            match_start = test_case_start_pattern.search(line)
            if match_start:
                cls_name = match_start.group(1)
                method_name = match_start.group(2)
                current_running_test = f"{cls_name}.{method_name}"
                sys.stdout.write(f"\r⏳ Running: {current_running_test}...")
                sys.stdout.flush()
                continue
                
            # Match passed
            match_pass = test_case_pass_pattern.search(line)
            if match_pass:
                cls_name = match_pass.group(1)
                method_name = match_pass.group(2)
                duration = match_pass.group(3)
                # Clear line and print success
                sys.stdout.write("\r\033[K")
                print_success(f"Passed: {cls_name}.{method_name} ({duration}s)")
                passed_count += 1
                current_running_test = ""
                continue
                
            # Match failed
            match_fail = test_case_fail_pattern.search(line)
            if match_fail:
                cls_name = match_fail.group(1)
                method_name = match_fail.group(2)
                duration = match_fail.group(3)
                sys.stdout.write("\r\033[K")
                print_error(f"Failed: {cls_name}.{method_name} ({duration}s)")
                failed_count += 1
                current_running_test = ""
                continue
                
            # Match inline errors
            match_error = error_pattern.search(line)
            if match_error:
                file_path = match_error.group(1)
                line_num = match_error.group(2)
                err_msg = match_error.group(3)
                filename = os.path.basename(file_path)
                errors.append((filename, line_num, err_msg))
                continue
                
            # Match final summary
            match_summary = summary_pattern.search(line)
            if match_summary:
                print(f"\n{COLOR_BOLD}=== Summary ==={COLOR_END}")
                total = match_summary.group(1)
                failures = match_summary.group(2)
                print(f"Total Tests Executed: {total}")
                print(f"Passed: {COLOR_GREEN}{passed_count}{COLOR_END}")
                print(f"Failed: {COLOR_RED}{failures}{COLOR_END}")
                
        process.wait()
        
        # Print failure details if any occurred
        if errors:
            print(f"\n{COLOR_BOLD}{COLOR_RED}=== Failure Details ==={COLOR_END}")
            for filename, line_num, err_msg in errors:
                print(f"  ⚠️  {COLOR_BOLD}{filename}:{line_num}{COLOR_END} -> {err_msg}")
            sys.exit(1)
        elif failed_count > 0:
            sys.exit(1)
        else:
            print_success("\nAll tests passed successfully!")
            sys.exit(0)
            
    except KeyboardInterrupt:
        print_info("\nTest execution interrupted by user.")
        sys.exit(130)
    except Exception as e:
        print_error(f"Failed to run tests: {str(e)}")
        sys.exit(1)

if __name__ == "__main__":
    main()
