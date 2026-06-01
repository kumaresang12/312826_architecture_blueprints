# Code Quality Metrics — Comprehensive Guide

Opinionated tooling for static analysis, complexity, security, and coverage across all
supported languages. Designed to replicate SonarQube-class insight using only open-source
CLI tools — no SonarQube server required. All tools produce machine-readable output
(SARIF, JSON, XML, HTML) suitable for CI/CD gating and local dashboards.

---

## Metric Categories (SonarQube parity)

| SonarQube concept | Open-source equivalent |
|---|---|
| Bugs | Language linter + static analyser |
| Vulnerabilities | Security linter + CVE scanner |
| Code Smells | Complexity + style lint |
| Coverage | Per-language coverage tool, ≥ 80% line / 70% branch |
| Duplications | `jscpd` (all languages) |
| Cognitive Complexity | `radon`, `gocyclo`, `clippy`, PMD |
| Security Hotspots | `semgrep` + language security linter |
| Technical Debt | Sum of lint violations × fix-time estimate |

---

## Quality Gate Thresholds

| Metric | Gate threshold | Hard fail? |
|---|---|---|
| Lint errors | 0 | yes |
| Security findings (high/critical) | 0 | yes |
| CVE score ≥ 7.0 | 0 | yes |
| Detected secrets | 0 | yes |
| Test coverage (line) | ≥ 80% | yes |
| Test coverage (branch) | ≥ 70% | yes |
| Cyclomatic complexity per function | ≤ 10 | yes |
| Code duplication | ≤ 3% | warn |
| Security findings (medium) | ≤ 5 | warn |

---

## 1. Python

### Tool suite

| Tool | Category | Install |
|---|---|---|
| `ruff` | Lint + format | `pip install ruff` |
| `mypy` | Type checking | `pip install mypy` |
| `radon` | Cyclomatic + halstead + maintainability | `pip install radon` |
| `xenon` | Complexity gate (wraps radon) | `pip install xenon` |
| `bandit` | Security SAST | `pip install bandit` |
| `semgrep` | SAST (cross-language) | `pip install semgrep` |
| `pip-audit` | Dependency CVE | `pip install pip-audit` |
| `safety` | Dependency CVE (alternative) | `pip install safety` |
| `vulture` | Dead code detection | `pip install vulture` |
| `pytest-cov` | Coverage | `pip install pytest-cov` |
| `jscpd` | Code duplication | `npm install -g jscpd` |

### `pyproject.toml` configuration

```toml
[tool.ruff]
line-length = 100
target-version = "py311"
select = ["E", "F", "I", "N", "UP", "S", "B", "A", "C4", "T20", "RUF", "C90"]
# C90 = mccabe complexity

[tool.ruff.lint.mccabe]
max-complexity = 10

[tool.ruff.lint.per-file-ignores]
"tests/**" = ["S101"]

[tool.mypy]
strict = true
python_version = "3.11"

[tool.bandit]
skips = ["B101"]       # skip assert-in-test detection
recursive = true
targets = ["src"]
severity = "medium"    # report medium and above

[tool.coverage.run]
branch = true
source = ["src"]
omit = ["tests/*", "**/__init__.py"]

[tool.coverage.report]
fail_under = 80
show_missing = true
skip_covered = false

[tool.pytest.ini_options]
addopts = "--cov=src --cov-branch --cov-report=term-missing --cov-report=html:reports/coverage --cov-fail-under=80"
```

### Makefile targets

