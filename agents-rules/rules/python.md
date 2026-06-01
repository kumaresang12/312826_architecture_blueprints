# Python — language-specific rules

## Toolchain (must pass before code is returned)

```bash
ruff check . --fix                    # lint + auto-fix
ruff format --check .                 # format check
mypy --strict src/                    # type checking — zero errors
bandit -ll -r src/                    # security lint — zero medium/high
pip-audit                             # CVE scan — zero CVSS ≥ 7.0
pytest --cov --cov-fail-under=80      # tests + coverage gate
```

Reference `pyproject.toml` configuration:
```toml
[tool.ruff]
line-length = 100
target-version = "py311"
select = ["E", "F", "I", "N", "UP", "S", "B", "A", "C4", "T20", "RUF"]

[tool.ruff.lint.per-file-ignores]
"tests/**" = ["S101"]   # allow assert in tests

[tool.mypy]
strict = true
python_version = "3.11"

[tool.pytest.ini_options]
addopts = "--cov=src --cov-report=term-missing --cov-fail-under=80"
```

## Python-specific coding rules

- Use `pydantic` (v2) for all input validation at API / service boundaries.
- Never use bare `except:` or `except Exception:` without re-raising or logging with context.
- Never use `assert` for security-critical or production checks — it is disabled by `-O`.
- Use `pathlib.Path` instead of `os.path` for all file system operations.
- All `async def` functions must use `await` for I/O. Use `asyncio.to_thread` for blocking calls.
- `dataclasses` or `pydantic` models for data transfer objects — no raw dicts across layer boundaries.
- Type-annotate all function signatures. `mypy --strict` must pass with zero errors.
- Dependency injection: pass dependencies as function parameters or constructor arguments.
  Never import a singleton and call it directly inside a business-logic function.

## Testing (pytest)

- Test file: `tests/unit/test_<module>.py`, `tests/integration/test_<module>.py`.
- Mark integration tests: `@pytest.mark.integration` so they can be excluded from fast runs.
- Use `pytest.fixture` with `scope="function"` by default. Use `scope="session"` only for
  expensive shared resources (e.g. a started Docker container).
- Use `unittest.mock.patch` or `pytest-mock` `mocker` to mock external I/O.
- Never import from `__main__` in tests. Test the module directly.
