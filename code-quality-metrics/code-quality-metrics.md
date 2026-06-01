# Code Quality Metrics — Tooling & Integration Guide

Date: 2026-06-01
Status: Draft
Scope: Python + TypeScript codebases (EM, IH, Canvas Web, Canvas VS)

---

## 1. Metrics Categories

| Category | What it catches | SonarQube equivalent section |
|---|---|---|
| **Cyclomatic / cognitive complexity** | Functions that are hard to test and maintain | Complexity |
| **Method length** | Functions exceeding a line-count budget; inspired by Sun Coding Conventions (≤ 30 lines) and rules in tools like Checkmarx, PMD, and SonarQube | Code Smells / Maintainability |
| **Parameter count** | Methods with too many arguments (Sun convention: ≤ 5) — sign of missing abstraction | Code Smells |
| **Duplicate code** | Copy-pasted blocks that should be abstracted | Duplications |
| **Security vulnerabilities** | Injections, insecure deps, hardcoded secrets | Security / Vulnerabilities |
| **Test coverage** | Lines, branches, and functions exercised by tests | Coverage |
| **Linting / style** | Stylistic and correctness issues (type errors, unused vars) | Code Smells / Reliability |

---

## 2. Toolchain

### 2.1 Language-agnostic

These tools run across the full workspace regardless of language. Run them once at the monorepo root rather than per-service.

| Tool | Category | Notes |
|---|---|---|
| `semgrep` | Security + custom rules | OWASP-aligned SAST; single scan covers Python and TypeScript; supports custom rules for method-length, disallowed patterns, and org-specific policies |
| `jscpd` | Duplication | Clone detection across all languages in one pass; outputs JSON/HTML; use `--threshold 5` to gate on > 5% duplication |
| `gitleaks` | Secret scanning | Detects hardcoded secrets, API keys, and tokens across all file types and git history — catches what `bandit`/`semgrep` miss in non-source files |
| `snyk` | Dependency CVEs (unified) | Single scan across `requirements.txt` and `package.json`; use `pip-audit` / `npm audit` as zero-config per-language alternatives |

### 2.2 Python

| Tool | Category | Notes |
|---|---|---|
| `radon` | Complexity + method size | Cyclomatic (CC), maintainability index (MI), and raw line-count per function — `radon raw -s` surfaces longest functions |
| `xenon` | Complexity gate | Fails CI if CC exceeds a configured threshold; use as a hard pass/fail gate |
| `flake8` + `flake8-functions` | Linting + method length | `flake8` for style; the `flake8-functions` plugin adds `--max-function-length` (Sun convention: 30 lines) and `--max-function-complexity` |
| `pylint` | Linting + parameter count | `--max-statements` limits function body length; `--max-args` limits parameter count (Sun: ≤ 5) |
| `mypy` | Static types | Catches type errors without running the code |
| `vulture` | Dead code | Finds unused functions, classes, and variables |
| `bandit` | Security (Python-level) | OWASP-aligned; flags injections, `pickle` use, hardcoded secrets — language-level complement to Semgrep |
| `pip-audit` | Dependency CVEs | Python-specific; checks installed packages against known vulnerability databases |
| `pytest-cov` + `coverage.py` | Test coverage | Produces line + branch coverage; exports Cobertura XML for CI |

### 2.3 TypeScript / JavaScript

| Tool | Category | Notes |
|---|---|---|
| `eslint` + `@typescript-eslint` | Linting + complexity + method length | `complexity` rule: cyclomatic limit per function; `max-lines-per-function` rule: method length gate (Sun convention: 30 lines, skip blank lines + comments); `max-params` rule: parameter count |
| `typescript` (`tsc --noEmit`) | Type checking | Catches type errors without emitting output |
| `npm audit` | Dependency CVEs (TS-specific) | Zero-config; use `snyk` (§2.1) for a unified cross-language report |
| `jest --coverage` (or `vitest --coverage`) | Test coverage | Produces LCOV and Cobertura XML |

---

## 3. Recommended Thresholds

These are starting points — calibrate against actual baseline numbers from the first run.

