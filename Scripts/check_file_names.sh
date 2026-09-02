#!/bin/bash
# Scripts/check_file_names.sh
# Xcode Build Phase: Enforce File Naming Conventions
#

SRCROOT_DIR="${SRCROOT:-.}"
EXIT_CODE=0

echo "✅ [NamingCheck] Verifying file naming conventions..."

# Helper function to validate files in a directory match a suffix pattern
validate_suffix() {
  local dir="$1"
  local pattern="$2"
  local message="$3"
  
  if [ -d "$dir" ]; then
    find "$dir" -name "*.swift" -type f | while read -r file; do
      filename=$(basename "$file")
      if [[ ! "$filename" =~ $pattern ]]; then
        # Print Xcode compiler error format
        echo "${file}:1:1: error: [Naming Violation] ${message} (found: ${filename})"
        # Set exit code to 1 in parent shell context via writing to a temp file
        echo "1" > /tmp/naming_check_fail
      fi
    done
  fi
}

# Reset failure state
rm -f /tmp/naming_check_fail

# Run validations based on Clean Architecture paths
validate_suffix "${SRCROOT_DIR}/MySwiftUIProject/Domain/Entity" "Entity\.swift$" "Files in Domain/Entity must end with Entity.swift"
validate_suffix "${SRCROOT_DIR}/MySwiftUIProject/Domain/UseCase" "UseCase\.swift$" "Files in Domain/UseCase must end with UseCase.swift"
validate_suffix "${SRCROOT_DIR}/MySwiftUIProject/Domain/Repository" "Repository\.swift$" "Files in Domain/Repository must end with Repository.swift"
validate_suffix "${SRCROOT_DIR}/MySwiftUIProject/Data/Repository" "RepositoryImpl\.swift$" "Files in Data/Repository must end with RepositoryImpl.swift"
validate_suffix "${SRCROOT_DIR}/MySwiftUIProject/Data/Mapper" "Mapper\.swift$" "Files in Data/Mapper must end with Mapper.swift"

# Data Sources
validate_suffix "${SRCROOT_DIR}/MySwiftUIProject/Data/RemoteDataSource" "(Remote|Local)DataSource\.swift$" "Files in Data/RemoteDataSource must end with RemoteDataSource.swift or LocalDataSource.swift"
validate_suffix "${SRCROOT_DIR}/MySwiftUIProject/Data/LocalDataSource" "(Remote|Local)DataSource\.swift$" "Files in Data/LocalDataSource must end with RemoteDataSource.swift or LocalDataSource.swift"

# Navigation
validate_suffix "${SRCROOT_DIR}/MySwiftUIProject/Presentation/Shared/Navigation/Routes" "Route\.swift$" "Files in Navigation/Routes must end with Route.swift"
validate_suffix "${SRCROOT_DIR}/MySwiftUIProject/Presentation/Shared/Navigation/Destinations" "Destination\.swift$" "Files in Navigation/Destinations must end with Destination.swift"

# Features (Views, ViewModels, Flows, & Factories)
validate_suffix "${SRCROOT_DIR}/MySwiftUIProject/Presentation/Feature" "(View|Views|ViewModel|Flow|Flows|Factory)\.swift$" "Files in Presentation/Feature must end with View.swift, Views.swift, ViewModel.swift, Flow.swift, or Factory.swift"

# Check if any validation failed
if [ -f /tmp/naming_check_fail ]; then
  rm -f /tmp/naming_check_fail
  echo "❌ [NamingCheck] File naming validation failed."
  exit 1
fi

echo "✅ [NamingCheck] All file names conform to Clean Architecture naming rules."
exit 0
