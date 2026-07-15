#!/usr/bin/env python3
#
#  create_feature.py
#  MySwiftUIProject
#
#  Created by Antigravity on 15/07/26.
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


def update_file(filepath, search_pattern, replacement, description):
    if not os.path.exists(filepath):
        print_error(f"Target file not found for registration: {filepath}")
        return False
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        
        if replacement in content:
            print_info(f"Already registered in {os.path.basename(filepath)}")
            return True
            
        new_content, count = re.subn(search_pattern, replacement, content, flags=re.MULTILINE)
        if count > 0:
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(new_content)
            print_success(f"Updated {os.path.basename(filepath)} ({description})")
            return True
        else:
            print_error(f"Could not find insertion marker in {os.path.basename(filepath)}")
            return False
    except Exception as e:
        print_error(f"Error modifying {filepath}: {str(e)}")
        return False

def main():
    print(f"{COLOR_BOLD}=== Clean Architecture & MVVM-R Feature Generator ==={COLOR_END}\n")
    
    # 1. Gather Inputs
    feature_raw = ""
    if len(sys.argv) > 1:
        feature_raw = sys.argv[1].strip()
    else:
        feature_raw = input("Enter new Feature Name (e.g. ChatRoom, UserProfile): ").strip()
        
    if not feature_raw:
        print_error("Feature Name cannot be empty.")
        sys.exit(1)
        
    pascal, camel, parent_path = parse_feature_path(feature_raw)
    if not pascal:
        print_error("Invalid Feature Name.")
        sys.exit(1)
        
    if parent_path:
        print_info(f"Feature names generated: PascalCase: '{pascal}' | camelCase: '{camel}' | Group: '{parent_path}'")
    else:
        print_info(f"Feature names generated: PascalCase: '{pascal}' | camelCase: '{camel}'")
    
    # Get configuration type
    choice = ""
    if len(sys.argv) > 2:
        choice = sys.argv[2].strip().lower()
    else:
        print("\nChoose generation type:")
        print("1. UI & Navigation Only (View, ViewModel, Route, Destination)")
        print("2. Full Clean Architecture (UI + Domain Entity, Repository, UseCase + Data Mapper, ReposImpl)")
        choice_input = input("Select option (1 or 2, default: 1): ").strip()
        if choice_input == "2":
            choice = "full"
        else:
            choice = "ui"
            
    is_full = (choice == "full" or choice == "2")
    
    # Get Workspace Root
    script_dir = os.path.dirname(os.path.realpath(__file__))
    workspace_root = os.path.dirname(script_dir)
    src_root = os.path.join(workspace_root, "MySwiftUIProject")
    
    # Feature folder
    feature_dir = os.path.join(src_root, "Presentation", "Feature", parent_path, pascal)
    if os.path.exists(feature_dir):
        print_error(f"Feature folder already exists at: {os.path.relpath(feature_dir, workspace_root)}")
        sys.exit(1)
        
    # Ask for confirmation
    if len(sys.argv) <= 2:
        confirm = input(f"\n{COLOR_BOLD}Create and register '{pascal}' feature? (y/N): {COLOR_END}").strip().lower()
        if confirm != 'y' and confirm != 'yes':
            print_info("Cancelled.")
            sys.exit(0)
            
    # 2. Create feature directory
    os.makedirs(feature_dir, exist_ok=True)
    print_success(f"Created feature directory: {os.path.relpath(feature_dir, workspace_root)}")
    
    # 3. Create Files
    
    # View Code
    view_content = f"""//
//  {pascal}View.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on {os.popen('date "+%d/%m/%y"').read().strip()}.
//

import SwiftUI

public struct {pascal}View: View {{
    @ObservedObject var viewModel: {pascal}ViewModel
    @EnvironmentObject var router: AppRouter

    public init(viewModel: {pascal}ViewModel) {{
        self.viewModel = viewModel
    }}

    public var body: some View {{
        VStack(spacing: 20) {{
            ZStack {{
                Circle()
                    .fill(Color.indigo.opacity(0.1))
                    .frame(width: 90, height: 90)
                Image(systemName: "app.badge.fill")
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundColor(.indigo)
            }}
            
            Text("{pascal} Feature Screen")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("This screen is auto-generated using Clean Architecture & MVVM-R principles.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button(action: {{
                router.pop()
            }}) {{
                Text("Go Back")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.indigo)
                    .cornerRadius(12)
            }}
            .padding(.horizontal, 24)
        }}
        .navigationTitle("{pascal}")
        .navigationBarTitleDisplayMode(.inline)
    }}
}}

public struct {pascal}View_Previews: PreviewProvider {{
    public static var previews: some View {{
        NavigationView {{
            {pascal}View(viewModel: {pascal}ViewModel())
                .environmentObject(AppRouter(viewFactory: AppViewFactory()))
        }}
    }}
}}
"""

    # ViewModel Code
    if is_full:
        vm_usecase = f"\n    @Injected(\\.fetch{pascal}UseCase) private var fetch{pascal}UseCase\n"
    else:
        vm_usecase = ""
        
    vm_content = f"""//
//  {pascal}ViewModel.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on {os.popen('date "+%d/%m/%y"').read().strip()}.
//

import Foundation
import Combine

@MainActor
public final class {pascal}ViewModel: ObservableObject {{
    @Published public var isLoading = false
    @Published public var errorMessage: String?{vm_usecase}
    public init() {{}}
}}
"""

    # Check if there is a parent path
    has_parent = len(parent_path) > 0
    parent_route_exists = False
    
    if has_parent:
        parent_pascal = parent_path
        parent_camel = parent_pascal[0].lower() + parent_pascal[1:]
        parent_route_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "Routes", f"{parent_pascal}Route.swift")
        parent_dest_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "Destinations", f"{parent_pascal}Destination.swift")
        parent_route_exists = os.path.exists(parent_route_path)
    else:
        parent_pascal = ""
        parent_camel = ""
        parent_route_path = ""
        parent_dest_path = ""
        parent_route_exists = False

    files_to_write = [
        (os.path.join(feature_dir, f"{pascal}View.swift"), view_content),
        (os.path.join(feature_dir, f"{pascal}ViewModel.swift"), vm_content)
    ]

    create_new_route = False

    if has_parent:
        if parent_route_exists:
            # We don't generate separate route files, we will append to existing ones
            pass
        else:
            # Create a brand new parent route & destination file
            create_new_route = True
            route_file_to_write = parent_route_path
            dest_file_to_write = parent_dest_path
            route_enum_name = parent_pascal
            dest_enum_name = parent_pascal
            route_case_name = camel
            global_reg_pascal = parent_pascal
            global_reg_camel = parent_camel
    else:
        # Top-level feature, create its own Route and Destination
        create_new_route = True
        route_file_to_write = os.path.join(src_root, "Presentation", "Shared", "Navigation", "Routes", f"{pascal}Route.swift")
        dest_file_to_write = os.path.join(src_root, "Presentation", "Shared", "Navigation", "Destinations", f"{pascal}Destination.swift")
        route_enum_name = pascal
        dest_enum_name = pascal
        route_case_name = "screen1"
        global_reg_pascal = pascal
        global_reg_camel = camel

    if create_new_route:
        # Generate route content
        route_content = f"""//
//  {route_enum_name}Route.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on {os.popen('date "+%d/%m/%y"').read().strip()}.
//

import SwiftUI

public enum {route_enum_name}Route: AppRouteType {{
    case {route_case_name}

    public var destination: AppRouteDestination {{
        return .{global_reg_camel}({global_reg_camel}Destination)
    }}

    public var {global_reg_camel}Destination: {dest_enum_name}Destination {{
        switch self {{
        case .{route_case_name}: return .{route_case_name}
        }}
    }}

    @MainActor @ViewBuilder
    public func makeView(factory: AppViewFactory) -> some View {{
        switch self {{
        case .{route_case_name}:
            factory.make{pascal}View()
        }}
    }}
}}
"""

        # Generate destination content
        destination_content = f"""//
//  {dest_enum_name}Destination.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on {os.popen('date "+%d/%m/%y"').read().strip()}.
//

import Foundation

public enum {dest_enum_name}Destination: FeatureDestination {{
    case {route_case_name}
}}
"""
        files_to_write.extend([
            (route_file_to_write, route_content),
            (dest_file_to_write, destination_content)
        ])

    # Write domain and data if full
    if is_full:
        entity_content = f"""//
//  {pascal}.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on {os.popen('date "+%d/%m/%y"').read().strip()}.
//

import Foundation

public struct {pascal}: Codable, Sendable, Identifiable, Hashable {{
    public let id: Int
    public let title: String
    public let description: String

    public init(id: Int, title: String, description: String) {{
        self.id = id
        self.title = title
        self.description = description
    }}
}}
"""
        repo_protocol_content = f"""//
//  {pascal}Repository.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on {os.popen('date "+%d/%m/%y"').read().strip()}.
//

import Foundation

public protocol {pascal}Repository: Sendable {{
    func fetch{pascal}Data() async throws -> [{pascal}]
}}
"""
        usecase_content = f"""//
//  Fetch{pascal}UseCase.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on {os.popen('date "+%d/%m/%y"').read().strip()}.
//

import Foundation

public protocol Fetch{pascal}UseCase: Sendable {{
    func execute() async throws -> [{pascal}]
}}

public final class Fetch{pascal}UseCaseImpl: Fetch{pascal}UseCase {{
    @Injected(\\.{camel}Repository) private var repository: {pascal}Repository

    public init() {{}}

    public func execute() async throws -> [{pascal}] {{
        try await repository.fetch{pascal}Data()
    }}
}}
"""
        repo_impl_content = f"""//
//  {pascal}RepositoryImpl.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on {os.popen('date "+%d/%m/%y"').read().strip()}.
//

import Foundation

public actor {pascal}RepositoryImpl: {pascal}Repository {{
    @Injected(\\.{camel}Mapper) private var mapper

    public init() {{}}

    public func fetch{pascal}Data() async throws -> [{pascal}] {{
        // Mock data to ensure immediate compile success
        return [
            {pascal}(id: 1, title: "Item 1", description: "Auto-generated Item 1 description"),
            {pascal}(id: 2, title: "Item 2", description: "Auto-generated Item 2 description")
        ]
    }}
}}
"""
        mapper_content = f"""//
//  {pascal}Mapper.swift
//  MySwiftUIProject
//
//  Created by Feature Generator on {os.popen('date "+%d/%m/%y"').read().strip()}.
//

import Foundation

public final class {pascal}Mapper: Sendable {{
    public init() {{}}

    public func mapToDomain(title: String, description: String) -> {pascal} {{
        {pascal}(
            id: Int.random(in: 1...1000),
            title: title,
            description: description
        )
    }}
}}
"""
        files_to_write.extend([
            (os.path.join(src_root, "Domain", "Entity", parent_path, f"{pascal}.swift"), entity_content),
            (os.path.join(src_root, "Domain", "Repository", parent_path, f"{pascal}Repository.swift"), repo_protocol_content),
            (os.path.join(src_root, "Domain", "UseCase", parent_path, f"Fetch{pascal}UseCase.swift"), usecase_content),
            (os.path.join(src_root, "Data", "Repository", parent_path, f"{pascal}RepositoryImpl.swift"), repo_impl_content),
            (os.path.join(src_root, "Data", "Mapper", parent_path, f"{pascal}Mapper.swift"), mapper_content)
        ])

    # Write all files
    for filepath, content in files_to_write:
        os.makedirs(os.path.dirname(filepath), exist_ok=True)
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print_success(f"Generated: {os.path.relpath(filepath, workspace_root)}")

    # 4. Automate registrations
    print_info("Starting registrations...")

    # Case A: Append sub-route to existing parent route/destination files
    if has_parent and parent_route_exists:
        print_info("Parent route already exists. Appending sub-route case...")
        
        # 4.1. Parent Destination file
        update_file(
            parent_dest_path,
            rf'public enum {parent_pascal}Destination:\s*FeatureDestination\s*\{{',
            f'public enum {parent_pascal}Destination: FeatureDestination {{\n    case {camel}',
            f"Append {camel} to parent destination enum"
        )
        
        # 4.2. Parent Route file
        update_file(
            parent_route_path,
            rf'public enum {parent_pascal}Route:\s*AppRouteType\s*\{{',
            f'public enum {parent_pascal}Route: AppRouteType {{\n    case {camel}',
            f"Append {camel} to parent route enum"
        )
        
        update_file(
            parent_route_path,
            rf'public var {parent_camel}Destination:\s*{parent_pascal}Destination\s*\{{\s*switch\s+self\s*\{{',
            f'public var {parent_camel}Destination: {parent_pascal}Destination {{\n        switch self {{\n        case .{camel}: return .{camel}',
            f"Append {camel} to parent destination mapper"
        )
        
        update_file(
            parent_route_path,
            rf'public func makeView\(factory:\s*AppViewFactory\)\s*->\s*some\s+View\s*\{{\s*switch\s+self\s*\{{',
            f'public func makeView(factory: AppViewFactory) -> some View {{\n        switch self {{\n        case .{camel}:\n            factory.make{pascal}View()',
            f"Append {camel} to parent makeView mapper"
        )

    # Case B: Globally register the new route in AppRoute & AppRouteDestination
    if create_new_route:
        # 4.1. AppRouteDestination.swift
        dest_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "AppRouteDestination.swift")
        update_file(
            dest_path,
            r'case support\(SupportDestination\)',
            f'case support(SupportDestination)\n    case {global_reg_camel}({global_reg_pascal}Destination)',
            "Destination registration"
        )

        # 4.2. AppRoute.swift
        route_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "Routes", "AppRoute.swift")
        update_file(
            route_path,
            r'case support\(SupportRoute\)',
            f'case support(SupportRoute)\n    case {global_reg_camel}({global_reg_pascal}Route)',
            "Route enum registration"
        )
        update_file(
            route_path,
            r'case \.support\(let subRoute\):\n\s*return \.support\(subRoute\.supportDestination\)',
            f'case .support(let subRoute):\n            return .support(subRoute.supportDestination)\n        case .{global_reg_camel}(let subRoute):\n            return .{global_reg_camel}(subRoute.{global_reg_camel}Destination)',
            "Route destination mapper"
        )
        update_file(
            route_path,
            r'case \.support\(let subRoute\):\n\s*subRoute\.makeView\(factory: factory\)',
            f'case .support(let subRoute):\n            subRoute.makeView(factory: factory)\n        case .{global_reg_camel}(let subRoute):\n            subRoute.makeView(factory: factory)',
            "Route View builder mapping"
        )

    # 4.3. ViewFactory.swift
    factory_path = os.path.join(src_root, "Presentation", "Shared", "Navigation", "ViewFactory.swift")
    update_file(
        factory_path,
        r'(@ViewBuilder\s+public\s+func\s+makeScreenD\(\)\s*->\s*some\s+View\s*\{\s*ScreenD\(\)\s*\})',
        r'\1\n\n    @ViewBuilder\n    public func make' + pascal + r'View() -> some View {\n        ' + pascal + r'View(viewModel: ' + pascal + r'ViewModel())\n    }',
        "ViewFactory builder method"
    )

    # 4.4. DI Containers (If full)
    if is_full:
        di_usecase_path = os.path.join(src_root, "Core", "DI", "DiContainer+UseCase.swift")
        update_file(
            di_usecase_path,
            r'public var deletePostUseCase: Factory<DeletePostUseCase> \{\n\s*Factory \{ DeletePostUseCaseImpl\(\) \}\n\s*\}',
            f'public var deletePostUseCase: Factory<DeletePostUseCase> {{\n        Factory {{ DeletePostUseCaseImpl() }}\n    }}\n\n    public var fetch{pascal}UseCase: Factory<Fetch{pascal}UseCase> {{\n        Factory {{ Fetch{pascal}UseCaseImpl() }}\n    }}',
            "DI UseCase registration"
        )
        
        di_repo_path = os.path.join(src_root, "Core", "DI", "DiContainer+Repository.swift")
        update_file(
            di_repo_path,
            r'public var postRepository: Factory<PostRepository> \{\n\s*Factory\(cached: true\) \{ PostRepositoryImpl\(\) \}\n\s*\}',
            f'public var postRepository: Factory<PostRepository> {{\n        Factory(cached: true) {{ PostRepositoryImpl() }}\n    }}\n\n    public var {camel}Repository: Factory<{pascal}Repository> {{\n        Factory(cached: true) {{ {pascal}RepositoryImpl() }}\n    }}',
            "DI Repository registration"
        )

        di_mapper_path = os.path.join(src_root, "Core", "DI", "DiContainer+Mapper.swift")
        update_file(
            di_mapper_path,
            r'public var postMapper: Factory<PostMapper> \{\n\s*Factory\(cached: true\) \{ PostMapper\(\) \}\n\s*\}',
            f'public var postMapper: Factory<PostMapper> {{\n        Factory(cached: true) {{ PostMapper() }}\n    }}\n\n    public var {camel}Mapper: Factory<{pascal}Mapper> {{\n        Factory(cached: true) {{ {pascal}Mapper() }}\n    }}',
            "DI Mapper registration"
        )

    print_success(f"\n{COLOR_BOLD}Feature '{pascal}' has been successfully created and registered!{COLOR_END}")
    print_info("To apply code styling or verify file names, run SwiftGen/SwiftLint build phases.")

if __name__ == "__main__":
    main()
