#!/bin/bash

# Ventaza Customer App - Development Environment Setup Script
# This script automates the setup of the development environment

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running in devcontainer
check_devcontainer() {
    if [ ! -f /.dockerenv ]; then
        log_warning "Not running in a devcontainer. Some features may not work as expected."
    else
        log_info "Running in devcontainer environment"
    fi
}

# Setup Flutter environment
setup_flutter() {
    log_info "Setting up Flutter environment..."
    
    # Check Flutter installation
    if ! command -v flutter &> /dev/null; then
        log_error "Flutter is not installed or not in PATH"
        exit 1
    fi
    
    # Run Flutter doctor
    log_info "Running Flutter doctor..."
    flutter doctor -v
    
    # Enable required platforms
    log_info "Enabling Flutter platforms..."
    flutter config --enable-web
    flutter config --enable-linux-desktop
    flutter config --enable-macos-desktop
    flutter config --enable-windows-desktop
    
    # Disable analytics
    flutter config --no-analytics
    
    log_success "Flutter environment setup completed"
}

# Install project dependencies
install_dependencies() {
    log_info "Installing project dependencies..."
    
    # Flutter dependencies
    if [ -f "pubspec.yaml" ]; then
        log_info "Installing Flutter dependencies..."
        flutter pub get
        
        # Generate code if build_runner is present
        if grep -q "build_runner" pubspec.yaml; then
            log_info "Running code generation..."
            flutter packages pub run build_runner build --delete-conflicting-outputs
        fi
    else
        log_warning "pubspec.yaml not found. Skipping Flutter dependencies."
    fi
    
    # Node.js dependencies (if package.json exists)
    if [ -f "package.json" ]; then
        log_info "Installing Node.js dependencies..."
        npm install
    fi
    
    # iOS dependencies (if Podfile exists)
    if [ -f "ios/Podfile" ]; then
        log_info "Installing iOS dependencies..."
        cd ios
        pod install --repo-update
        cd ..
    fi
    
    log_success "Dependencies installation completed"
}

# Setup Git hooks
setup_git_hooks() {
    log_info "Setting up Git hooks..."
    
    # Install pre-commit if available
    if command -v pre-commit &> /dev/null; then
        if [ -f ".pre-commit-config.yaml" ]; then
            log_info "Installing pre-commit hooks..."
            pre-commit install
            pre-commit install --hook-type commit-msg
        fi
    fi
    
    # Setup Husky if package.json exists
    if [ -f "package.json" ] && grep -q "husky" package.json; then
        log_info "Setting up Husky hooks..."
        npx husky install
    fi
    
    log_success "Git hooks setup completed"
}

