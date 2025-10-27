#!/bin/bash

# Ventaza Customer App - AI-Powered Deployment Automation Script
# This script automates deployment processes with AI-driven decision making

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
ENVIRONMENT="${ENVIRONMENT:-development}"
ARGOCD_SERVER="${ARGOCD_SERVER:-argocd.ventaza.local}"
ARGOCD_TOKEN="${ARGOCD_TOKEN:-}"
GITHUB_TOKEN="${GITHUB_TOKEN:-}"
SLACK_WEBHOOK="${SLACK_WEBHOOK:-}"
DEPLOYMENT_TIMEOUT=600  # 10 minutes
HEALTH_CHECK_RETRIES=30
ROLLBACK_ON_FAILURE="${ROLLBACK_ON_FAILURE:-true}"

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

log_deploy() {
    echo -e "${PURPLE}[DEPLOY]${NC} $1"
}

log_ai() {
    echo -e "${CYAN}[AI]${NC} $1"
}

# Send notification to Slack
send_slack_notification() {
    local message="$1"
    local color="$2"
    local title="$3"
    
    if [ -z "$SLACK_WEBHOOK" ]; then
        log_warning "Slack webhook not configured. Skipping notification."
        return 0
    fi
    
    local payload=$(cat <<EOF
{
    "attachments": [
        {
            "color": "$color",
            "title": "$title",
            "text": "$message",
            "footer": "Ventaza Customer App Deployment",
            "ts": $(date +%s)
        }
    ]
}
EOF
)
    
    curl -X POST -H 'Content-type: application/json' \
        --data "$payload" \
        "$SLACK_WEBHOOK" > /dev/null 2>&1 || {
        log_warning "Failed to send Slack notification"
    }
}