```makefile
PYTHON_SRC := src
REPORTS    := reports

.PHONY: lint format typecheck complexity security coverage duplication quality ci-quality

lint:
	ruff check $(PYTHON_SRC) --fix
	ruff format $(PYTHON_SRC)

format-check:
	ruff format --check $(PYTHON_SRC)

typecheck:
	mypy --strict $(PYTHON_SRC)

complexity:
	@echo "=== Cyclomatic complexity (fail on C or worse) ==="
	radon cc -n C $(PYTHON_SRC)
	xenon --max-absolute B --max-modules A --max-average A $(PYTHON_SRC)
	@echo "=== Maintainability index ==="
	radon mi -n B $(PYTHON_SRC)
	@echo "=== Halstead metrics ==="
	radon hal $(PYTHON_SRC)

security:
	@mkdir -p $(REPORTS)
	bandit -ll -r $(PYTHON_SRC) -f json -o $(REPORTS)/bandit.json || bandit -ll -r $(PYTHON_SRC)
	pip-audit --output $(REPORTS)/pip-audit.json --format json || pip-audit
	semgrep --config=auto --json --output=$(REPORTS)/semgrep.json $(PYTHON_SRC) || semgrep --config=auto $(PYTHON_SRC)

dead-code:
	vulture $(PYTHON_SRC) --min-confidence 80

duplication:
	jscpd $(PYTHON_SRC) --min-lines 5 --min-tokens 50 --reporters html,json --output $(REPORTS)/duplication

coverage:
	pytest --cov=$(PYTHON_SRC) --cov-branch --cov-report=term-missing \
	       --cov-report=html:$(REPORTS)/coverage --cov-fail-under=80

# Full quality gate — runs everything, fails on any error
quality: format-check typecheck complexity security dead-code duplication coverage

# CI variant — no auto-fix, stricter
ci-quality: format-check lint typecheck complexity security coverage duplication
```

---

## 2. TypeScript / JavaScript

### Tool suite

| Tool | Category | Install |
|---|---|---|
| `eslint` + `@typescript-eslint` | Lint | `npm i -D eslint @typescript-eslint/eslint-plugin` |
| `prettier` | Format | `npm i -D prettier` |
| `tsc` | Type checking | included in `typescript` |
| `eslint-plugin-security` | Security lint | `npm i -D eslint-plugin-security` |
| `eslint-plugin-sonarjs` | SonarJS rules (complexity, smells) | `npm i -D eslint-plugin-sonarjs` |
| `eslint-plugin-unicorn` | Best practices | `npm i -D eslint-plugin-unicorn` |
| `npm audit` | Dependency CVE | built-in |
| `semgrep` | SAST | `pip install semgrep` |
| `knip` | Dead exports / unused deps | `npm i -D knip` |
| `jscpd` | Duplication | `npm i -D jscpd` |
| `jest` / `vitest` | Coverage | project-dependent |
| `@stryker-mutator/core` | Mutation testing | `npm i -D @stryker-mutator/core` |

### `package.json` scripts

```json
{
  "scripts": {
    "lint":          "eslint . --ext .ts,.tsx,.js,.jsx --max-warnings 0",
    "lint:fix":      "eslint . --ext .ts,.tsx,.js,.jsx --fix",
    "format":        "prettier --write .",
    "format:check":  "prettier --check .",
    "typecheck":     "tsc --noEmit",
    "test":          "jest --coverage --passWithNoTests",
    "test:mutation": "stryker run",
    "audit":         "npm audit --audit-level=moderate",
    "dead-code":     "knip",
    "duplication":   "jscpd src --min-lines 5 --min-tokens 50 --reporters html,json --output reports/duplication",
    "security":      "npm run audit && semgrep --config=auto --json --output=reports/semgrep.json src || semgrep --config=auto src",
    "quality":       "npm run format:check && npm run lint && npm run typecheck && npm run security && npm run dead-code && npm run duplication && npm test",
    "ci:quality":    "npm run format:check && npm run lint && npm run typecheck && npm run audit && npm test"
  },
  "jest": {
    "coverageThreshold": {
      "global": { "lines": 80, "branches": 70, "functions": 80, "statements": 80 }
    },
    "coverageReporters": ["text", "lcov", "html"],
    "coverageDirectory": "reports/coverage"
  }
}
```