| Metric | Gate threshold | Warning threshold | Origin |
|---|---|---|---|
| Cyclomatic complexity (per function) | ≤ 10 (fail if > 15) | > 10 | SonarQube / McCabe |
| Cognitive complexity (per function) | ≤ 15 (fail if > 25) | > 15 | SonarQube |
| **Method length** (lines, excl. blank + comments) | ≤ 30 (fail if > 50) | > 30 | Sun Coding Conventions, Checkmarx, PMD |
| **Parameter count** (per method) | ≤ 5 (fail if > 7) | > 5 | Sun Coding Conventions, PMD ExcessiveParameterList |
| Code duplication | < 5% of total lines | 3–5% | SonarQube |
| Test line coverage | ≥ 70% (fail below) | 70–80% | — |
| Test branch coverage | ≥ 60% | 60–70% | — |
| Bandit / Semgrep HIGH findings | 0 (fail on any) | — | OWASP |
| Bandit / Semgrep MEDIUM findings | ≤ 5 cumulative | > 5 | OWASP |
| Known CVEs (CRITICAL / HIGH) | 0 (fail on any) | — | NVD / OSV |

---

## 4. Running Locally

### 4.1 Python — one-shot quality check

```bash
# Install tools (add to dev-requirements.txt)
pip install radon xenon pylint flake8 flake8-functions mypy vulture bandit pip-audit pytest pytest-cov

# Complexity (A=1–5, B=6–10, C=11–15, D/E/F=worse)
radon cc src/ -a -s

# Fail if any function exceeds CC grade B (score 6)
xenon --max-absolute B --max-modules A --max-average A src/

# Maintainability index
radon mi src/ -s

# Method length — flag functions exceeding 30 lines (Sun convention)
# flake8-functions adds CFQ001 (function length) and CFQ002 (parameter count)
flake8 src/ --max-function-length 30

# Method length — alternative: radon raw shows LOC per function; sort to find offenders
radon raw src/ -s

# Parameter count — via pylint (--max-args default is 5)
pylint src/ --max-args=5 --max-statements=30 --disable=all --enable=too-many-arguments,too-many-statements

# Dead code
vulture src/

# Security scan (exit non-zero on HIGH or MEDIUM)
bandit -r src/ -ll

# Dependency CVE check
pip-audit

# Linting
flake8 src/
mypy src/ --ignore-missing-imports

# Test coverage (outputs coverage.xml in Cobertura format for CI)
pytest --cov=src --cov-report=xml --cov-report=term-missing
```

### 4.2 TypeScript — one-shot quality check

```bash
# Type check
npx tsc --noEmit

# Lint — complexity + method length + parameter count in one pass
# max-lines-per-function skips blank lines and comments to match Sun-convention intent
npx eslint "src/**/*.{ts,tsx}" \
  --rule '{"complexity": ["error", 10]}' \
  --rule '{"max-lines-per-function": ["error", {"max": 30, "skipBlankLines": true, "skipComments": true}]}' \
  --rule '{"max-params": ["error", 5]}'

# Tests with coverage
npx jest --coverage          # or: npx vitest run --coverage

# Dependency audit
npm audit --audit-level=high
```

### 4.3 Language-agnostic tools (run from workspace root)

```bash
# Install semgrep
pip install semgrep

# Security scan — OWASP Top 10 across Python + TypeScript
semgrep scan --config=p/owasp-top-ten --config=p/python --config=p/typescript .

# Duplicate code — all languages, fail if > 5% duplication
npx jscpd . --min-tokens 50 --threshold 5 --reporters "console,json" --output ./jscpd-report

# Secret scanning — across all file types and git history
brew install gitleaks          # or: https://github.com/gitleaks/gitleaks/releases
gitleaks detect --source . --verbose
```

---

## 5. CI Pipeline Integration

The examples below target **GitHub Actions**. Adapt `steps` for Azure DevOps (`- task: ...`) or GitLab CI (`script:` blocks).

### 5.1 Python quality job

```yaml
# .github/workflows/code-quality.yml
name: Code Quality

on: [push, pull_request]

jobs:
  python-quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-python@v5
        with:
          python-version: "3.11"

      - name: Install dependencies
        run: pip install -r requirements.txt -r dev-requirements.txt

      - name: Complexity gate
        run: xenon --max-absolute B --max-modules A --max-average A src/

      - name: Security scan
        run: bandit -r src/ -ll --exit-zero  # remove --exit-zero to fail on findings

      - name: Dependency CVE check
        run: pip-audit --strict

      - name: Lint
        run: flake8 src/ && mypy src/ --ignore-missing-imports

      - name: Test coverage
        run: pytest --cov=src --cov-report=xml --cov-fail-under=70

      - name: Upload coverage report
        uses: actions/upload-artifact@v4
        with:
          name: coverage-xml
          path: coverage.xml
```

