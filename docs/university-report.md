# End-to-End DevOps Project — University Report

**Repository:** `https://github.com/Med-Daoud/Devops-Project`  
**Stack:** Spring Boot 3.3 (Java 21, Maven), Docker, GitHub Actions, Prometheus, Grafana, OpenTelemetry/Jaeger, SpotBugs + FindSecBugs, OWASP ZAP, Trivy, Kubernetes

## 1. Project Architecture
This project delivers a production-style **Task Management REST API** designed to demonstrate the complete DevOps lifecycle without unnecessary domain complexity. Core backend logic is organized into five concise Java classes in `src/main/java/com/devops/taskapi/` (~136 non-blank lines), while containerization, CI/CD, security policies, observability configurations, and Kubernetes manifests are cleanly separated in dedicated top-level directories. Configuration follows 12-Factor principles via environment variables, ensuring consistency across local execution, Docker Compose, and Kubernetes.

## 2. Backend Functionality
The REST API exposes all required endpoints:
- `GET /health` (plus `/health/liveness` and `/health/readiness` probes via Spring Boot Actuator)
- `GET /tasks`, `GET /tasks/{id}`, `POST /tasks`, `PUT /tasks/{id}`, `DELETE /tasks/{id}`
- `GET /metrics` (Prometheus exposition format mapped cleanly from Actuator/Micrometer)

Inputs are validated with Jakarta Bean Validation (`@NotBlank`, `@Size`, `@Pattern`), thread-safe state uses `ConcurrentHashMap` and `AtomicLong`, and `ApiExceptionHandler` returns structured JSON errors (`400`, `404`, `500`) without exposing internal stack traces.

## 3. GitHub Workflow & Branching Strategy
Work is organized around a GitFlow-style model with `main` (production-ready), `develop` (integration), and dedicated feature branches (`feature/backend-api`, `feature/unit-tests`, `feature/docker`, `feature/observability`, `feature/security`, `feature/kubernetes`, `feature/cicd`, `docs/project-documentation`). Conventional Commits, issue templates, PR templates (including a classmate peer-review checklist), and labels enforce traceability without fabricating peer reviews.

## 4. CI/CD Implementation
Two GitHub Actions workflows automate verification and delivery:
- **`ci-cd.yml`** checks out code, configures Java 21 with Maven caching, enforces Checkstyle quality rules, executes JUnit 5/MockMvc tests with JaCoCo coverage (`>= 80%`), runs SpotBugs + FindSecBugs SAST, builds the Docker image, scans it with Trivy, publishes tagged images to GHCR via `GITHUB_TOKEN`, and conditionally deploys to Kubernetes when cluster secrets are configured.
- **`dast.yml`** starts the built container, seeds a task, runs an OWASP ZAP baseline scan, and uploads HTML/JSON reports as artifacts.

## 5. Docker Containerization
A multi-stage `Dockerfile` compiles the JAR with `maven:3.9.9-eclipse-temurin-21-alpine` and runs it inside `eclipse-temurin:21-jre-alpine` as non-root UID `10001` with a built-in `/health` healthcheck. `docker-compose.yml` orchestrates `task-api` (read-only rootfs, dropped capabilities, `/tmp` tmpfs), Prometheus, Grafana, and Jaeger with a single `docker compose up --build` command.

## 6. Observability: Metrics, Logs & Tracing
- **Metrics:** Micrometer exports HTTP request counts, status codes, sums, and latency histogram buckets at `/metrics`, scraped by Prometheus every 10 seconds.
- **Logs:** Logback with `logstash-logback-encoder` emits structured JSON logs containing timestamps, severity, `request_id`, HTTP method, URI, status, `duration_ms`, and trace identifiers.
- **Tracing:** Micrometer Tracing with the OpenTelemetry bridge exports OTLP spans to Jaeger (`:4318`, UI on `:16686`).
- **Dashboards:** Grafana automatically provisions the Prometheus datasource and a 6-panel dashboard tracking total requests, RPS, error rate, average latency, p50/p95/p99 duration, and status breakdown.

## 7. Security: SAST, DAST & Container Hardening
Because the project uses Spring Boot rather than Python, **SpotBugs + Find Security Bugs** provides Java SAST (equivalent to Bandit), complemented by **Checkstyle**, **OWASP ZAP Baseline** (DAST), and **Trivy** (container vulnerability scanning failing on fixable `CRITICAL` CVEs). Additional defenses include CRLF/header-injection sanitization of `X-Request-Id` and URIs, non-root execution, read-only filesystems, and placeholder-only secret manifests.

## 8. Kubernetes Deployment
Manifests in `k8s/` define a dedicated `task-api` namespace, ConfigMap, Secret template, 2-replica Deployment with rolling updates, readiness/liveness probes, CPU/memory requests and limits, hardened `securityContext`, `ClusterIP` Service, and NGINX Ingress — compatible with both Minikube and Kind.

## 9. Challenges & Lessons Learned
1. **Stack alignment:** Adapting Python-oriented assignment tooling (`Pydantic`, `Pytest`, `Bandit`) cleanly to Java equivalents (`jakarta.validation`, JUnit 5/JaCoCo, SpotBugs + FindSecBugs) reinforced that DevOps *concepts* transfer across ecosystems while *tools* must match the runtime.
2. **Spring Boot 3.3 OTLP configuration:** Leaving `management.otlp.tracing.endpoint` unset locally prevents noisy export failures when Jaeger is not running, while Compose enables it declaratively via environment variables.
3. **Security hygiene early:** Designing `RequestLoggingFilter` to sanitize `X-Request-Id` and log fields upfront prevents CRLF/HTTP response-splitting findings during SAST.
4. **Honest verification:** Separating implemented artifacts from executed runtime evidence (CI runs, ZAP/Trivy reports, live Grafana/Jaeger screenshots) ensures reproducible, trustworthy engineering reporting.