### `.eslintrc.json` — key quality rules

```json
{
  "extends": [
    "eslint:recommended",
    "plugin:@typescript-eslint/strict",
    "plugin:security/recommended",
    "plugin:sonarjs/recommended"
  ],
  "plugins": ["@typescript-eslint", "security", "sonarjs", "unicorn"],
  "rules": {
    "complexity":                   ["error", 10],
    "max-depth":                    ["error", 4],
    "max-lines-per-function":       ["error", {"max": 40, "skipBlankLines": true, "skipComments": true}],
    "max-params":                   ["error", 5],
    "max-statements":               ["error", 20],
    "sonarjs/cognitive-complexity": ["error", 15],
    "sonarjs/no-duplicate-string":  ["warn", {"threshold": 3}],
    "no-console":                   "error",
    "no-debugger":                  "error",
    "@typescript-eslint/no-explicit-any":       "error",
    "@typescript-eslint/explicit-function-return-type": "warn"
  }
}
```

### `jscpd.config.json`

```json
{
  "minLines":   5,
  "minTokens":  50,
  "reporters":  ["html", "json", "consoleFull"],
  "ignore":     ["**/*.test.ts", "**/*.spec.ts", "**/node_modules/**"],
  "output":     "reports/duplication",
  "threshold":  3
}
```

---

## 3. Rust

### Tool suite

| Tool | Category | Install |
|---|---|---|
| `clippy` | Lint + complexity | `rustup component add clippy` |
| `rustfmt` | Format | `rustup component add rustfmt` |
| `cargo-audit` | Dependency CVE | `cargo install cargo-audit` |
| `cargo-deny` | CVE + license + duplicate deps | `cargo install cargo-deny` |
| `semgrep` | SAST | `pip install semgrep` |
| `cargo-tarpaulin` | Coverage (Linux) | `cargo install cargo-tarpaulin` |
| `cargo-llvm-cov` | Coverage (macOS/cross-platform) | `cargo install cargo-llvm-cov` |
| `cargo-udeps` | Unused dependencies | `cargo install cargo-udeps` |
| `cargo-geiger` | Unsafe code audit | `cargo install cargo-geiger` |
| `jscpd` | Duplication | `npm install -g jscpd` |

### `Cargo.toml` lint configuration

```toml
[lints.rust]
unsafe_code          = "forbid"
unused_imports       = "deny"
dead_code            = "warn"

[lints.clippy]
pedantic             = "warn"
nursery              = "warn"
cargo                = "warn"
unwrap_used          = "deny"
expect_used          = "warn"
panic                = "deny"
integer_arithmetic   = "warn"
indexing_slicing     = "warn"
float_arithmetic     = "warn"
```

### `deny.toml` (cargo-deny)

```toml
[advisories]
db-path = "~/.cargo/advisory-db"
db-urls = ["https://github.com/rustsec/advisory-db"]
vulnerability = "deny"
unmaintained   = "warn"
unsound        = "deny"
notice         = "warn"

[licenses]
allow = ["MIT", "Apache-2.0", "ISC", "BSD-2-Clause", "BSD-3-Clause"]
deny  = ["GPL-3.0"]

[bans]
multiple-versions = "warn"
wildcards         = "deny"
```

### Makefile targets

```makefile
REPORTS := reports

.PHONY: lint format typecheck security coverage unsafe duplication quality ci-quality

lint:
	cargo clippy -- -D warnings -D clippy::pedantic

format:
	cargo fmt

format-check:
	cargo fmt --check

security:
	@mkdir -p $(REPORTS)
	cargo audit --json > $(REPORTS)/cargo-audit.json || cargo audit
	cargo deny check

unsafe:
	cargo geiger 2>&1 | tee $(REPORTS)/unsafe-report.txt

coverage:
	@mkdir -p $(REPORTS)
	cargo llvm-cov --html --output-dir $(REPORTS)/coverage -- --test-threads=1
	cargo llvm-cov --fail-under-lines 80

dead-code:
	cargo +nightly udeps

duplication:
	jscpd src --min-lines 5 --min-tokens 50 --reporters html,json --output $(REPORTS)/duplication

quality: format-check lint security unsafe coverage dead-code duplication

ci-quality: format-check lint security coverage
	cargo test
```