# AI-powered deployment decision making
ai_deployment_decision() {
    local environment="$1"
    local test_results="$2"
    local security_scan="$3"
    local performance_metrics="$4"
    
    log_ai "Analyzing deployment readiness with AI..."
    
    # Create AI decision matrix
    local decision_score=0
    local max_score=100
    local recommendations=()
    
    # Test results analysis (30 points)
    if [ "$test_results" = "pass" ]; then
        decision_score=$((decision_score + 30))
        log_ai "✅ Test results: PASS (+30 points)"
    else
        log_ai "❌ Test results: FAIL (+0 points)"
        recommendations+=("Fix failing tests before deployment")
    fi
    
    # Security scan analysis (25 points)
    if [ "$security_scan" = "pass" ]; then
        decision_score=$((decision_score + 25))
        log_ai "✅ Security scan: PASS (+25 points)"
    elif [ "$security_scan" = "warning" ]; then
        decision_score=$((decision_score + 15))
        log_ai "⚠️ Security scan: WARNING (+15 points)"
        recommendations+=("Review security warnings before production deployment")
    else
        log_ai "❌ Security scan: FAIL (+0 points)"
        recommendations+=("Fix critical security issues before deployment")
    fi
    
    # Performance metrics analysis (20 points)
    if [ "$performance_metrics" = "good" ]; then
        decision_score=$((decision_score + 20))
        log_ai "✅ Performance metrics: GOOD (+20 points)"
    elif [ "$performance_metrics" = "acceptable" ]; then
        decision_score=$((decision_score + 10))
        log_ai "⚠️ Performance metrics: ACCEPTABLE (+10 points)"
        recommendations+=("Monitor performance closely after deployment")
    else
        log_ai "❌ Performance metrics: POOR (+0 points)"
        recommendations+=("Optimize performance before deployment")
    fi
    
    # Environment-specific scoring (25 points)
    case "$environment" in
        "development")
            decision_score=$((decision_score + 25))
            log_ai "✅ Environment: DEVELOPMENT (+25 points)"
            ;;
        "staging")
            if [ $decision_score -ge 50 ]; then
                decision_score=$((decision_score + 20))
                log_ai "✅ Environment: STAGING (+20 points)"
            else
                decision_score=$((decision_score + 10))
                log_ai "⚠️ Environment: STAGING (+10 points)"
                recommendations+=("Consider additional testing for staging deployment")
            fi
            ;;
        "production")
            if [ $decision_score -ge 70 ]; then
                decision_score=$((decision_score + 25))
                log_ai "✅ Environment: PRODUCTION (+25 points)"
            else
                decision_score=$((decision_score + 5))
                log_ai "❌ Environment: PRODUCTION (+5 points)"
                recommendations+=("Production deployment requires higher quality gates")
            fi
            ;;
    esac
    
    # AI Decision
    local decision_percentage=$((decision_score * 100 / max_score))
    log_ai "🤖 AI Decision Score: $decision_score/$max_score ($decision_percentage%)"
    
    # Decision thresholds
    local deploy_decision="false"
    local deployment_strategy="standard"
    
    if [ $decision_percentage -ge 80 ]; then
        deploy_decision="true"
        deployment_strategy="standard"
        log_ai "🚀 AI Recommendation: PROCEED with deployment"
    elif [ $decision_percentage -ge 60 ]; then
        if [ "$environment" != "production" ]; then
            deploy_decision="true"
            deployment_strategy="canary"
            log_ai "🐤 AI Recommendation: PROCEED with CANARY deployment"
        else
            deploy_decision="false"
            log_ai "🛑 AI Recommendation: BLOCK production deployment (score too low)"
        fi
    else
        deploy_decision="false"
        log_ai "🛑 AI Recommendation: BLOCK deployment (quality gates not met)"
    fi
    
    # Output recommendations
    if [ ${#recommendations[@]} -gt 0 ]; then
        log_ai "📋 AI Recommendations:"
        for rec in "${recommendations[@]}"; do
            log_ai "  - $rec"
        done
    fi
    
    # Return decision
    echo "$deploy_decision:$deployment_strategy:$decision_percentage"
}

# Check deployment prerequisites
check_prerequisites() {
    log_info "Checking deployment prerequisites..."
    
    # Check required tools
    local missing_tools=()
    
    if ! command -v kubectl &> /dev/null; then
        missing_tools+=("kubectl")
    fi
    
    if ! command -v argocd &> /dev/null; then
        missing_tools+=("argocd")
    fi
    
    if ! command -v gh &> /dev/null; then
        missing_tools+=("gh")
    fi
    
    if [ ${#missing_tools[@]} -gt 0 ]; then
        log_error "Missing required tools: ${missing_tools[*]}"
        return 1
    fi
    
    # Check environment variables
    if [ -z "$ARGOCD_TOKEN" ] && [ "$ENVIRONMENT" != "development" ]; then
        log_warning "ARGOCD_TOKEN not set. Some operations may fail."
    fi
    
    if [ -z "$GITHUB_TOKEN" ]; then
        log_warning "GITHUB_TOKEN not set. GitHub operations may fail."
    fi
    
    log_success "Prerequisites check completed"
}

# Run pre-deployment tests
run_pre_deployment_tests() {
    log_info "Running pre-deployment tests..."
    
    local test_result="pass"
    
    # Run Flutter tests
    if [ -f "pubspec.yaml" ]; then
        log_info "Running Flutter tests..."
        if ! flutter test --coverage; then
            test_result="fail"
            log_error "Flutter tests failed"
        fi
    fi
    
    # Run integration tests if available
    if [ -d "integration_test" ]; then
        log_info "Running integration tests..."
        if ! flutter test integration_test/; then
            test_result="fail"
            log_error "Integration tests failed"
        fi
    fi
    
    # Run linting
    log_info "Running code analysis..."
    if ! flutter analyze; then
        test_result="warning"
        log_warning "Code analysis found issues"
    fi
    
    echo "$test_result"
}

# Run security scan
run_security_scan() {
    log_info "Running security scan..."
    
    local security_result="pass"
    
    # Run basic security checks
    if command -v semgrep &> /dev/null; then
        log_info "Running Semgrep security analysis..."
        if ! semgrep --config=auto --error --quiet .; then
            security_result="fail"
            log_error "Critical security issues found"
        elif ! semgrep --config=auto --quiet .; then
            security_result="warning"
            log_warning "Security warnings found"
        fi
    fi
    
    # Check for secrets
    log_info "Scanning for secrets..."
    if grep -r -i "password\|secret\|key\|token" . \
        --exclude-dir=.git \
        --exclude-dir=node_modules \
        --exclude-dir=.dart_tool \
        --exclude-dir=build \
        --include="*.dart" \
        --include="*.yaml" \
        --include="*.json" | grep -v "// TODO\|// FIXME\|example\|test" > /dev/null; then
        security_result="warning"
        log_warning "Potential secrets found in code"
    fi
    
    echo "$security_result"
}

# Analyze performance metrics
analyze_performance() {
    log_info "Analyzing performance metrics..."
    
    local performance_result="good"
    
    # Build and analyze bundle size
    if [ -f "pubspec.yaml" ]; then
        log_info "Building and analyzing bundle..."
        
        # Build web version
        if flutter build web --release; then
            # Check bundle size
            if [ -d "build/web" ]; then
                local bundle_size=$(du -s build/web | cut -f1)
                local main_js_size=$(stat -f%z build/web/main.dart.js 2>/dev/null || echo "0")
                
                # Performance thresholds
                if [ "$main_js_size" -gt 3000000 ]; then  # 3MB
                    performance_result="poor"
                    log_warning "Bundle size is large: $(($main_js_size / 1024 / 1024))MB"
                elif [ "$main_js_size" -gt 2000000 ]; then  # 2MB
                    performance_result="acceptable"
                    log_info "Bundle size is acceptable: $(($main_js_size / 1024 / 1024))MB"
                else
                    log_success "Bundle size is good: $(($main_js_size / 1024 / 1024))MB"
                fi
            fi
        else
            performance_result="poor"
            log_error "Build failed"
        fi
    fi
    
    echo "$performance_result"
}

# Deploy to ArgoCD
deploy_to_argocd() {
    local app_name="$1"
    local environment="$2"
    local strategy="$3"
    
    log_deploy "Deploying $app_name to $environment using $strategy strategy..."
    
    # Login to ArgoCD if token is provided
    if [ -n "$ARGOCD_TOKEN" ]; then
        log_info "Logging into ArgoCD..."
        argocd login "$ARGOCD_SERVER" --auth-token "$ARGOCD_TOKEN" --insecure || {
            log_error "Failed to login to ArgoCD"
            return 1
        }
    fi
    
    # Sync application
    local argocd_app="ventaza-customer-$environment"
    
    log_info "Syncing ArgoCD application: $argocd_app"
    
    if [ "$strategy" = "canary" ]; then
        # Implement canary deployment
        log_info "Implementing canary deployment strategy..."
        
        # Update canary weight to 10%
        argocd app patch "$argocd_app" --patch '[{
            "op": "replace",
            "path": "/spec/source/helm/parameters/0/value",
            "value": "10"
        }]' --type json || {
            log_warning "Failed to set canary weight"
        }
    fi
    
    # Trigger sync
    argocd app sync "$argocd_app" --prune || {
        log_error "Failed to sync ArgoCD application"
        return 1
    }
    
    # Wait for sync to complete
    log_info "Waiting for deployment to complete..."
    argocd app wait "$argocd_app" --timeout "$DEPLOYMENT_TIMEOUT" || {
        log_error "Deployment timed out"
        return 1
    }
    
    log_success "Deployment completed successfully"
}

