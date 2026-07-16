#!/usr/bin/env python3
#
#  create_api_endpoint.py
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

def print_error(message):
    print(f"{COLOR_RED}❌ {message}{COLOR_END}")

def to_pascal_case(s):
    words = re.findall(r'[A-Za-z0-9]+', s)
    return "".join(w.capitalize() for w in words)

def to_camel_case(s):
    pascal = to_pascal_case(s)
    if not pascal:
        return ""
    return pascal[0].lower() + pascal[1:]

def append_to_file_before_last_brace(filepath, new_code):
    if not os.path.exists(filepath):
        return False
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
            
        # Find index of last closing brace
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
    print(f"{COLOR_BOLD}=== API Endpoint Boilerplate Generator ==={COLOR_END}\n")
    
    # 1. Inputs gathering
    group_raw = ""
    endpoint_raw = ""
    method = ""
    path_suffix = ""
    
    if len(sys.argv) > 4:
        group_raw = sys.argv[1].strip()
        endpoint_raw = sys.argv[2].strip()
        method = sys.argv[3].strip().upper()
        path_suffix = sys.argv[4].strip()
    else:
        group_raw = input("Enter Endpoint Group (e.g. Product, User, Post): ").strip()
        endpoint_raw = input("Enter Endpoint Name (e.g. getProductList, createUser): ").strip()
        method = input("Enter HTTP Method (GET, POST, PUT, DELETE, etc.): ").strip().upper()
        path_suffix = input("Enter API Path (e.g. products, users/profile): ").strip()
        
    if not (group_raw and endpoint_raw and method and path_suffix):
        print_error("All inputs are required.")
        sys.exit(1)
        
    group_pascal = to_pascal_case(group_raw)
    group_camel = to_camel_case(group_raw)
    endpoint_camel = to_camel_case(endpoint_raw)
    endpoint_pascal = to_pascal_case(endpoint_raw)
    
    # Check method
    valid_methods = {"GET", "POST", "PUT", "DELETE"}
    if method not in valid_methods:
        print_error(f"Invalid method: {method}. Allowed: {', '.join(valid_methods)}")
        sys.exit(1)
        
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
    
    # Determine model & entity names
    entity_name = f"{group_pascal}Entity"
    dto_name = f"{group_pascal}DTO"
    mapper_name = f"{group_pascal}Mapper"
    
    print_info(f"Generating boilerplate for: {group_pascal}Endpoint.{endpoint_camel} [{method}] -> '{path_suffix}'")

    # 2. Generate Domain Entity (if it doesn't exist)
    entity_path = os.path.join(src_root, "Domain", "Entity", f"{entity_name}.swift")
    if not os.path.exists(entity_path):
        os.makedirs(os.path.dirname(entity_path), exist_ok=True)
        entity_code = f"""//
//  {entity_name}.swift
//  {proj_folder_name}
//
//  Created by API Generator.
//

import Foundation

public struct {entity_name}: Sendable, Hashable {{
    public let id: Int
    public let name: String

    public init(id: Int, name: String) {{
        self.id = id
        self.name = name
    }}
}}
"""
        with open(entity_path, 'w', encoding='utf-8') as f:
            f.write(entity_code)
        print_success(f"Generated Domain Entity: {os.path.relpath(entity_path, workspace_root)}")

    # 3. Generate DTO (if it doesn't exist)
    dto_path = os.path.join(src_root, "Data", "DTO", f"{dto_name}.swift")
    if not os.path.exists(dto_path):
        os.makedirs(os.path.dirname(dto_path), exist_ok=True)
        dto_code = f"""//
//  {dto_name}.swift
//  {proj_folder_name}
//
//  Created by API Generator.
//

import Foundation

public struct {dto_name}: Codable, Sendable {{
    public let id: Int?
    public let name: String?

    public init(id: Int?, name: String?) {{
        self.id = id
        self.name = name
    }}
}}
"""
        with open(dto_path, 'w', encoding='utf-8') as f:
            f.write(dto_code)
        print_success(f"Generated DTO model: {os.path.relpath(dto_path, workspace_root)}")

    # 4. Generate Mapper (if it doesn't exist)
    mapper_path = os.path.join(src_root, "Data", "Mapper", f"{mapper_name}.swift")
    if not os.path.exists(mapper_path):
        os.makedirs(os.path.dirname(mapper_path), exist_ok=True)
        mapper_code = f"""//
//  {mapper_name}.swift
//  {proj_folder_name}
//
//  Created by API Generator.
//

import Foundation

public final class {mapper_name}: Sendable {{
    public init() {{}}

    public func map(_ dto: {dto_name}) -> {entity_name} {{
        {entity_name}(
            id: dto.id ?? 0,
            name: dto.name ?? ""
        )
    }}
}}
"""
        with open(mapper_path, 'w', encoding='utf-8') as f:
            f.write(mapper_code)
        print_success(f"Generated Mapper: {os.path.relpath(mapper_path, workspace_root)}")
        
        # Register Mapper in DI Container
        di_mapper_path = os.path.join(src_root, "Core", "DI", "DiContainer+Mapper.swift")
        di_code = f"""
    public var {group_camel}Mapper: Factory<{mapper_name}> {{
        Factory(cached: true) {{ {mapper_name}() }}
    }}
"""
        if append_to_file_before_last_brace(di_mapper_path, di_code):
            print_success("Registered Mapper in DiContainer+Mapper.swift")

    # 5. Handle Endpoint File
    endpoint_file = os.path.join(src_root, "Data", "Network", "Endpoints", f"{group_pascal}Endpoint.swift")
    
    # Support GET and other methods stubs
    case_arg = ""
    if "id" in path_suffix and method in ("POST", "PUT"):
        case_arg = "(id: Int, body: Data?)"
    elif method in ("POST", "PUT"):
        case_arg = "(body: Data?)"
    elif "id" in path_suffix:
        case_arg = "(id: Int)"
        
    if not os.path.exists(endpoint_file):
        os.makedirs(os.path.dirname(endpoint_file), exist_ok=True)
        # Create a brand new Endpoint Enum file
        method_switch_case = f"        case .{endpoint_camel}:\n            return .{method.lower()}"
        
        path_switch_case = f"        case .{endpoint_camel}:\n            return \"{path_suffix}\""
        if "id" in path_suffix:
            if method in ("POST", "PUT"):
                path_switch_case = f"        case .{endpoint_camel}(let id, _):\n            return \"{path_suffix.replace('{id}', '\\(id)')}\""
            else:
                path_switch_case = f"        case .{endpoint_camel}(let id):\n            return \"{path_suffix.replace('{id}', '\\(id)')}\""
            
        body_switch_case = ""
        if method in ("POST", "PUT"):
            if "id" in path_suffix:
                body_switch_case = f"        case .{endpoint_camel}(_, let data):\n            return data"
            else:
                body_switch_case = f"        case .{endpoint_camel}(let data):\n            return data"
            
        endpoint_code = f"""//
//  {group_pascal}Endpoint.swift
//  {proj_folder_name}
//
//  Created by API Generator.
//

import Foundation

public enum {group_pascal}Endpoint: APIEndpoint {{
    case {endpoint_camel}{case_arg}

    public var baseURL: URL {{
        Bundle.main.apiBaseURL
    }}

    public var path: String {{
        switch self {{
{path_switch_case}
        }}
    }}

    public var method: HTTPMethod {{
        switch self {{
{method_switch_case}
        }}
    }}

    public var headers: [String: String]? {{
        ["Content-Type": "application/json"]
    }}

    public var queryItems: [URLQueryItem]? {{
        return nil
    }}

    public var body: Data? {{
        switch self {{
{body_switch_case}
        default:
            return nil
        }}
    }}
}}
"""
        with open(endpoint_file, 'w', encoding='utf-8') as f:
            f.write(endpoint_code)
        print_success(f"Generated new Endpoint enum: {os.path.relpath(endpoint_file, workspace_root)}")
    else:
        # Existing endpoint file -> append case and switch statement mapping
        print_info(f"Existing endpoint file found at: {os.path.relpath(endpoint_file, workspace_root)}. Appending case...")
        with open(endpoint_file, 'r', encoding='utf-8') as f:
            content = f.read()
            
        # 1. Append Case
        # Find first enum declaration line and insert case right under it
        enum_decl = re.search(r'public\s+enum\s+' + group_pascal + r'Endpoint\s*:[^\{]+\{', content)
        if enum_decl:
            insert_idx = enum_decl.end()
            content = content[:insert_idx] + f"\n    case {endpoint_camel}{case_arg}" + content[insert_idx:]
            
        # 2. Append Path Switch case
        # Find path switch statement
        path_switch = re.search(r'public\s+var\s+path\s*:\s*String\s*\{\s*switch\s+self\s*\{', content)
        if path_switch:
            insert_idx = path_switch.end()
            path_val = path_suffix
            if "id" in path_suffix:
                path_val = path_suffix.replace('{id}', '\\(id)')
            binding_str = ""
            if "id" in path_suffix:
                binding_str = "(let id, _)" if method in ("POST", "PUT") else "(let id)"
            content = content[:insert_idx] + f"\n        case .{endpoint_camel}{binding_str}:\n            return \"{path_val}\"" + content[insert_idx:]
            
        # 3. Append Method Switch case
        method_switch = re.search(r'public\s+var\s+method\s*:\s*HTTPMethod\s*\{\s*switch\s+self\s*\{', content)
        if method_switch:
            insert_idx = method_switch.end()
            content = content[:insert_idx] + f"\n        case .{endpoint_camel}:\n            return .{method.lower()}" + content[insert_idx:]
            
        # 4. Append Body Switch case (if POST/PUT)
        if method in ("POST", "PUT"):
            body_switch = re.search(r'public\s+var\s+body\s*:\s*Data\?\s*\{\s*switch\s+self\s*\{', content)
            if body_switch:
                insert_idx = body_switch.end()
                binding_str = "(_, let data)" if "id" in path_suffix else "(let data)"
                content = content[:insert_idx] + f"\n        case .{endpoint_camel}{binding_str}:\n            return data" + content[insert_idx:]
                
        with open(endpoint_file, 'w', encoding='utf-8') as f:
            f.write(content)
        print_success(f"Appended case '{endpoint_camel}' to existing {group_pascal}Endpoint.swift")

    print_success(f"\nAPI Endpoint '{endpoint_camel}' boilerplate generation completed!")

if __name__ == "__main__":
    main()