---

## 4. Java

### Tool suite

| Tool | Category | Integration |
|---|---|---|
| Checkstyle | Style lint | Maven / Gradle plugin |
| PMD | Bug patterns + complexity | Maven / Gradle plugin |
| SpotBugs + find-sec-bugs | Bug finding + security SAST | Maven / Gradle plugin |
| OWASP Dependency Check | Dependency CVE | Maven / Gradle plugin |
| JaCoCo | Coverage | Maven / Gradle plugin |
| Semgrep | SAST | CLI |
| jscpd | Duplication | CLI |
| ArchUnit | Architecture enforcement | JUnit test |
| Pitest | Mutation testing | Maven plugin |

### `pom.xml` — complete quality plugin block

```xml
<build><plugins>

  <!-- Checkstyle: style and coding standard -->
  <plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-checkstyle-plugin</artifactId>
    <version>3.4.0</version>
    <configuration>
      <configLocation>google_checks.xml</configLocation>
      <failsOnError>true</failsOnError>
      <includeTestSourceDirectory>true</includeTestSourceDirectory>
    </configuration>
    <executions>
      <execution><phase>verify</phase><goals><goal>check</goal></goals></execution>
    </executions>
  </plugin>

  <!-- PMD: code smells, complexity, copy-paste detection -->
  <plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-pmd-plugin</artifactId>
    <version>3.24.0</version>
    <configuration>
      <failOnViolation>true</failOnViolation>
      <printFailingErrors>true</printFailingErrors>
      <minimumTokens>50</minimumTokens>   <!-- CPD duplication threshold -->
      <rulesets>
        <ruleset>category/java/bestpractices.xml</ruleset>
        <ruleset>category/java/design.xml</ruleset>
        <ruleset>category/java/errorprone.xml</ruleset>
        <ruleset>category/java/security.xml</ruleset>
        <ruleset>category/java/complexity.xml</ruleset>
      </rulesets>
    </configuration>
    <executions>
      <execution><phase>verify</phase><goals><goal>check</goal><goal>cpd-check</goal></goals></execution>
    </executions>
  </plugin>

  <!-- SpotBugs + find-sec-bugs: bug patterns + security -->
  <plugin>
    <groupId>com.github.spotbugs</groupId>
    <artifactId>spotbugs-maven-plugin</artifactId>
    <version>4.8.6.4</version>
    <configuration>
      <effort>Max</effort>
      <threshold>Medium</threshold>
      <failOnError>true</failOnError>
      <plugins>
        <plugin>
          <groupId>com.h3xstream.findsecbugs</groupId>
          <artifactId>findsecbugs-plugin</artifactId>
          <version>1.13.0</version>
        </plugin>
      </plugins>
    </configuration>
    <executions>
      <execution><phase>verify</phase><goals><goal>check</goal></goals></execution>
    </executions>
  </plugin>

  <!-- JaCoCo: coverage with line + branch gate -->
  <plugin>
    <groupId>org.jacoco</groupId>
    <artifactId>jacoco-maven-plugin</artifactId>
    <version>0.8.12</version>
    <executions>
      <execution><id>prepare-agent</id><goals><goal>prepare-agent</goal></goals></execution>
      <execution>
        <id>report</id>
        <phase>verify</phase>
        <goals><goal>report</goal></goals>
        <configuration>
          <outputDirectory>${project.build.directory}/reports/coverage</outputDirectory>
        </configuration>
      </execution>
      <execution>
        <id>check</id>
        <phase>verify</phase>
        <goals><goal>check</goal></goals>
        <configuration>
          <rules><rule><limits>
            <limit><counter>LINE</counter><value>COVEREDRATIO</value><minimum>0.80</minimum></limit>
            <limit><counter>BRANCH</counter><value>COVEREDRATIO</value><minimum>0.70</minimum></limit>
            <limit><counter>COMPLEXITY</counter><value>COVEREDRATIO</value><minimum>0.80</minimum></limit>
          </limits></rule></rules>
        </configuration>
      </execution>
    </executions>
  </plugin>

  <!-- OWASP Dependency Check -->
  <plugin>
    <groupId>org.owasp</groupId>
    <artifactId>dependency-check-maven</artifactId>
    <version>10.0.4</version>
    <configuration>
      <failBuildOnCVSS>7</failBuildOnCVSS>
      <format>HTML</format>
      <outputDirectory>${project.build.directory}/reports/dependency-check</outputDirectory>
    </configuration>
    <executions>
      <execution><phase>verify</phase><goals><goal>check</goal></goals></execution>
    </executions>
  </plugin>

  <!-- Pitest: mutation testing (run separately, slow) -->
  <plugin>
    <groupId>org.pitest</groupId>
    <artifactId>pitest-maven</artifactId>
    <version>1.16.3</version>
    <dependencies>
      <dependency>
        <groupId>org.pitest</groupId>
        <artifactId>pitest-junit5-plugin</artifactId>
        <version>1.2.1</version>
      </dependency>
    </dependencies>
    <configuration>
      <mutationThreshold>70</mutationThreshold>
      <coverageThreshold>80</coverageThreshold>
      <outputFormats><outputFormat>HTML</outputFormat><outputFormat>XML</outputFormat></outputFormats>
      <reportsDirectory>${project.build.directory}/reports/mutation</reportsDirectory>
    </configuration>
  </plugin>

</plugins></build>
```