# Setup AI tools
setup_ai_tools() {
    log_info "Setting up AI development tools..."
    
    # SonarQube scanner configuration
    if [ ! -f "sonar-project.properties" ]; then
        log_info "Creating SonarQube configuration..."
        cat > sonar-project.properties << EOF
sonar.projectKey=ventaza-customer-app
sonar.projectName=Ventaza Customer App
sonar.projectVersion=1.0
sonar.sources=lib
sonar.tests=test
sonar.exclusions=**/*.g.dart,**/*.freezed.dart,**/*.mocks.dart,**/generated/**
sonar.test.inclusions=test/**/*.dart
sonar.dart.coverage.reportPaths=coverage/lcov.info
sonar.sourceEncoding=UTF-8
EOF
    fi
    
    # Setup code quality tools
    log_info "Configuring code quality tools..."
    
    # Create analysis_options.yaml if it doesn't exist
    if [ ! -f "analysis_options.yaml" ]; then
        log_info "Creating Dart analysis options..."
        cat > analysis_options.yaml << EOF
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "**/*.mocks.dart"
    - "**/generated/**"
  
  strong-mode:
    implicit-casts: false
    implicit-dynamic: false

linter:
  rules:
    # Error rules
    avoid_slow_async_io: true
    cancel_subscriptions: true
    close_sinks: true
    comment_references: true
    control_flow_in_finally: true
    empty_statements: true
    hash_and_equals: true
    invariant_booleans: true
    iterable_contains_unrelated_type: true
    list_remove_unrelated_type: true
    literal_only_boolean_expressions: true
    no_adjacent_strings_in_list: true
    no_duplicate_case_values: true
    test_types_in_equals: true
    throw_in_finally: true
    unrelated_type_equality_checks: true
    valid_regexps: true
    
    # Style rules
    always_declare_return_types: true
    always_put_control_body_on_new_line: true
    always_specify_types: false
    annotate_overrides: true
    avoid_bool_literals_in_conditional_expressions: true
    avoid_catches_without_on_clauses: true
    avoid_catching_errors: true
    avoid_double_and_int_checks: true
    avoid_empty_else: true
    avoid_field_initializers_in_const_classes: true
    avoid_function_literals_in_foreach_calls: true
    avoid_init_to_null: true
    avoid_null_checks_in_equality_operators: true
    avoid_positional_boolean_parameters: true
    avoid_print: true
    avoid_relative_lib_imports: true
    avoid_renaming_method_parameters: true
    avoid_return_types_on_setters: true
    avoid_returning_null: true
    avoid_returning_null_for_future: true
    avoid_returning_null_for_void: true
    avoid_returning_this: true
    avoid_setters_without_getters: true
    avoid_shadowing_type_parameters: true
    avoid_single_cascade_in_expression_statements: true
    avoid_types_as_parameter_names: true
    avoid_types_on_closure_parameters: true
    avoid_unnecessary_containers: true
    avoid_unused_constructor_parameters: true
    avoid_void_async: true
    await_only_futures: true
    camel_case_extensions: true
    camel_case_types: true
    cascade_invocations: true
    constant_identifier_names: true
    curly_braces_in_flow_control_structures: true
    directives_ordering: true
    empty_catches: true
    empty_constructor_bodies: true
    file_names: true
    flutter_style_todos: true
    implementation_imports: true
    join_return_with_assignment: true
    library_names: true
    library_prefixes: true
    lines_longer_than_80_chars: true
    non_constant_identifier_names: true
    null_closures: true
    omit_local_variable_types: true
    one_member_abstracts: true
    only_throw_errors: true
    overridden_fields: true
    package_api_docs: true
    package_prefixed_library_names: true
    parameter_assignments: true
    prefer_adjacent_string_concatenation: true
    prefer_asserts_in_initializer_lists: true
    prefer_collection_literals: true
    prefer_conditional_assignment: true
    prefer_const_constructors: true
    prefer_const_constructors_in_immutables: true
    prefer_const_declarations: true
    prefer_const_literals_to_create_immutables: true
    prefer_constructors_over_static_methods: true
    prefer_contains: true
    prefer_equal_for_default_values: true
    prefer_expression_function_bodies: true
    prefer_final_fields: true
    prefer_final_in_for_each: true
    prefer_final_locals: true
    prefer_for_elements_to_map_fromIterable: true
    prefer_foreach: true
    prefer_function_declarations_over_variables: true
    prefer_generic_function_type_aliases: true
    prefer_if_elements_to_conditional_expressions: true
    prefer_if_null_operators: true
    prefer_initializing_formals: true
    prefer_inlined_adds: true
    prefer_int_literals: true
    prefer_interpolation_to_compose_strings: true
    prefer_is_empty: true
    prefer_is_not_empty: true
    prefer_is_not_operator: true
    prefer_iterable_whereType: true
    prefer_mixin: true
    prefer_null_aware_operators: true
    prefer_relative_imports: true
    prefer_single_quotes: true
    prefer_spread_collections: true
    prefer_typing_uninitialized_variables: true
    prefer_void_to_null: true
    provide_deprecation_message: true
    recursive_getters: true
    slash_for_doc_comments: true
    sort_child_properties_last: true
    sort_constructors_first: true
    sort_pub_dependencies: true
    sort_unnamed_constructors_first: true
    type_annotate_public_apis: true
    type_init_formals: true
    unawaited_futures: true
    unnecessary_await_in_return: true
    unnecessary_brace_in_string_interps: true
    unnecessary_const: true
    unnecessary_getters_setters: true
    unnecessary_lambdas: true
    unnecessary_new: true
    unnecessary_null_aware_assignments: true
    unnecessary_null_in_if_null_operators: true
    unnecessary_overrides: true
    unnecessary_parenthesis: true
    unnecessary_statements: true
    unnecessary_string_escapes: true
    unnecessary_string_interpolations: true
    unnecessary_this: true
    unrelated_type_equality_checks: true
    use_full_hex_values_for_flutter_colors: true
    use_function_type_syntax_for_parameters: true
    use_rethrow_when_possible: true
    use_setters_to_change_properties: true
    use_string_buffers: true
    use_to_and_as_if_applicable: true
    valid_regexps: true
    void_checks: true
EOF
    fi
    
    log_success "AI tools setup completed"
}

