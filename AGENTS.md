# JavaDay 2026 Workshop Demo

Spring Boot 3.3.5 · Java 21 · Thymeleaf · Spring Security.

## Commands

- Run app: `./mvnw spring-boot:run` (macOS/Linux) or `.\mvnw.cmd spring-boot:run` (Windows).
- Default URL: `http://localhost:8080`.
- Default credentials: `admin` / `password123`.

## Constraints

- Never modify files under `src/main/resources/templates/` or `src/main/java/com/backendguru/workshop/`. The current behavior is required by the workshop exercises.
- Never modify `pom.xml`, `opencode.json`, or `AGENTS.md` unless the task explicitly asks for it.
- During test-writing tasks, do not propose or apply fixes to the app — only write tests that describe the observed behavior.

## Style (only when the task calls for Java or template edits)

- Constructor injection only (no `@Autowired` on fields).
- Inline `<style>` inside Thymeleaf templates is acceptable.

## Output

- Report verdicts, not process retrospectives.
- Do not describe which tools you called or how many iterations you made.