### Makefile targets

```makefile
REPORTS := target/reports

.PHONY: quality security coverage mutation duplication ci-quality

quality:
	mvn verify -q

security:
	mvn spotbugs:check pmd:check checkstyle:check

coverage:
	mvn jacoco:report
	@echo "Coverage report: $(REPORTS)/coverage/index.html"

mutation:
	mvn org.pitest:pitest-maven:mutationCoverage
	@echo "Mutation report: $(REPORTS)/mutation/index.html"

duplication:
	mvn pmd:cpd-check

dep-check:
	mvn org.owasp:dependency-check-maven:check

semgrep:
	semgrep --config=auto --json --output=$(REPORTS)/semgrep.json src/main/java \
	  || semgrep --config=auto src/main/java

ci-quality: quality dep-check semgrep
```

---

## 5. Go

### Tool suite

| Tool | Category | Install |
|---|---|---|
| `golangci-lint` | Meta-linter (lint + complexity + style) | `go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest` |
| `gosec` | Security SAST | `go install github.com/securego/gosec/v2/cmd/gosec@latest` |
| `govulncheck` | Dependency CVE | `go install golang.org/x/vuln/cmd/govulncheck@latest` |
| `staticcheck` | Advanced static analysis | included in golangci-lint |
| `semgrep` | SAST | `pip install semgrep` |
| `deadcode` | Dead code detection | `go install golang.org/x/tools/cmd/deadcode@latest` |
| `go test -cover` | Coverage | built-in |
| `gocov` + `gocov-html` | Coverage HTML report | `go install github.com/axw/gocov/gocov@latest` |
| `jscpd` | Duplication | `npm install -g jscpd` |

### `.golangci.yml` — comprehensive config