### 5.2 TypeScript quality job

```yaml
  typescript-quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: "20"

      - name: Install dependencies
        run: npm ci

      - name: Type check
        run: npx tsc --noEmit

      - name: Lint
        run: npx eslint "src/**/*.{ts,tsx}"

      - name: Dependency audit
        run: npm audit --audit-level=high

      - name: Test coverage
        run: npx jest --coverage --coverageThreshold='{"global":{"lines":70,"branches":60}}'
```

### 5.3 Shared Semgrep job

```yaml
  semgrep:
    runs-on: ubuntu-latest
    container:
      image: semgrep/semgrep
    steps:
      - uses: actions/checkout@v4
      - name: Semgrep SAST
        run: semgrep scan --config=p/owasp-top-ten --error .
```

### 5.4 Language-agnostic quality job

```yaml
  agnostic-quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0  # gitleaks needs full history

      - uses: actions/setup-node@v4
        with:
          node-version: "20"

      - name: Duplicate code
        run: npx jscpd . --min-tokens 50 --threshold 5 --reporters "console"
        # --threshold 5 means fail if duplication > 5%

      - name: Secret scanning
        uses: gitleaks/gitleaks-action@v2
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

---

## 6. Coverage Report Format (Cobertura)

Both `coverage.py` (Python) and Jest/Vitest (TypeScript) can emit **Cobertura XML**:

- **Python**: `pytest --cov=src --cov-report=xml` → `coverage.xml`
- **TypeScript Jest**: add to `jest.config.js`:
  ```js
  coverageReporters: ["cobertura", "lcov", "text"]
  ```
- **TypeScript Vitest**: add to `vite.config.ts`:
  ```ts
  test: { coverage: { reporter: ["cobertura", "lcov", "text"] } }
  ```

The XML can be consumed by:
- Azure DevOps `PublishCodeCoverageResults` task
- GitHub Actions artifacts or the `codecov` action
- Any SonarQube-compatible server if one is added later

---

## 7. Interpreting Results Without SonarQube

Since SonarQube is not required, use this mapping to get an equivalent view locally:

| SonarQube report section | Local equivalent |
|---|---|
| Overall Quality Gate | `xenon` exit code (complexity) + `pytest --cov-fail-under` + `bandit` exit code |
| Coverage dashboard | Open `htmlcov/index.html` (from `--cov-report=html`) in browser |
| Security Hotspots | `bandit` HTML report (`-f html -o bandit-report.html`) + `semgrep` output |
| Secrets / Leaks | `gitleaks detect --source . --verbose` |
| Duplications | `jscpd` JSON report in `./jscpd-report/` |
| Long Method (Checkmarx / PMD) | `flake8 --max-function-length 30` (Python); ESLint `max-lines-per-function` (TS) |
| Too Many Parameters | `pylint --max-args=5` (Python); ESLint `max-params` (TS) |
| Issues (code smells) | `flake8` + `pylint` terminal output |
| CVE / Dependencies | `pip-audit` (Python) + `npm audit` (TS) + `snyk` (unified) |

---

## 8. Suggested `dev-requirements.txt` additions (Python)

```
radon>=6.0
xenon>=0.9
bandit>=1.8
pip-audit>=2.7
vulture>=2.11
flake8>=7.0
flake8-functions>=0.0.8
mypy>=1.10
pylint>=3.2
pytest>=8.0
pytest-cov>=5.0
coverage[toml]>=7.5
semgrep>=1.75
```

---

## 9. Open Items

- [ ] Agree on per-repo coverage baseline (run once, record actuals, set thresholds)
- [ ] Decide whether Semgrep runs in blocking mode (`--error`) or advisory mode in CI
- [ ] Confirm Jest vs Vitest for Canvas Web / Canvas VS coverage reporters
- [ ] Evaluate whether `pylint` duplicate-code detection is sufficient or `jscpd` is needed for cross-language deduplication
- [ ] Consider adding `pre-commit` hooks for fast local feedback before push