# Setup database
setup_database() {
    log_info "Setting up development database..."
    
    # Wait for PostgreSQL to be ready
    if command -v pg_isready &> /dev/null; then
        log_info "Waiting for PostgreSQL to be ready..."
        until pg_isready -h postgres-dev -p 5432 -U ventaza_user; do
            log_info "Waiting for PostgreSQL..."
            sleep 2
        done
        log_success "PostgreSQL is ready"
    fi
    
    # Run database migrations if available
    if [ -d "migrations" ] || [ -d "database/migrations" ]; then
        log_info "Running database migrations..."
        # Add your migration command here
        # Example: flutter packages pub run drift_dev schema dump lib/database/database.dart drift_schemas/
    fi
    
    log_success "Database setup completed"
}

# Setup monitoring
setup_monitoring() {
    log_info "Setting up development monitoring..."
    
    # Create monitoring directories
    mkdir -p .devcontainer/grafana/provisioning/datasources
    mkdir -p .devcontainer/grafana/provisioning/dashboards
    mkdir -p .devcontainer/grafana/dashboards
    
    # Create Grafana datasource configuration
    if [ ! -f ".devcontainer/grafana/provisioning/datasources/prometheus.yml" ]; then
        cat > .devcontainer/grafana/provisioning/datasources/prometheus.yml << EOF
apiVersion: 1

datasources:
  - name: Prometheus
    type: prometheus
    access: proxy
    url: http://prometheus-dev:9090
    isDefault: true
    editable: true
EOF
    fi
    
    # Create dashboard provisioning configuration
    if [ ! -f ".devcontainer/grafana/provisioning/dashboards/dashboard.yml" ]; then
        cat > .devcontainer/grafana/provisioning/dashboards/dashboard.yml << EOF
apiVersion: 1

providers:
  - name: 'default'
    orgId: 1
    folder: ''
    type: file
    disableDeletion: false
    updateIntervalSeconds: 10
    allowUiUpdates: true
    options:
      path: /var/lib/grafana/dashboards
EOF
    fi
    
    log_success "Monitoring setup completed"
}