# Health check
perform_health_check() {
    local environment="$1"
    local app_url="$2"
    
    log_info "Performing health check for $environment environment..."
    
    local retries=0
    local max_retries=$HEALTH_CHECK_RETRIES
    
    while [ $retries -lt $max_retries ]; do
        if curl -f -s "$app_url/health" > /dev/null 2>&1; then
            log_success "Health check passed"
            return 0
        fi
        
        retries=$((retries + 1))
        log_info "Health check attempt $retries/$max_retries failed. Retrying in 10 seconds..."
        sleep 10
    done
    
    log_error "Health check failed after $max_retries attempts"
    return 1
}

# Rollback deployment
rollback_deployment() {
    local app_name="$1"
    local environment="$2"
    
    log_warning "Rolling back deployment for $app_name in $environment..."
    
    local argocd_app="ventaza-customer-$environment"
    
    # Get previous revision
    local previous_revision=$(argocd app history "$argocd_app" --output json | \
        jq -r '.[1].revision' 2>/dev/null || echo "")
    
    if [ -n "$previous_revision" ]; then
        log_info "Rolling back to revision: $previous_revision"
        argocd app rollback "$argocd_app" "$previous_revision" || {
            log_error "Failed to rollback deployment"
            return 1
        }
        
        # Wait for rollback to complete
        argocd app wait "$argocd_app" --timeout "$DEPLOYMENT_TIMEOUT" || {
            log_error "Rollback timed out"
            return 1
        }
        
        log_success "Rollback completed successfully"
    else
        log_error "Could not determine previous revision for rollback"
        return 1
    fi
}