```yaml
run:
  timeout: 5m
  go: "1.22"

linters:
  enable:
    # Correctness
    - errcheck
    - staticcheck
    - govet
    - ineffassign
    - unused
    # Complexity
    - gocyclo
    - gocognit
    - cyclop
    - funlen
    - maintidx
    # Style / smells
    - gosimple
    - godot
    - godox           # TODO/FIXME detection
    - gocritic
    - revive
    - nlreturn
    # Security
    - gosec
    - exhaustive      # exhaustive enum switches
    # Performance
    - bodyclose
    - noctx
    - sqlclosecheck

linters-settings:
  gocyclo:
    min-complexity: 10
  gocognit:
    min-complexity: 15
  cyclop:
    max-complexity: 10
  funlen:
    lines:      40
    statements: 20
  maintidx:
    under: 20          # maintainability index — fail below 20
  gocritic:
    enabled-tags: ["diagnostic", "style", "opinionated", "performance"]
  gosec:
    severity: medium   # report medium and above
    confidence: medium
  revive:
    rules:
      - name: cognitive-complexity
        arguments: [15]
      - name: function-length
        arguments: [40, 0]
      - name: max-public-structs
        arguments: [5]

issues:
  max-issues-per-linter: 0
  max-same-issues: 0
```

### Makefile targets

```makefile
REPORTS  := reports
COVERAGE := $(REPORTS)/coverage.out

.PHONY: lint format typecheck security coverage dead-code duplication quality ci-quality

lint:
	golangci-lint run ./...

format:
	gofmt -w ./...

format-check:
	@test -z "$$(gofmt -l .)" || (echo "Format errors:" && gofmt -l . && exit 1)

security:
	@mkdir -p $(REPORTS)
	gosec -fmt=json -out=$(REPORTS)/gosec.json ./... || gosec ./...
	govulncheck ./...
	semgrep --config=auto --json --output=$(REPORTS)/semgrep.json . || semgrep --config=auto .

coverage:
	@mkdir -p $(REPORTS)
	go test -race -covermode=atomic -coverprofile=$(COVERAGE) ./...
	go tool cover -html=$(COVERAGE) -o $(REPORTS)/coverage.html
	@go tool cover -func=$(COVERAGE) | grep total | awk \
	  '{if ($$3+0 < 80) {print "FAIL: coverage " $$3 " < 80%"; exit 1} else {print "OK: coverage " $$3}}'

dead-code:
	deadcode ./...

duplication:
	jscpd . --min-lines 5 --min-tokens 50 \
	       --ignore "**_test.go,**/vendor/**" \
	       --reporters html,json --output $(REPORTS)/duplication

quality: format-check lint security coverage dead-code duplication

ci-quality: format-check lint security coverage
	go test -race ./...
```

---

## 6. Cross-language Tools

### Semgrep (SAST for all languages)

Semgrep runs SAST rules against Python, TypeScript, Java, Go, Rust, and more using
community and custom rule sets. It outputs SARIF for GitHub Code Scanning.

```bash
# Install
pip install semgrep

# Run with community security rules
semgrep --config=p/default --config=p/owasp-top-ten --config=p/secrets .

# SARIF output for GitHub Code Scanning
semgrep --config=p/default --sarif --output=semgrep.sarif .

# CI one-liner (fails on findings)
semgrep --config=p/default --error .
```

`.semgrepignore`:
```
node_modules/
vendor/
target/
dist/
reports/
**_test.py
**/*.test.ts
**/*_test.go
```

### gitleaks (secrets detection)

```bash
# Install
brew install gitleaks    # or: go install github.com/gitleaks/gitleaks/v8@latest

# Scan entire repo history
gitleaks detect --source . --report-format json --report-path reports/gitleaks.json

# Scan only staged changes (pre-commit)
gitleaks protect --staged

# CI scan
gitleaks detect --source . --exit-code 1
```

`gitleaks.toml` — custom rules example:
```toml
[[rules]]
id = "internal-api-key"
description = "Internal API key pattern"
regex = '''(?i)(internal[-_]api[-_]key)\s*[:=]\s*['"]?[a-zA-Z0-9]{32,}['"]?'''
severity = "ERROR"
```

