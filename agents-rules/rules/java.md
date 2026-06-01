# Java — language-specific rules

## Toolchain (must pass before code is returned)

```bash
mvn verify -q    # or: gradle check
# Runs in order: checkstyle → spotbugs + find-sec-bugs → jacoco → owasp-dependency-check
```

Coverage gate (JaCoCo — add to `pom.xml`):
```xml
<configuration><rules><rule><limits>
  <limit><counter>LINE</counter><minimum>0.80</minimum></limit>
  <limit><counter>BRANCH</counter><minimum>0.70</minimum></limit>
</limits></rule></rules></configuration>
```

## Java-specific coding rules

- Use JUnit 5 (`@Test`, `@BeforeEach`, `@ExtendWith`). Do not mix JUnit 4 and JUnit 5.
- Prefer `AssertJ` fluent assertions over plain `assertEquals`.
- All service classes must have a corresponding interface. Inject the interface, not the
  concrete class — this enables mocking and supports future extension.
- Use Bean Validation (`@NotNull`, `@Size`, `@Pattern`, etc.) on all request/DTO classes.
  Validate at the controller layer with `@Valid`.
- Never use `System.out.println` or `e.printStackTrace()`. Use `slf4j` (`LoggerFactory.getLogger`).
- Avoid checked exceptions in domain/service layers. Wrap in unchecked `RuntimeException`
  subtypes with meaningful names.
- `Optional<T>` for return values that may be absent. Never return `null` from a public method.
- Use `record` (Java 16+) for immutable data carriers instead of manual POJOs with
  getters/setters.
- Dependency injection: use Spring or CDI constructor injection. Never use field injection
  (`@Autowired` on a field) — it makes testing harder and hides dependencies.

## Testing

- Test class: `<ClassUnderTest>Test.java` in the same package under `src/test/java`.
- `@ExtendWith(MockitoExtension.class)` for unit tests. `@SpringBootTest` only for
  integration tests that need the full context.
- Use `Testcontainers` for integration tests that need a real database or broker.
  Annotate with `@Testcontainers` and `@Container`.
- SpotBugs + `find-sec-bugs` must show zero high-confidence bugs. Run as part of `mvn verify`.