# Update GitHub deployment status
update_github_status() {
    local status="$1"
    local description="$2"
    local environment="$3"
    
    if [ -z "$GITHUB_TOKEN" ]; then
        log_warning "GitHub token not available. Skipping status update."
        return 0
    fi
    
    log_info "Updating GitHub deployment status: $status"
    
    # Get current commit SHA
    local commit_sha=$(git rev-parse HEAD 2>/dev/null || echo "")
    
    if [ -n "$commit_sha" ]; then
        gh api repos/:owner/:repo/deployments \
            --method POST \
            --field ref="$commit_sha" \
            --field environment="$environment" \
            --field description="$description" \
            --field auto_merge=false > /dev/null 2>&1 || {
            log_warning "Failed to update GitHub deployment status"
        }
    fi
}

# Main deployment function
main() {
    local app_name="${1:-ventaza-customer}"
    
    log_deploy "Starting AI-powered deployment for $app_name to $ENVIRONMENT environment..."
    
    # Check prerequisites
    if ! check_prerequisites; then
        log_error "Prerequisites check failed"
        exit 1
    fi
    
    # Run pre-deployment checks
    log_info "Running AI-powered pre-deployment analysis..."
    
    local test_results=$(run_pre_deployment_tests)
    local security_scan=$(run_security_scan)
    local performance_metrics=$(analyze_performance)
    
    # AI decision making
    local ai_decision=$(ai_deployment_decision "$ENVIRONMENT" "$test_results" "$security_scan" "$performance_metrics")
    local should_deploy=$(echo "$ai_decision" | cut -d: -f1)
    local deployment_strategy=$(echo "$ai_decision" | cut -d: -f2)
    local decision_score=$(echo "$ai_decision" | cut -d: -f3)
    
    # Send initial notification
    send_slack_notification \
        "🤖 AI Deployment Analysis Complete\nEnvironment: $ENVIRONMENT\nScore: $decision_score%\nDecision: $([ "$should_deploy" = "true" ] && echo "PROCEED" || echo "BLOCKED")\nStrategy: $deployment_strategy" \
        "$([ "$should_deploy" = "true" ] && echo "good" || echo "warning")" \
        "Deployment Analysis"
    
    # Check AI decision
    if [ "$should_deploy" != "true" ]; then
        log_error "AI blocked deployment due to quality gates not being met"
        update_github_status "failure" "AI blocked deployment (score: $decision_score%)" "$ENVIRONMENT"
        send_slack_notification \
            "🛑 Deployment BLOCKED by AI\nEnvironment: $ENVIRONMENT\nReason: Quality gates not met (score: $decision_score%)" \
            "danger" \
            "Deployment Blocked"
        exit 1
    fi
    
    # Proceed with deployment
    log_deploy "AI approved deployment. Proceeding with $deployment_strategy strategy..."
    
    update_github_status "pending" "Deployment in progress (AI score: $decision_score%)" "$ENVIRONMENT"
    
    # Deploy to ArgoCD
    if deploy_to_argocd "$app_name" "$ENVIRONMENT" "$deployment_strategy"; then
        log_success "Deployment to ArgoCD completed"
        
        # Determine app URL based on environment
        local app_url
        case "$ENVIRONMENT" in
            "development")
                app_url="https://dev.ventaza.com"
                ;;
            "staging")
                app_url="https://staging.ventaza.com"
                ;;
            "production")
                app_url="https://app.ventaza.com"
                ;;
            *)
                app_url="http://localhost:3000"
                ;;
        esac
        
        # Perform health check
        if perform_health_check "$ENVIRONMENT" "$app_url"; then
            log_success "Health check passed"
            update_github_status "success" "Deployment successful (AI score: $decision_score%)" "$ENVIRONMENT"
            send_slack_notification \
                "✅ Deployment SUCCESS\nEnvironment: $ENVIRONMENT\nStrategy: $deployment_strategy\nAI Score: $decision_score%\nURL: $app_url" \
                "good" \
                "Deployment Successful"
        else
            log_error "Health check failed"
            
            if [ "$ROLLBACK_ON_FAILURE" = "true" ]; then
                if rollback_deployment "$app_name" "$ENVIRONMENT"; then
                    update_github_status "failure" "Deployment failed, rollback successful" "$ENVIRONMENT"
                    send_slack_notification \
                        "⚠️ Deployment FAILED - Rollback SUCCESS\nEnvironment: $ENVIRONMENT\nReason: Health check failed" \
                        "warning" \
                        "Deployment Failed - Rolled Back"
                else
                    update_github_status "error" "Deployment and rollback failed" "$ENVIRONMENT"
                    send_slack_notification \
                        "🚨 Deployment FAILED - Rollback FAILED\nEnvironment: $ENVIRONMENT\nReason: Health check failed, rollback failed" \
                        "danger" \
                        "Critical Deployment Failure"
                fi
            else
                update_github_status "failure" "Deployment failed, no rollback" "$ENVIRONMENT"
                send_slack_notification \
                    "❌ Deployment FAILED\nEnvironment: $ENVIRONMENT\nReason: Health check failed" \
                    "danger" \
                    "Deployment Failed"
            fi
            exit 1
        fi
    else
        log_error "Deployment to ArgoCD failed"
        update_github_status "failure" "ArgoCD deployment failed" "$ENVIRONMENT"
        send_slack_notification \
            "❌ Deployment FAILED\nEnvironment: $ENVIRONMENT\nReason: ArgoCD deployment failed" \
            "danger" \
            "Deployment Failed"
        exit 1
    fi
    
    log_success "AI-powered deployment completed successfully!"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --environment|-e)
            ENVIRONMENT="$2"
            shift 2
            ;;
        --argocd-server)
            ARGOCD_SERVER="$2"
            shift 2
            ;;
        --argocd-token)
            ARGOCD_TOKEN="$2"
            shift 2
            ;;
        --github-token)
            GITHUB_TOKEN="$2"
            shift 2
            ;;
        --slack-webhook)
            SLACK_WEBHOOK="$2"
            shift 2
            ;;
        --no-rollback)
            ROLLBACK_ON_FAILURE="false"
            shift
            ;;
        --help)
            echo "Usage: $0 [OPTIONS] [APP_NAME]"
            echo ""
            echo "Options:"
            echo "  -e, --environment ENV     Target environment (development|staging|production)"
            echo "  --argocd-server URL       ArgoCD server URL"
            echo "  --argocd-token TOKEN      ArgoCD authentication token"
            echo "  --github-token TOKEN      GitHub authentication token"
            echo "  --slack-webhook URL       Slack webhook URL for notifications"
            echo "  --no-rollback             Disable automatic rollback on failure"
            echo "  --help                    Show this help message"
            echo ""
            echo "Environment Variables:"
            echo "  ENVIRONMENT               Target environment"
            echo "  ARGOCD_SERVER             ArgoCD server URL"
            echo "  ARGOCD_TOKEN              ArgoCD authentication token"
            echo "  GITHUB_TOKEN              GitHub authentication token"
            echo "  SLACK_WEBHOOK             Slack webhook URL"
            echo "  ROLLBACK_ON_FAILURE       Enable/disable rollback (true|false)"
            exit 0
            ;;
        *)
            APP_NAME="$1"
            shift
            ;;
    esac
done

# Run main function
main "${APP_NAME:-ventaza-customer}"