### jscpd (code duplication, all languages)

```bash
# Install
npm install -g jscpd

# Scan everything
jscpd . --min-lines 5 --min-tokens 50 --threshold 3 \
        --ignore "**/node_modules/**,**/vendor/**,**/target/**" \
        --reporters html,json,consoleFull --output reports/duplication
```

---

## 7. Reporting Without SonarQube

### Option A — GitHub Code Scanning (free for public repos)

Upload SARIF from any tool and view findings in the Security tab:

```yaml
# .github/workflows/quality.yml (excerpt)
- name: Upload Semgrep SARIF
  uses: github/codeql-action/upload-sarif@v3
  with:
    sarif_file: semgrep.sarif
    category: semgrep

- name: Upload ESLint SARIF
  uses: github/codeql-action/upload-sarif@v3
  with:
    sarif_file: eslint.sarif
    category: eslint
```

### Option B — SonarCloud (free for open source)

No server needed. Connect GitHub/GitLab repo, add a `sonar-project.properties`:

```properties
sonar.projectKey=org_repo
sonar.organization=org
sonar.sources=src
sonar.tests=tests
sonar.python.coverage.reportPaths=reports/coverage.xml
sonar.javascript.lcov.reportPaths=reports/coverage/lcov.info
```

Then in CI:
```bash
sonar-scanner -Dsonar.login=$SONAR_TOKEN
```

### Option C — Local HTML report aggregation

Each tool produces HTML. Collect in a `reports/` directory:
```
reports/
  coverage/index.html          # per-language coverage
  duplication/index.html       # jscpd
  bandit.json / gosec.json     # security (parse with jq)
  semgrep.sarif                # SAST
  dependency-check/index.html  # CVE (Java)
  mutation/index.html          # Pitest (Java)
```

Open `reports/coverage/index.html` in a browser for a local dashboard.

---

## 8. CI/CD Pipeline — GitHub Actions

### Reusable quality workflow

```yaml
# .github/workflows/quality.yml
name: Quality Gate

on:
  push:    { branches: [main, develop] }
  pull_request: {}

jobs:
  python-quality:
    if: contains(toJson(github.event.commits), '.py') || github.event_name == 'push'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with: { python-version: "3.11" }
      - run: pip install ruff mypy bandit pip-audit radon xenon pytest pytest-cov semgrep vulture
      - run: make ci-quality
      - name: Upload coverage
        uses: codecov/codecov-action@v4
        with: { files: reports/coverage/coverage.xml }
      - name: Upload Semgrep SARIF
        if: always()
        uses: github/codeql-action/upload-sarif@v3
        with: { sarif_file: reports/semgrep.sarif, category: python-semgrep }

  typescript-quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version: "20", cache: npm }
      - run: npm ci
      - run: npm run ci:quality
      - name: Upload coverage
        uses: codecov/codecov-action@v4
        with: { files: reports/coverage/lcov.info }

  rust-quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: dtolnay/rust-toolchain@stable
        with: { components: clippy, rustfmt }
      - uses: Swatinem/rust-cache@v2
      - run: cargo install cargo-audit cargo-deny cargo-llvm-cov
      - run: make ci-quality
      - name: Upload coverage
        uses: codecov/codecov-action@v4
        with: { files: reports/coverage/lcov.info }

  go-quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-go@v5
        with: { go-version: "1.22" }
      - run: |
          go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
          go install github.com/securego/gosec/v2/cmd/gosec@latest
          go install golang.org/x/vuln/cmd/govulncheck@latest
      - run: make ci-quality

  java-quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with: { java-version: "21", distribution: temurin }
      - uses: actions/cache@v4
        with:
          path: ~/.m2/repository
          key: maven-${{ hashFiles('**/pom.xml') }}
      - run: make ci-quality

  secrets-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }    # full history for gitleaks
      - uses: gitleaks/gitleaks-action@v2
        env: { GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }} }
```

