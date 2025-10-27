#!/bin/bash

# Ventaza Customer App - AI Code Analysis Script
# This script runs comprehensive AI-powered code analysis

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
SONAR_HOST_URL="${SONAR_HOST_URL:-http://localhost:9000}"
SONAR_TOKEN="${SONAR_TOKEN:-}"
PROJECT_KEY="ventaza-customer-app"
COVERAGE_THRESHOLD=80
SECURITY_THRESHOLD="high"
REPORTS_DIR="reports"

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

log_analysis() {
    echo -e "${PURPLE}[ANALYSIS]${NC} $1"
}

log_security() {
    echo -e "${CYAN}[SECURITY]${NC} $1"
}

# Create reports directory
setup_reports() {
    log_info "Setting up reports directory..."
    mkdir -p "$REPORTS_DIR"/{sonar,security,coverage,performance,ai}
    log_success "Reports directory created"
}

# Run Flutter static analysis
run_flutter_analysis() {
    log_analysis "Running Flutter static analysis..."
    
    if [ ! -f "pubspec.yaml" ]; then
        log_warning "pubspec.yaml not found. Skipping Flutter analysis."
        return 0
    fi
    
    # Run Flutter analyze with machine-readable output
    flutter analyze --write="$REPORTS_DIR/flutter_analysis.txt" || {
        log_warning "Flutter analysis found issues. Check $REPORTS_DIR/flutter_analysis.txt"
    }
    
    # Run custom Dart analysis
    if command -v dart &> /dev/null; then
        log_info "Running Dart analysis..."
        dart analyze --format=json > "$REPORTS_DIR/dart_analysis.json" 2>&1 || {
            log_warning "Dart analysis found issues. Check $REPORTS_DIR/dart_analysis.json"
        }
    fi
    
    log_success "Flutter static analysis completed"
}