# Setup IDE configuration
setup_ide() {
    log_info "Setting up IDE configuration..."
    
    # Create VS Code settings if they don't exist
    mkdir -p .vscode
    
    if [ ! -f ".vscode/settings.json" ]; then
        log_info "Creating VS Code settings..."
        cat > .vscode/settings.json << EOF
{
    "dart.flutterSdkPath": "/usr/local/flutter",
    "dart.sdkPath": "/usr/local/flutter/bin/cache/dart-sdk",
    "dart.checkForSdkUpdates": false,
    "dart.openDevTools": "flutter",
    "dart.debugExternalPackageLibraries": true,
    "dart.debugSdkLibraries": false,
    "dart.evaluateGettersInDebugViews": true,
    "dart.previewFlutterUiGuides": true,
    "dart.previewFlutterUiGuidesCustomTracking": true,
    "dart.hotReloadOnSave": "always",
    "dart.warnWhenEditingFilesOutsideWorkspace": false,
    "editor.formatOnSave": true,
    "editor.formatOnType": true,
    "editor.rulers": [80],
    "editor.selectionHighlight": false,
    "editor.suggest.snippetsPreventQuickSuggestions": false,
    "editor.suggestSelection": "first",
    "editor.tabCompletion": "onlySnippets",
    "editor.wordBasedSuggestions": false,
    "files.associations": {
        "*.dart": "dart"
    },
    "files.exclude": {
        "**/.git": true,
        "**/.svn": true,
        "**/.hg": true,
        "**/CVS": true,
        "**/.DS_Store": true,
        "**/*.g.dart": true,
        "**/*.freezed.dart": true,
        "**/*.mocks.dart": true,
        "**/generated/**": true
    },
    "search.exclude": {
        "**/.git": true,
        "**/.svn": true,
        "**/.hg": true,
        "**/CVS": true,
        "**/.DS_Store": true,
        "**/*.g.dart": true,
        "**/*.freezed.dart": true,
        "**/*.mocks.dart": true,
        "**/generated/**": true,
        "**/build/**": true,
        "**/.dart_tool/**": true
    }
}
EOF
    fi
    
    if [ ! -f ".vscode/launch.json" ]; then
        log_info "Creating VS Code launch configuration..."
        cat > .vscode/launch.json << EOF
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Flutter (Debug)",
            "type": "dart",
            "request": "launch",
            "program": "lib/main.dart",
            "args": ["--flavor", "development"]
        },
        {
            "name": "Flutter (Profile)",
            "type": "dart",
            "request": "launch",
            "program": "lib/main.dart",
            "flutterMode": "profile",
            "args": ["--flavor", "development"]
        },
        {
            "name": "Flutter (Release)",
            "type": "dart",
            "request": "launch",
            "program": "lib/main.dart",
            "flutterMode": "release",
            "args": ["--flavor", "production"]
        },
        {
            "name": "Flutter Web (Debug)",
            "type": "dart",
            "request": "launch",
            "program": "lib/main.dart",
            "deviceId": "chrome",
            "args": ["--web-port", "3000"]
        }
    ]
}
EOF
    fi
    
    log_success "IDE configuration completed"
}

# Run tests
run_tests() {
    log_info "Running initial tests..."
    
    if [ -f "pubspec.yaml" ]; then
        # Run Dart/Flutter tests
        if [ -d "test" ]; then
            log_info "Running Flutter tests..."
            flutter test --coverage
            
            # Generate coverage report
            if command -v lcov &> /dev/null; then
                log_info "Generating coverage report..."
                lcov --remove coverage/lcov.info \
                    '**/*.g.dart' \
                    '**/*.freezed.dart' \
                    '**/*.mocks.dart' \
                    '**/generated/**' \
                    -o coverage/lcov_cleaned.info
                genhtml coverage/lcov_cleaned.info -o coverage/html
                log_success "Coverage report generated at coverage/html/index.html"
            fi
        fi
        
        # Run static analysis
        log_info "Running static analysis..."
        flutter analyze
    fi
    
    log_success "Tests completed"
}

# Main setup function
main() {
    log_info "Starting Ventaza Customer App development environment setup..."
    
    check_devcontainer
    setup_flutter
    install_dependencies
    setup_git_hooks
    setup_ai_tools
    setup_database
    setup_monitoring
    setup_ide
    run_tests
    
    log_success "Development environment setup completed successfully!"
    log_info "You can now start developing the Ventaza Customer App."
    log_info ""
    log_info "Available services:"
    log_info "  - App: http://localhost:3000"
    log_info "  - SonarQube: http://localhost:9000"
    log_info "  - Grafana: http://localhost:3001"
    log_info "  - Prometheus: http://localhost:9090"
    log_info "  - MailHog: http://localhost:8025"
    log_info "  - MinIO Console: http://localhost:9001"
    log_info ""
    log_info "Useful commands:"
    log_info "  - flutter run -d web-server --web-port 3000"
    log_info "  - flutter test --coverage"
    log_info "  - flutter analyze"
    log_info "  - sonar-scanner"
    log_info "  - pre-commit run --all-files"
}

# Run main function
main "$@"