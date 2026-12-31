# 10-Minute Presentation Outline (+ Q&A)

## Slide 1 — Title & Project Goal (0:30)
- Task Management REST API: End-to-End DevOps Pipeline
- Goal: Demonstrate a reproducible, secure, observable Spring Boot microservice from commit to Kubernetes.

## Slide 2 — Architecture & Tech Stack (1:00)
- Show Mermaid diagram from `README.md`.
- Core stack: Spring Boot 3.3 / Java 21, Docker Compose, GitHub Actions, Prometheus, Grafana, OpenTelemetry + Jaeger, SpotBugs + FindSecBugs, OWASP ZAP, Trivy, Kubernetes.
- Mention adaptation from Python tools (`Pydantic`, `Pytest`, `Bandit`) to Java equivalents.

## Slide 3 — Minimal REST API & Code Quality (1:00)
- 5 concise classes (~136 lines of code), full CRUD + `/health` + `/metrics`.
- Jakarta Validation, structured JSON error responses, thread-safe store.
- Live quick check: `POST /tasks` → `GET /tasks` → `PUT` → `DELETE`.

## Slide 4 — GitHub Workflow & Branching (0:45)
- `main` / `develop` / `feature/*` / `docs/*` branches.
- Conventional Commits, Issues with acceptance criteria, PR template with peer-review guide.

## Slide 5 — CI/CD Pipeline (1:30)
- Walk through `ci-cd.yml`: Checkstyle → JUnit 5 + JaCoCo (`>= 80%`) → SpotBugs + FindSecBugs → Docker Build → Trivy Scan → GHCR Push → Optional K8s Deploy.
- Highlight `dast.yml` running OWASP ZAP against the live container.
- Note zero hardcoded secrets (`GITHUB_TOKEN`, `KUBECONFIG_B64`).

## Slide 6 — Containerization & Security Hardening (1:15)
- Multi-stage Alpine Dockerfile, non-root UID `10001`, read-only rootfs, dropped capabilities.
- SAST (SpotBugs/FindSecBugs), DAST (OWASP ZAP), Container (Trivy) + CRLF sanitization in `RequestLoggingFilter`.

## Slide 7 — Observability Demo (2:00)
- Show `docker compose up --build -d`.
- **Metrics:** `/metrics` & Prometheus target UP.
- **Dashboard:** Grafana 6-panel dashboard (Total requests, RPS, error rate, avg latency, p50/p95/p99, status breakdown).
- **Logs:** JSON log line with `request_id`, `status`, `duration_ms`.
- **Traces:** Jaeger UI trace for a `POST /tasks` call.

## Slide 8 — Kubernetes Deployment (1:15)
- Show `k8s/` manifests: namespace, configmap, secret template, deployment (2 replicas, probes, limits, non-root), service, ingress.
- Show `kubectl -n task-api get pods,svc` and scaling command.

## Slide 9 — Challenges, Lessons Learned & Conclusion (0:45)
- Tooling parity across languages, OTel config in Spring Boot 3.3, proactive security hardening, reproducible evidence.
- Open the floor for Q&A.

## Anticipated Q&A Prep
- **Why SpotBugs + FindSecBugs instead of Bandit?** Bandit only supports Python; FindSecBugs analyzes JVM bytecode for OWASP issues (injection, XSS, CRLF, weak crypto).
- **Why in-memory storage?** Keeps the API under 150 lines and self-contained for DevOps demos; swap in PostgreSQL + Flyway for persistent multi-replica production state.
- **Why `readOnlyRootFilesystem: true` with `/tmp` mount?** Prevents runtime file tampering while allowing Tomcat/JVM temporary files.
- **How do you prevent secrets leaking in Git?** Secret manifest is a placeholder template; CI uses GitHub Secrets and `GITHUB_TOKEN`.
