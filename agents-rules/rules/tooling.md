# Tooling — Pre-commit Hooks and CI Setup

## Python / polyglot — `.pre-commit-config.yaml`

```yaml
repos:
  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.4.0
    hooks:
      - id: ruff
        args: [--fix]
      - id: ruff-format
  - repo: https://github.com/pre-commit/mirrors-mypy
    rev: v1.9.0
    hooks:
      - id: mypy
        args: [--strict]
        additional_dependencies: [types-requests, types-PyYAML]
  - repo: https://github.com/PyCQA/bandit
    rev: 1.7.8
    hooks:
      - id: bandit
        args: [-ll, -r, src/]
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.18.2
    hooks:
      - id: gitleaks
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.6.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-toml
      - id: check-json
      - id: check-merge-conflict
      - id: detect-private-key
      - id: no-commit-to-branch
        args: [--branch, main, --branch, master]
```

Run `pip install pre-commit && pre-commit install` after adding this file.

## Node.js / TypeScript — husky + lint-staged

```json
{
  "scripts": {
    "lint": "eslint . --ext .ts,.tsx,.js,.jsx",
    "typecheck": "tsc --noEmit",
    "test": "jest --coverage --passWithNoTests",
    "audit": "npm audit --audit-level=moderate"
  },
  "lint-staged": {
    "*.{ts,tsx,js,jsx}": ["eslint --fix", "prettier --write"],
    "*.{json,yaml,yml,md}": ["prettier --write"]
  }
}
```

```sh
npm install --save-dev husky lint-staged
npx husky init
echo "npx lint-staged && npm run typecheck && npm test" > .husky/pre-commit
```

## Rust — `.git/hooks/pre-commit`

```sh
#!/bin/sh
set -e
cargo fmt --check
cargo clippy -- -D warnings
cargo test
cargo audit
```

## Go — shell hook or `pre-commit-golang`

```sh
#!/bin/sh
set -e
gofmt -l . | grep . && exit 1 || true
golangci-lint run && gosec ./...
go test -coverprofile=coverage.out ./...
go tool cover -func=coverage.out | grep total | awk '{if ($3+0 < 80) {print "Coverage below 80%"; exit 1}}'
```

## Java — Maven `verify` phase

```xml
<build><plugins>
  <plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-checkstyle-plugin</artifactId>
    <configuration><failsOnError>true</failsOnError></configuration>
    <executions><execution><phase>verify</phase><goals><goal>check</goal></goals></execution></executions>
  </plugin>
  <plugin>
    <groupId>com.github.spotbugs</groupId>
    <artifactId>spotbugs-maven-plugin</artifactId>
    <configuration><failOnError>true</failOnError><plugins>
      <plugin><groupId>com.h3xstream.findsecbugs</groupId><artifactId>findsecbugs-plugin</artifactId></plugin>
    </plugins></configuration>
    <executions><execution><phase>verify</phase><goals><goal>check</goal></goals></execution></executions>
  </plugin>
</plugins></build>
```

Run `mvn verify -q` as the pre-commit gate.

## Threshold reference

| Language | Lint | Format | Types | Security scan | Coverage |
|---|---|---|---|---|---|
| Python | ruff: 0 errors | ruff-format | mypy --strict: 0 | bandit -ll: 0 med/high | ≥ 80% line / 70% branch |
| TypeScript | eslint: 0 | prettier | tsc --noEmit: 0 | eslint-plugin-security | ≥ 80% / 70% |
| Rust | clippy -D warnings: 0 | cargo fmt | type system | cargo audit: 0 | ≥ 80% |
| Java | checkstyle: 0 | google-java-format | — | spotbugs+findsec: 0 high | ≥ 80% / 70% |
| Go | golangci-lint: 0 | gofmt | go vet | gosec: 0 high | ≥ 80% |

All languages: `gitleaks` — 0 secrets. Dependency CVEs — fail on CVSS ≥ 7.0.
