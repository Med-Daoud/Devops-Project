# Architecture Overview

## Design Goals
1. **Minimal, readable core API:** All Java application code resides in `src/main/java/com/devops/taskapi/` (~136 non-blank lines across 5 classes).
2. **Separation of concerns:** Infrastructure, CI/CD, security policies, observability configs, and Kubernetes manifests live in dedicated directories outside `src/`.
3. **12-Factor parity:** Local, Docker Compose, and Kubernetes environments run the same JAR/image configured solely through environment variables.
4. **Secure by default:** Non-root UID `10001`, read-only root filesystem, dropped Linux capabilities, no stack-trace leakage, sanitized request IDs/logs, and zero hardcoded secrets.

## Backend Components
| File | Responsibility |
| --- | --- |
| `TaskApiApplication.java` | Spring Boot entry point |
| `Task.java` | Immutable `Task` and validated `Task.Request` records (`@NotBlank`, `@Size`, `@Pattern`) |
| `TaskController.java` | Thread-safe in-memory CRUD REST controller (`ConcurrentHashMap`, `AtomicLong`) |
| `ApiExceptionHandler.java` | Global `@RestControllerAdvice` returning consistent JSON errors (`400`, `404`, `500`) |
| `RequestLoggingFilter.java` | `OncePerRequestFilter` validating `X-Request-Id`, sanitizing CRLF, logging request/response with latency |

Health (`/health`, `/health/liveness`, `/health/readiness`) and Prometheus metrics (`/metrics`) are served natively by Spring Boot Actuator + Micrometer (`src/main/resources/application.yml`), avoiding boilerplate code.

## Data Flow & Observability
```mermaid
sequenceDiagram
    participant C as Client
    participant F as RequestLoggingFilter
    participant T as TaskController
    participant M as Micrometer / OTel
    participant J as Jaeger (:4318)
    participant P as Prometheus (:9090)

    C->>F: POST /tasks (optional X-Request-Id)
    F->>F: Validate/generate request_id, log incoming JSON
    F->>T: Dispatch request
    T->>T: Jakarta Validation + ConcurrentHashMap store
    T-->>F: 201 Created + Location header
    F->>M: Record HTTP duration, status, trace span
    M-->>J: Export OTLP span (when enabled)
    P->>M: Scrape GET /metrics (every 10s)
    F-->>C: JSON response + X-Request-Id
```

## Trade-offs & Future Improvements
- **In-memory storage** keeps the project self-contained and easy to demo; in production with multiple Kubernetes replicas, state is per-pod until replaced with PostgreSQL + Flyway/Liquibase.
- **No authentication layer** is enabled so Swagger/curl/ZAP baseline scans work smoothly; add OAuth2/JWT (`spring-boot-starter-oauth2-resource-server`) for multi-tenant production use.