# Run security analysis
run_security_analysis() {
    log_security "Running security analysis..."
    
    # Bandit for Python security (if any Python files exist)
    if find . -name "*.py" -type f | head -1 | grep -q .; then
        log_info "Running Bandit security analysis for Python..."
        bandit -r . -f json -o "$REPORTS_DIR/security/bandit_report.json" || {
            log_warning "Bandit found security issues"
        }
    fi
    
    # Semgrep for multi-language security analysis
    if command -v semgrep &> /dev/null; then
        log_info "Running Semgrep security analysis..."
        semgrep --config=auto --json --output="$REPORTS_DIR/security/semgrep_report.json" . || {
            log_warning "Semgrep found security issues"
        }
        
        # Run specific security rules for Flutter/Dart
        semgrep --config="p/security-audit" --json --output="$REPORTS_DIR/security/semgrep_security.json" . || {
            log_warning "Semgrep security audit found issues"
        }
    fi
    
    # Safety for Python dependencies (if requirements.txt exists)
    if [ -f "requirements.txt" ] && command -v safety &> /dev/null; then
        log_info "Running Safety check for Python dependencies..."
        safety check --json --output="$REPORTS_DIR/security/safety_report.json" || {
            log_warning "Safety found vulnerable dependencies"
        }
    fi
    
    # Check for secrets in code
    if command -v git &> /dev/null; then
        log_info "Scanning for secrets in code..."
        
        # Simple secret patterns
        cat > "$REPORTS_DIR/security/secret_patterns.txt" << EOF
# API Keys and Tokens
api[_-]?key[s]?\s*[:=]\s*['""][^'""]+['""]
access[_-]?token[s]?\s*[:=]\s*['""][^'""]+['""]
secret[_-]?key[s]?\s*[:=]\s*['""][^'""]+['""]
private[_-]?key[s]?\s*[:=]\s*['""][^'""]+['""]

# Database URLs
postgres://[^\\s]+
mysql://[^\\s]+
mongodb://[^\\s]+

# AWS Keys
AKIA[0-9A-Z]{16}
aws[_-]?access[_-]?key[_-]?id[s]?\s*[:=]\s*['""]?AKIA[0-9A-Z]{16}['""]?

# Firebase
firebase[_-]?api[_-]?key[s]?\s*[:=]\s*['""][^'""]+['""]

# JWT Tokens
eyJ[A-Za-z0-9_-]*\\.eyJ[A-Za-z0-9_-]*\\.[A-Za-z0-9_-]*

# Generic high-entropy strings
['""][A-Za-z0-9+/]{40,}['""]
EOF
        
        # Search for potential secrets
        grep -r -n -f "$REPORTS_DIR/security/secret_patterns.txt" . \
            --exclude-dir=.git \
            --exclude-dir=node_modules \
            --exclude-dir=.dart_tool \
            --exclude-dir=build \
            --exclude="*.log" \
            > "$REPORTS_DIR/security/potential_secrets.txt" 2>/dev/null || {
            log_info "No potential secrets found"
            echo "No potential secrets detected" > "$REPORTS_DIR/security/potential_secrets.txt"
        }
    fi
    
    log_success "Security analysis completed"
}

# Run code coverage analysis
run_coverage_analysis() {
    log_analysis "Running code coverage analysis..."
    
    if [ ! -f "pubspec.yaml" ]; then
        log_warning "pubspec.yaml not found. Skipping coverage analysis."
        return 0
    fi
    
    # Run Flutter tests with coverage
    if [ -d "test" ]; then
        log_info "Running Flutter tests with coverage..."
        flutter test --coverage || {
            log_warning "Some tests failed"
        }
        
        # Process coverage data
        if [ -f "coverage/lcov.info" ]; then
            # Clean coverage data
            if command -v lcov &> /dev/null; then
                log_info "Processing coverage data..."
                lcov --remove coverage/lcov.info \
                    '**/*.g.dart' \
                    '**/*.freezed.dart' \
                    '**/*.mocks.dart' \
                    '**/generated/**' \
                    -o "$REPORTS_DIR/coverage/lcov_cleaned.info"
                
                # Generate HTML report
                genhtml "$REPORTS_DIR/coverage/lcov_cleaned.info" \
                    -o "$REPORTS_DIR/coverage/html" \
                    --title "Ventaza Customer App Coverage Report"
                
                # Extract coverage percentage
                COVERAGE_PERCENT=$(lcov --summary "$REPORTS_DIR/coverage/lcov_cleaned.info" 2>&1 | \
                    grep "lines" | \
                    grep -o '[0-9.]*%' | \
                    head -1 | \
                    sed 's/%//')
                
                echo "Coverage: ${COVERAGE_PERCENT}%" > "$REPORTS_DIR/coverage/summary.txt"
                
                # Check coverage threshold
                if (( $(echo "$COVERAGE_PERCENT < $COVERAGE_THRESHOLD" | bc -l) )); then
                    log_warning "Coverage ${COVERAGE_PERCENT}% is below threshold ${COVERAGE_THRESHOLD}%"
                else
                    log_success "Coverage ${COVERAGE_PERCENT}% meets threshold ${COVERAGE_THRESHOLD}%"
                fi
            fi
            
            # Copy coverage file for SonarQube
            cp coverage/lcov.info "$REPORTS_DIR/coverage/"
        fi
    else
        log_warning "No test directory found. Skipping coverage analysis."
    fi
    
    log_success "Coverage analysis completed"
}

# Run SonarQube analysis
run_sonarqube_analysis() {
    log_analysis "Running SonarQube analysis..."
    
    if ! command -v sonar-scanner &> /dev/null; then
        log_warning "SonarQube scanner not found. Skipping SonarQube analysis."
        return 0
    fi
    
    # Create SonarQube properties if not exists
    if [ ! -f "sonar-project.properties" ]; then
        log_info "Creating SonarQube configuration..."
        cat > sonar-project.properties << EOF
sonar.projectKey=$PROJECT_KEY
sonar.projectName=Ventaza Customer App
sonar.projectVersion=1.0
sonar.sources=lib
sonar.tests=test
sonar.exclusions=**/*.g.dart,**/*.freezed.dart,**/*.mocks.dart,**/generated/**
sonar.test.inclusions=test/**/*.dart
sonar.dart.coverage.reportPaths=coverage/lcov.info
sonar.sourceEncoding=UTF-8
sonar.host.url=$SONAR_HOST_URL
EOF
        
        if [ -n "$SONAR_TOKEN" ]; then
            echo "sonar.login=$SONAR_TOKEN" >> sonar-project.properties
        fi
    fi
    
    # Run SonarQube scanner
    log_info "Running SonarQube scanner..."
    sonar-scanner \
        -Dsonar.projectKey="$PROJECT_KEY" \
        -Dsonar.sources=lib \
        -Dsonar.tests=test \
        -Dsonar.host.url="$SONAR_HOST_URL" \
        -Dsonar.working.directory="$REPORTS_DIR/sonar" || {
        log_warning "SonarQube analysis completed with issues"
    }
    
    log_success "SonarQube analysis completed"
}

# Run AI-powered code quality analysis
run_ai_quality_analysis() {
    log_analysis "Running AI-powered code quality analysis..."
    
    # Create AI analysis report
    AI_REPORT="$REPORTS_DIR/ai/quality_analysis.json"
    
    # Initialize AI report
    cat > "$AI_REPORT" << EOF
{
    "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
    "project": "ventaza-customer-app",
    "analysis": {
        "code_complexity": {},
        "maintainability": {},
        "performance": {},
        "best_practices": {},
        "architecture": {}
    },
    "recommendations": [],
    "metrics": {}
}
EOF
    
    # Analyze code complexity
    log_info "Analyzing code complexity..."
    if [ -d "lib" ]; then
        # Count lines of code
        LOC=$(find lib -name "*.dart" -exec wc -l {} + | tail -1 | awk '{print $1}')
        
        # Count files
        FILE_COUNT=$(find lib -name "*.dart" | wc -l)
        
        # Calculate average file size
        AVG_FILE_SIZE=$((LOC / FILE_COUNT))
        
        # Count classes and functions
        CLASS_COUNT=$(grep -r "^class " lib --include="*.dart" | wc -l)
        FUNCTION_COUNT=$(grep -r "^\s*[a-zA-Z_][a-zA-Z0-9_]*\s*(" lib --include="*.dart" | wc -l)
        
        # Update AI report with metrics
        python3 -c "
import json
import sys

with open('$AI_REPORT', 'r') as f:
    data = json.load(f)

data['metrics'] = {
    'lines_of_code': $LOC,
    'file_count': $FILE_COUNT,
    'average_file_size': $AVG_FILE_SIZE,
    'class_count': $CLASS_COUNT,
    'function_count': $FUNCTION_COUNT,
    'complexity_score': min(100, max(0, 100 - ($AVG_FILE_SIZE - 100) * 0.5))
}

# Add recommendations based on metrics
recommendations = []
if $AVG_FILE_SIZE > 200:
    recommendations.append({
        'type': 'complexity',
        'severity': 'medium',
        'message': 'Consider breaking down large files (avg: $AVG_FILE_SIZE lines)',
        'suggestion': 'Split large classes into smaller, more focused components'
    })

if $CLASS_COUNT > 0 and $FUNCTION_COUNT / $CLASS_COUNT > 15:
    recommendations.append({
        'type': 'architecture',
        'severity': 'medium',
        'message': 'High function-to-class ratio detected',
        'suggestion': 'Consider using composition or extracting utility classes'
    })

data['recommendations'] = recommendations

with open('$AI_REPORT', 'w') as f:
    json.dump(data, f, indent=2)
"
    fi
    
    # Analyze import dependencies
    log_info "Analyzing import dependencies..."
    if [ -d "lib" ]; then
        # Find circular dependencies
        python3 -c "
import os
import re
import json
from collections import defaultdict, deque

def find_dart_files(directory):
    dart_files = []
    for root, dirs, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                dart_files.append(os.path.join(root, file))
    return dart_files

def extract_imports(file_path):
    imports = []
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
            # Find import statements
            import_pattern = r\"import\s+['\\\"]([^'\\\"]+)['\\\"];\"
            matches = re.findall(import_pattern, content)
            for match in matches:
                if match.startswith('package:') and 'ventaza' in match:
                    imports.append(match)
                elif match.startswith('./') or match.startswith('../'):
                    imports.append(match)
    except Exception as e:
        pass
    return imports

def detect_circular_dependencies(files):
    graph = defaultdict(list)
    
    for file_path in files:
        imports = extract_imports(file_path)
        for imp in imports:
            graph[file_path].append(imp)
    
    # Simple cycle detection (this is a basic implementation)
    cycles = []
    visited = set()
    
    def dfs(node, path):
        if node in path:
            cycle_start = path.index(node)
            cycles.append(path[cycle_start:] + [node])
            return
        
        if node in visited:
            return
            
        visited.add(node)
        path.append(node)
        
        for neighbor in graph.get(node, []):
            dfs(neighbor, path.copy())
    
    for node in graph:
        if node not in visited:
            dfs(node, [])
    
    return cycles

# Analyze the project
dart_files = find_dart_files('lib')
cycles = detect_circular_dependencies(dart_files)

# Update AI report
with open('$AI_REPORT', 'r') as f:
    data = json.load(f)

data['analysis']['architecture'] = {
    'circular_dependencies': len(cycles),
    'dependency_cycles': cycles[:5]  # Limit to first 5 cycles
}

if cycles:
    data['recommendations'].append({
        'type': 'architecture',
        'severity': 'high',
        'message': f'Found {len(cycles)} circular dependencies',
        'suggestion': 'Refactor code to eliminate circular dependencies'
    })

with open('$AI_REPORT', 'w') as f:
    json.dump(data, f, indent=2)
"
    fi
    
    log_success "AI-powered code quality analysis completed"
}

# Run performance analysis
run_performance_analysis() {
    log_analysis "Running performance analysis..."
    
    PERF_REPORT="$REPORTS_DIR/performance/analysis.json"
    
    # Initialize performance report
    cat > "$PERF_REPORT" << EOF
{
    "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
    "project": "ventaza-customer-app",
    "performance": {
        "build_time": {},
        "bundle_size": {},
        "memory_usage": {},
        "startup_time": {}
    },
    "recommendations": []
}
EOF
    
    # Analyze build performance
    log_info "Analyzing build performance..."
    if [ -f "pubspec.yaml" ]; then
        # Measure build time
        BUILD_START=$(date +%s)
        flutter build web --release --dart-define=FLUTTER_WEB_USE_SKIA=true > /dev/null 2>&1 || {
            log_warning "Web build failed"
        }
        BUILD_END=$(date +%s)
        BUILD_TIME=$((BUILD_END - BUILD_START))
        
        # Analyze bundle size
        if [ -d "build/web" ]; then
            BUNDLE_SIZE=$(du -sh build/web | cut -f1)
            MAIN_DART_JS_SIZE=$(stat -f%z build/web/main.dart.js 2>/dev/null || echo "0")
            
            # Update performance report
            python3 -c "
import json

with open('$PERF_REPORT', 'r') as f:
    data = json.load(f)

data['performance']['build_time'] = {
    'web_release_seconds': $BUILD_TIME
}

data['performance']['bundle_size'] = {
    'total_size': '$BUNDLE_SIZE',
    'main_dart_js_bytes': $MAIN_DART_JS_SIZE
}

# Add performance recommendations
recommendations = []
if $BUILD_TIME > 60:
    recommendations.append({
        'type': 'performance',
        'severity': 'medium',
        'message': 'Build time is slow ($BUILD_TIME seconds)',
        'suggestion': 'Consider optimizing dependencies and build configuration'
    })

if $MAIN_DART_JS_SIZE > 2000000:  # 2MB
    recommendations.append({
        'type': 'performance',
        'severity': 'high',
        'message': 'Large bundle size detected',
        'suggestion': 'Implement code splitting and tree shaking'
    })

data['recommendations'] = recommendations

with open('$PERF_REPORT', 'w') as f:
    json.dump(data, f, indent=2)
"
        fi
    fi
    
    log_success "Performance analysis completed"
}

# Generate comprehensive report
generate_report() {
    log_info "Generating comprehensive analysis report..."
    
    FINAL_REPORT="$REPORTS_DIR/comprehensive_analysis.html"
    
    cat > "$FINAL_REPORT" << EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ventaza Customer App - AI Code Analysis Report</title>
    <style>
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            line-height: 1.6;
            color: #333;
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f5f5f5;
        }
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            border-radius: 10px;
            margin-bottom: 30px;
            text-align: center;
        }
        .section {
            background: white;
            padding: 25px;
            margin-bottom: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .metric {
            display: inline-block;
            background: #f8f9fa;
            padding: 15px;
            margin: 10px;
            border-radius: 5px;
            border-left: 4px solid #007bff;
        }
        .success { border-left-color: #28a745; }
        .warning { border-left-color: #ffc107; }
        .error { border-left-color: #dc3545; }
        .recommendation {
            background: #fff3cd;
            border: 1px solid #ffeaa7;
            padding: 15px;
            margin: 10px 0;
            border-radius: 5px;
        }
        .high-severity { background: #f8d7da; border-color: #f5c6cb; }
        .medium-severity { background: #fff3cd; border-color: #ffeaa7; }
        .low-severity { background: #d1ecf1; border-color: #bee5eb; }
        table {
            width: 100%;
            border-collapse: collapse;
            margin: 20px 0;
        }
        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        th {
            background-color: #f8f9fa;
            font-weight: 600;
        }
        .status-pass { color: #28a745; font-weight: bold; }
        .status-fail { color: #dc3545; font-weight: bold; }
        .status-warn { color: #ffc107; font-weight: bold; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🤖 AI Code Analysis Report</h1>
        <h2>Ventaza Customer App</h2>
        <p>Generated on $(date)</p>
    </div>

    <div class="section">
        <h2>📊 Analysis Summary</h2>
        <div class="metric success">
            <h3>Static Analysis</h3>
            <p>Flutter Analyze: $([ -f "$REPORTS_DIR/flutter_analysis.txt" ] && echo "✅ Completed" || echo "❌ Skipped")</p>
        </div>
        <div class="metric warning">
            <h3>Security Scan</h3>
            <p>Security Analysis: $([ -f "$REPORTS_DIR/security/semgrep_report.json" ] && echo "✅ Completed" || echo "❌ Skipped")</p>
        </div>
        <div class="metric success">
            <h3>Code Coverage</h3>
            <p>Coverage: $([ -f "$REPORTS_DIR/coverage/summary.txt" ] && cat "$REPORTS_DIR/coverage/summary.txt" || echo "Not available")</p>
        </div>
        <div class="metric">
            <h3>Performance</h3>
            <p>Build Analysis: $([ -f "$REPORTS_DIR/performance/analysis.json" ] && echo "✅ Completed" || echo "❌ Skipped")</p>
        </div>
    </div>

    <div class="section">
        <h2>🔍 Detailed Analysis</h2>
        
        <h3>Code Quality Metrics</h3>
        <table>
            <tr>
                <th>Metric</th>
                <th>Value</th>
                <th>Status</th>
            </tr>
            <tr>
                <td>Lines of Code</td>
                <td>$([ -f "$REPORTS_DIR/ai/quality_analysis.json" ] && python3 -c "import json; data=json.load(open('$REPORTS_DIR/ai/quality_analysis.json')); print(data.get('metrics', {}).get('lines_of_code', 'N/A'))" || echo "N/A")</td>
                <td class="status-pass">✅</td>
            </tr>
            <tr>
                <td>File Count</td>
                <td>$([ -f "$REPORTS_DIR/ai/quality_analysis.json" ] && python3 -c "import json; data=json.load(open('$REPORTS_DIR/ai/quality_analysis.json')); print(data.get('metrics', {}).get('file_count', 'N/A'))" || echo "N/A")</td>
                <td class="status-pass">✅</td>
            </tr>
            <tr>
                <td>Average File Size</td>
                <td>$([ -f "$REPORTS_DIR/ai/quality_analysis.json" ] && python3 -c "import json; data=json.load(open('$REPORTS_DIR/ai/quality_analysis.json')); print(str(data.get('metrics', {}).get('average_file_size', 'N/A')) + ' lines')" || echo "N/A")</td>
                <td class="status-pass">✅</td>
            </tr>
        </table>
    </div>

    <div class="section">
        <h2>🚨 Security Analysis</h2>
        <p>Security scan results:</p>
        <ul>
            <li>Semgrep Analysis: $([ -f "$REPORTS_DIR/security/semgrep_report.json" ] && echo "✅ Completed" || echo "❌ Not run")</li>
            <li>Secret Detection: $([ -f "$REPORTS_DIR/security/potential_secrets.txt" ] && echo "✅ Completed" || echo "❌ Not run")</li>
            <li>Dependency Scan: $([ -f "$REPORTS_DIR/security/safety_report.json" ] && echo "✅ Completed" || echo "❌ Not run")</li>
        </ul>
    </div>

    <div class="section">
        <h2>💡 AI Recommendations</h2>
        <div id="recommendations">
            <!-- Recommendations will be populated here -->
        </div>
    </div>

    <div class="section">
        <h2>📈 Performance Metrics</h2>
        <p>Build and runtime performance analysis:</p>
        <ul>
            <li>Build Time: $([ -f "$REPORTS_DIR/performance/analysis.json" ] && python3 -c "import json; data=json.load(open('$REPORTS_DIR/performance/analysis.json')); print(str(data.get('performance', {}).get('build_time', {}).get('web_release_seconds', 'N/A')) + ' seconds')" || echo "N/A")</li>
            <li>Bundle Size: $([ -f "$REPORTS_DIR/performance/analysis.json" ] && python3 -c "import json; data=json.load(open('$REPORTS_DIR/performance/analysis.json')); print(data.get('performance', {}).get('bundle_size', {}).get('total_size', 'N/A'))" || echo "N/A")</li>
        </ul>
    </div>

    <div class="section">
        <h2>📁 Report Files</h2>
        <ul>
            <li><a href="coverage/html/index.html">Coverage Report</a></li>
            <li><a href="sonar/">SonarQube Analysis</a></li>
            <li><a href="security/">Security Reports</a></li>
            <li><a href="performance/">Performance Analysis</a></li>
            <li><a href="ai/">AI Analysis</a></li>
        </ul>
    </div>

    <script>
        // Load and display recommendations
        fetch('ai/quality_analysis.json')
            .then(response => response.json())
            .then(data => {
                const container = document.getElementById('recommendations');
                const recommendations = data.recommendations || [];
                
                if (recommendations.length === 0) {
                    container.innerHTML = '<p>🎉 No recommendations - your code looks great!</p>';
                    return;
                }
                
                recommendations.forEach(rec => {
                    const div = document.createElement('div');
                    div.className = \`recommendation \${rec.severity}-severity\`;
                    div.innerHTML = \`
                        <h4>\${rec.type.toUpperCase()}: \${rec.message}</h4>
                        <p><strong>Suggestion:</strong> \${rec.suggestion}</p>
                        <p><strong>Severity:</strong> \${rec.severity}</p>
                    \`;
                    container.appendChild(div);
                });
            })
            .catch(error => {
                document.getElementById('recommendations').innerHTML = 
                    '<p>Unable to load recommendations. Check the AI analysis report.</p>';
            });
    </script>
</body>
</html>
EOF
    
    log_success "Comprehensive report generated: $FINAL_REPORT"
}

# Main analysis function
main() {
    log_info "Starting AI-powered code analysis for Ventaza Customer App..."
    
    setup_reports
    run_flutter_analysis
    run_security_analysis
    run_coverage_analysis
    run_sonarqube_analysis
    run_ai_quality_analysis
    run_performance_analysis
    generate_report
    
    log_success "AI code analysis completed successfully!"
    log_info ""
    log_info "📊 Analysis Results:"
    log_info "  - Comprehensive Report: $REPORTS_DIR/comprehensive_analysis.html"
    log_info "  - Coverage Report: $REPORTS_DIR/coverage/html/index.html"
    log_info "  - Security Reports: $REPORTS_DIR/security/"
    log_info "  - Performance Analysis: $REPORTS_DIR/performance/"
    log_info "  - AI Analysis: $REPORTS_DIR/ai/"
    log_info ""
    log_info "🔗 Quick Links:"
    log_info "  - SonarQube: $SONAR_HOST_URL"
    log_info "  - Open Report: open $REPORTS_DIR/comprehensive_analysis.html"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --sonar-token)
            SONAR_TOKEN="$2"
            shift 2
            ;;
        --sonar-host)
            SONAR_HOST_URL="$2"
            shift 2
            ;;
        --coverage-threshold)
            COVERAGE_THRESHOLD="$2"
            shift 2
            ;;
        --help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --sonar-token TOKEN       SonarQube authentication token"
            echo "  --sonar-host URL          SonarQube server URL (default: http://localhost:9000)"
            echo "  --coverage-threshold NUM  Coverage threshold percentage (default: 80)"
            echo "  --help                    Show this help message"
            exit 0
            ;;
        *)
            log_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Run main function
main "$@"