# 🏗️ Architecture Blueprints

Welcome to the **Architecture Blueprints** repository! This is your central hub for curated, production-ready application templates, naming standards, and best practices for building scalable and maintainable applications.

## 📋 Purpose

This repository provides:

- **🎯 Standardized Application Templates**: Pre-configured project skeletons with best practices baked in
- **📐 Naming Conventions**: Consistent naming standards across all projects
- **🔧 Ready-to-Deploy Configurations**: Complete setup including Docker, Kubernetes, CI/CD, and more
- **📚 Comprehensive Documentation**: Each template includes detailed README files and usage guides
- **🤖 Reusable AI Context**: Shared GitHub Copilot guidance that teams can adapt across repositories
- **🤝 Collaborative Framework**: Community-driven templates that evolve with engineering needs

## 🚀 Available Templates

### [Python FastAPI](./python-fastapi/)

Production-ready Python FastAPI template with enterprise-grade features:

- **OpenTelemetry Integration**: Distributed tracing and metrics
- **Security Features**: OPA integration, middleware patterns
- **Kubernetes Ready**: Complete K8s manifests with HPA, NetworkPolicy, ServiceMonitor
- **Testing Suite**: Comprehensive test coverage with pytest
- **Docker Compose**: Local development environment with OTEL collector

**Quick Start**: [Python FastAPI Documentation](./python-fastapi/README.md)

---

## 📂 Repository Structure

```text
312826_architecture_blueprints/
├── README.md                    # This file
├── ai-context/                  # Shared GitHub Copilot source templates
├── docs/                        # Cross-template documentation and guides
├── python-fastapi/              # FastAPI application template
│   ├── README.md                # Template-specific documentation
│   ├── app/                     # Application source code
│   ├── k8s/                     # Kubernetes manifests
│   ├── tests/                   # Test suite
│   └── ...                      # Additional configuration files
└── [future-templates]/          # More templates coming soon!
```

## 🎯 How to Use These Templates

### 1. **Choose Your Template**

Browse the available templates and select the one that best fits your project needs.

### 2. **Copy the Template**

```bash
# Clone the repository
git clone <repository-url>

# Copy the template to your project location
cp -r 312826_architecture_blueprints/python-fastapi /path/to/your/new-project

# Remove git history (start fresh)
cd /path/to/your/new-project
rm -rf .git
git init
```

### 3. **Customize for Your Needs**

- Update the README with your project-specific information
- Modify configuration files (replace placeholder values)
- Adjust dependencies based on your requirements
- Follow the template's documentation for specific customization steps

### 4. **Deploy**

Each template includes deployment instructions for:

- Local development (Docker Compose)
- Kubernetes environments
- CI/CD integration

## 🤖 Shared AI Context

The repository also includes a reusable `ai-context/` baseline for GitHub Copilot.

- Use [docs/context-driven-development-guide.md](./docs/context-driven-development-guide.md) for the primary guide to Context-Driven Development with GitHub Copilot and the role of `ai-context/` as the team's central hub.
- Use [docs/working-with-ai-context.md](./docs/working-with-ai-context.md) for the operational guide to consuming, versioning, and contributing shared AI context assets.
- Treat files under `ai-context/` as reusable source material, not as automatically active Copilot configuration.

## 🤝 Contributing

**We encourage all engineering teams to contribute!** This repository thrives on collaboration and shared knowledge.

### How to Contribute

#### 🆕 Adding a New Template

1. **Create a new folder** with a descriptive name (e.g., `nodejs-express`, `react-spa`, `go-grpc`)
2. **Include essential components**:

   - Complete application code structure
   - `README.md` with comprehensive documentation
   - Docker and Docker Compose configurations
   - Kubernetes manifests (if applicable)
   - CI/CD examples
   - Testing framework setup
   - Configuration examples

3. **Follow the standard structure**:

   ```text
   your-template/
   ├── README.md              # Detailed documentation
   ├── Dockerfile             # Container definition
   ├── docker-compose.yaml    # Local development setup
   ├── app/                   # Application source code
   ├── tests/                 # Test suite
   ├── k8s/                   # Kubernetes manifests
   ├── .github/               # CI/CD workflows (optional)
   └── docs/                  # Additional documentation
   ```

4. **Submit a Pull Request** with:
   - Clear description of the template
   - Use cases and target audience
   - Any prerequisites or dependencies
   - Screenshots or examples (if applicable)

#### ✨ Improving Existing Templates

- Report issues or suggest improvements
- Add missing documentation
- Update dependencies
- Enhance testing coverage
- Add new features or patterns

#### 📖 Documentation Updates

- Fix typos or clarify instructions
- Add troubleshooting guides
- Include real-world examples
- Share lessons learned

### Contribution Guidelines

- **Follow existing patterns**: Maintain consistency with current templates
- **Document thoroughly**: Include clear README files and inline comments
- **Test your changes**: Ensure templates work as expected
- **Keep it production-ready**: Templates should reflect best practices
- **Be inclusive**: Consider different use cases and skill levels

## 📐 Naming Standards

All templates should follow these naming conventions:

- **Repository/Folder Names**: `lowercase-with-hyphens`
- **File Names**: Follow language-specific conventions
  - Python: `snake_case.py`
  - JavaScript/TypeScript: `camelCase.js` or `kebab-case.js`
  - YAML/Config: `kebab-case.yaml`
- **Environment Variables**: `UPPER_CASE_WITH_UNDERSCORES`
- **Kubernetes Resources**: `kebab-case` with appropriate prefixes

## 🎓 Best Practices

Each template embodies:

- ✅ **Security First**: Authentication, authorization, and secure defaults
- ✅ **Observability**: Logging, metrics, and tracing built-in
- ✅ **Scalability**: Horizontal scaling and resource optimization
- ✅ **Resilience**: Health checks, graceful shutdown, circuit breakers
- ✅ **Testability**: Unit, integration, and E2E test frameworks
- ✅ **Documentation**: Clear README files and inline comments
- ✅ **CI/CD Ready**: Automated testing and deployment pipelines

## 🔄 Keeping Templates Up-to-Date

This is a **living repository**. Templates are regularly updated to:

- Incorporate latest framework versions
- Apply security patches
- Add new features and patterns
- Reflect changing best practices
- Address community feedback

## 📞 Support & Feedback

- **Questions?** Open an issue with the `question` label
- **Found a bug?** Report it with the `bug` label
- **Have an idea?** Share it with the `enhancement` label
- **Want to discuss?** Start a discussion in the repository

## 🗺️ Roadmap

Planned additions include:

- **Node.js/Express** template
- **React/Next.js** SPA templates
- **Go** microservice template
- **.NET Core** API template
- **Java Spring Boot** template
- **Terraform module** templates
- **Helm chart** templates

*Want to contribute a template from this list? Jump in and help make it happen!*

---

## 🌟 Why Use These Templates?

- **⏱️ Faster Time-to-Market**: Start with proven foundations
- **🛡️ Reduced Risk**: Built-in security and reliability patterns
- **🔄 Consistency**: Standardized approach across teams
- **📚 Knowledge Sharing**: Learn from collective experience
- **🚀 Focus on Features**: Spend less time on boilerplate, more on innovation

---

**Let's build better, together!** 🤝

*For infrastructure and deployment configurations, see the [312826_Infrastructure](https://github.com/Accenture-NEU/312826_Infrastructure) repository.*
*For CI/CD pipelines and workflows, see the [312826_ci-cd](https://github.com/Accenture-NEU/312826_ci-cd) repository.*
