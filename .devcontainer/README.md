# Ventaza Customer App - Development Container

This directory contains the development container configuration for the Ventaza Customer App, providing a complete, AI-powered development environment with integrated CI/CD tools.

## 🚀 Quick Start

### Prerequisites

- [Docker](https://www.docker.com/get-started) installed and running
- [VS Code](https://code.visualstudio.com/) with the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

### Getting Started

1. **Open in Dev Container**
   ```bash
   # Clone the repository
   git clone <repository-url>
   cd egrocer_customer
   
   # Open in VS Code
   code .
   
   # When prompted, click "Reopen in Container"
   # Or use Command Palette: "Dev Containers: Reopen in Container"
   ```

2. **Automatic Setup**
   The container will automatically:
   - Install Flutter SDK and dependencies
   - Set up Android SDK and tools
   - Configure development databases (PostgreSQL, Redis)
   - Start monitoring services (Prometheus, Grafana)
   - Install AI-powered development tools
   - Run initial setup scripts

3. **Manual Setup (if needed)**
   ```bash
   # Run the setup script manually
   ./.devcontainer/scripts/setup-dev.sh
   ```

## 🏗️ Architecture

### Container Services

| Service | Port | Description |
|---------|------|-------------|
| **Flutter App** | 3000 | Main development server |
| **Flutter DevTools** | 4040 | Flutter debugging tools |
| **PostgreSQL** | 5432 | Development database |
| **Redis** | 6379 | Caching and session storage |
| **SonarQube** | 9000 | Code quality analysis |
| **Prometheus** | 9090 | Metrics collection |
| **Grafana** | 3001 | Monitoring dashboards |
| **MailHog** | 8025 | Email testing |
| **MinIO** | 9001/9002 | S3-compatible storage |
| **Nginx** | 80/443 | Reverse proxy |

### Development Tools

#### Core Development
- **Flutter SDK 3.16.0** - Cross-platform app development
- **Dart SDK** - Programming language
- **Android SDK** - Android development tools
- **Node.js 18** - JavaScript runtime
- **Python 3** - Scripting and AI tools

#### AI-Powered Tools
- **SonarQube** - Code quality and security analysis
- **Semgrep** - Static analysis security scanner
- **CodeClimate** - Automated code review
- **GitHub Copilot** - AI pair programming (if configured)
- **TabNine** - AI code completion

#### DevOps & CI/CD
- **Docker** - Containerization
- **kubectl** - Kubernetes CLI
- **Helm** - Kubernetes package manager
- **ArgoCD CLI** - GitOps deployment
- **GitHub CLI** - GitHub integration

#### Monitoring & Observability
- **Prometheus** - Metrics collection
- **Grafana** - Visualization and dashboards
- **Lighthouse CI** - Performance monitoring
- **Flutter DevTools** - Flutter-specific debugging

## 🤖 AI-Powered Features

### 1. Intelligent Code Analysis

The development environment includes AI-powered code analysis tools:

```bash
# Run comprehensive AI code analysis
./.devcontainer/scripts/ai-code-analysis.sh

# With custom parameters
./.devcontainer/scripts/ai-code-analysis.sh \
  --sonar-token YOUR_TOKEN \
  --coverage-threshold 85
```

**Features:**
- **Static Code Analysis** - Automated code quality checks
- **Security Scanning** - Vulnerability detection and secret scanning
- **Performance Analysis** - Bundle size and build time optimization
- **Code Complexity Analysis** - Maintainability metrics
- **Dependency Analysis** - Circular dependency detection

### 2. AI-Driven Deployment

Automated deployment with AI decision-making:

```bash
# Deploy with AI analysis
./.devcontainer/scripts/deploy-automation.sh --environment staging

# Production deployment with full checks
./.devcontainer/scripts/deploy-automation.sh \
  --environment production \
  --argocd-token YOUR_TOKEN \
  --slack-webhook YOUR_WEBHOOK
```

**AI Decision Matrix:**
- **Test Results** (30 points) - Unit, integration, and widget tests
- **Security Scan** (25 points) - Vulnerability and secret detection
- **Performance Metrics** (20 points) - Bundle size and build performance
- **Environment Readiness** (25 points) - Environment-specific requirements

**Deployment Strategies:**
- **Standard** - Direct deployment (80%+ score)
- **Canary** - Gradual rollout (60-79% score)
- **Blocked** - Deployment prevented (<60% score)

### 3. Intelligent Testing

AI-powered test selection and execution:

```bash
# Run intelligent test suite
flutter test --coverage

# Generate AI-enhanced coverage report
./.devcontainer/scripts/ai-code-analysis.sh
```

## 📁 Directory Structure

```
.devcontainer/
├── devcontainer.json          # VS Code dev container configuration
├── docker-compose.yml         # Multi-service development environment
├── Dockerfile                 # Development container image
├── README.md                  # This documentation
├── scripts/                   # Automation scripts
│   ├── setup-dev.sh          # Environment setup automation
│   ├── ai-code-analysis.sh   # AI-powered code analysis
│   └── deploy-automation.sh  # AI-driven deployment
├── grafana/                   # Grafana configuration
│   ├── provisioning/         # Datasources and dashboards
│   └── dashboards/           # Custom dashboards
└── nginx/                     # Nginx proxy configuration
    ├── nginx.conf
    └── conf.d/
```

## 🛠️ Development Workflow

### 1. Daily Development

```bash
# Start development server
flutter run -d web-server --web-port 3000

# Run tests with coverage
flutter test --coverage

# Analyze code quality
flutter analyze

# Run AI code analysis
./.devcontainer/scripts/ai-code-analysis.sh
```

### 2. Pre-Commit Workflow

```bash
# Run pre-commit hooks
pre-commit run --all-files

# Format code
dart format .

# Fix analysis issues
dart fix --apply
```

### 3. CI/CD Integration

The development environment integrates with:

- **GitHub Actions** - Automated CI/CD pipelines
- **ArgoCD** - GitOps deployment
- **SonarQube** - Continuous code quality
- **Slack** - Team notifications

## 🔧 Configuration

### Environment Variables

Create a `.env` file in the project root:

```bash
# Development Configuration
ENVIRONMENT=development
DATABASE_URL=postgresql://ventaza_user:ventaza_pass@postgres-dev:5432/ventaza_dev
REDIS_URL=redis://redis-dev:6379

# AI Tools Configuration
SONAR_HOST_URL=http://localhost:9000
SONAR_TOKEN=your_sonar_token

# CI/CD Configuration
ARGOCD_SERVER=argocd.ventaza.local
ARGOCD_TOKEN=your_argocd_token
GITHUB_TOKEN=your_github_token
SLACK_WEBHOOK=your_slack_webhook

# Feature Flags
ENABLE_AI_TOOLS=true
ENABLE_MONITORING=true
ENABLE_SECURITY_SCAN=true
```

### VS Code Settings

The container automatically configures VS Code with:

- **Flutter/Dart Extensions** - Language support and debugging
- **AI Tools** - GitHub Copilot, TabNine integration
- **Code Quality** - SonarLint, ESLint integration
- **DevOps Tools** - Docker, Kubernetes extensions

### Custom Configuration

Modify `devcontainer.json` to customize:

```json
{
  "customizations": {
    "vscode": {
      "settings": {
        "dart.flutterSdkPath": "/usr/local/flutter",
        "editor.formatOnSave": true
      },
      "extensions": [
        "dart-code.flutter",
        "github.copilot"
      ]
    }
  }
}
```

## 📊 Monitoring & Observability

### Grafana Dashboards

Access Grafana at `http://localhost:3001` (admin/admin123):

- **Application Metrics** - Performance and usage
- **Infrastructure Metrics** - Container and service health
- **CI/CD Metrics** - Build and deployment statistics
- **Code Quality Metrics** - Technical debt and coverage

### Prometheus Metrics

Access Prometheus at `http://localhost:9090`:

- Application performance metrics
- Infrastructure monitoring
- Custom business metrics
- Alert rules and notifications

### SonarQube Analysis

Access SonarQube at `http://localhost:9000`:

- Code quality gates
- Security vulnerability reports
- Technical debt analysis
- Coverage reports

## 🔒 Security

### Security Scanning

The environment includes multiple security layers:

1. **Static Analysis** - Semgrep, SonarQube security rules
2. **Secret Detection** - Automated secret scanning
3. **Dependency Scanning** - Vulnerability detection in dependencies
4. **Container Scanning** - Docker image security analysis

### Best Practices

- **Secrets Management** - Use environment variables, never commit secrets
- **Access Control** - Principle of least privilege
- **Network Security** - Isolated container networks
- **Regular Updates** - Automated dependency updates

## 🚀 Performance Optimization

### Build Optimization

```bash
# Analyze bundle size
flutter build web --analyze-size

# Profile build performance
flutter build web --profile

# Optimize for production
flutter build web --release --dart-define=FLUTTER_WEB_USE_SKIA=true
```

### Runtime Optimization

- **Code Splitting** - Lazy loading of features
- **Tree Shaking** - Remove unused code
- **Asset Optimization** - Compress images and fonts
- **Caching Strategy** - Implement effective caching

## 🧪 Testing Strategy

### Test Types

1. **Unit Tests** - Individual component testing
2. **Widget Tests** - UI component testing
3. **Integration Tests** - End-to-end testing
4. **Performance Tests** - Load and stress testing

### AI-Enhanced Testing

- **Intelligent Test Selection** - Run only relevant tests
- **Test Generation** - AI-assisted test creation
- **Coverage Analysis** - Smart coverage reporting
- **Regression Detection** - Automated regression testing

## 📚 Additional Resources

### Documentation

- [Flutter Documentation](https://docs.flutter.dev/)
- [Dart Documentation](https://dart.dev/guides)
- [VS Code Dev Containers](https://code.visualstudio.com/docs/remote/containers)
- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)

### Learning Resources

- [Flutter Codelabs](https://docs.flutter.dev/codelabs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [DevOps Best Practices](https://docs.microsoft.com/en-us/azure/devops/learn/)

### Community

- [Flutter Community](https://flutter.dev/community)
- [Dart Community](https://dart.dev/community)
- [GitHub Discussions](https://github.com/flutter/flutter/discussions)

## 🆘 Troubleshooting

### Common Issues

#### Container Won't Start

```bash
# Check Docker status
docker ps

# Rebuild container
docker-compose down
docker-compose build --no-cache
docker-compose up
```

#### Flutter Issues

```bash
# Clean Flutter cache
flutter clean
flutter pub get

# Reset Flutter configuration
flutter config --clear-features
flutter config --enable-web
```

#### Database Connection Issues

```bash
# Check PostgreSQL status
docker-compose logs postgres-dev

# Reset database
docker-compose down -v
docker-compose up postgres-dev
```

#### Performance Issues

```bash
# Check resource usage
docker stats

# Optimize container resources
# Edit docker-compose.yml memory limits
```

### Getting Help

1. **Check Logs** - Use `docker-compose logs [service]`
2. **GitHub Issues** - Report bugs and feature requests
3. **Team Chat** - Slack/Teams for immediate help
4. **Documentation** - Check this README and linked resources

## 🔄 Updates and Maintenance

### Regular Updates

```bash
# Update Flutter SDK
flutter upgrade

# Update dependencies
flutter pub upgrade

# Update container images
docker-compose pull
docker-compose build --no-cache
```

### Maintenance Tasks

- **Weekly** - Update dependencies and security patches
- **Monthly** - Review and update AI tool configurations
- **Quarterly** - Major version updates and architecture reviews

---

## 📝 License

This development environment configuration is part of the Ventaza Customer App project. See the main project LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run AI code analysis
5. Submit a pull request

For detailed contribution guidelines, see CONTRIBUTING.md in the main project.

---

**Happy Coding! 🚀**

*This development environment is powered by AI to help you build better software faster.*