### Quality gate — fail PR on threshold breach

```yaml
  quality-gate:
    needs: [python-quality, typescript-quality, rust-quality, go-quality, java-quality, secrets-scan]
    runs-on: ubuntu-latest
    steps:
      - name: All checks passed
        run: echo "Quality gate passed"
```

---

## 9. Pre-commit Hooks

Extend the base `pre-commit-config.yaml` from `rules/tooling.md` with quality hooks:

```yaml
repos:
  # --- existing hooks from rules/tooling.md ---

  # Secrets
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.18.2
    hooks:
      - id: gitleaks

  # Python complexity gate
  - repo: local
    hooks:
      - id: python-complexity
        name: Python complexity check
        entry: xenon --max-absolute B --max-modules A --max-average A
        language: python
        types: [python]
        pass_filenames: false

      - id: python-dead-code
        name: Python dead code (changed files)
        entry: vulture
        language: python
        types: [python]

      - id: bandit-security
        name: Bandit security lint
        entry: bandit -ll -r
        language: python
        types: [python]

  # TypeScript / JS
  - repo: local
    hooks:
      - id: eslint-security
        name: ESLint security rules
        entry: npx eslint --ext .ts,.tsx,.js,.jsx --max-warnings 0
        language: node
        types_or: [ts, tsx, javascript]
        pass_filenames: false

      - id: npm-audit
        name: npm audit
        entry: npm audit --audit-level=moderate
        language: node
        pass_filenames: false

  # Rust
  - repo: local
    hooks:
      - id: cargo-deny
        name: cargo deny check
        entry: cargo deny check
        language: rust
        pass_filenames: false

  # Go
  - repo: local
    hooks:
      - id: gosec-staged
        name: gosec security (staged files)
        entry: gosec
        language: golang
        types: [go]

      - id: govulncheck
        name: govulncheck
        entry: govulncheck ./...
        language: golang
        pass_filenames: false

  # Cross-language: duplication guard on large additions
  - repo: local
    hooks:
      - id: jscpd-check
        name: Code duplication check
        entry: jscpd . --min-lines 10 --min-tokens 100 --threshold 3
        language: node
        pass_filenames: false
        stages: [push]           # only on push, not every commit
```

---

## 10. Integration with Agent Rules

The agent rules in `rules/` reference these tools. When an agent generates code:

1. **Before returning code**, mentally simulate running the quality checks in `rules/code-quality.md` and `rules/security.md`.

2. **Generated Makefiles** must include a `quality` target that chains: `lint → typecheck → complexity → security → coverage`.

3. **New projects**: generate a `.pre-commit-config.yaml` based on `rules/tooling.md` extended with the hooks in this file's §9.

4. **CI/CD**: when asked to set up a pipeline, use the GitHub Actions template in §8, selecting only the job blocks relevant to the detected languages.

5. **Complexity violations**: if you produce a function that would exceed CC=10, refactor it — do not comment it out or add a lint-ignore directive.

6. **Security findings**: never suppress a semgrep or bandit finding with an inline `# nosec` / `// nosemgrep` annotation unless you include a comment explaining why it is a false positive.

### Makefile conventions for multi-language repos

For polyglot repositories, create a root `Makefile` that delegates:

```makefile
.PHONY: quality ci-quality clean

quality:
	$(MAKE) -C backend quality       # Python / Java / Go / Rust
	$(MAKE) -C frontend quality      # TypeScript
	gitleaks detect --source . --exit-code 1
	jscpd . --min-lines 5 --min-tokens 50 --threshold 3 --reporters html --output reports/duplication

ci-quality:
	$(MAKE) -C backend ci-quality
	$(MAKE) -C frontend ci:quality
	gitleaks detect --source . --exit-code 1

clean:
	find . -name reports -type d -exec rm -rf {} + 2>/dev/null || true
```
