# Task Management REST API — End-to-End DevOps Project

Production-style university DevOps project implementing a clean **Spring Boot 3.3 (Java 21)** Task Management REST API with automated testing, quality gates, SAST/DAST/container security, Docker & Docker Compose, full observability (Metrics, Structured JSON Logs, OpenTelemetry Tracing + Grafana), Kubernetes manifests, and GitHub Actions CI/CD.

> **Stack Adaptation Note:** The original assignment template referenced Python tools (`Pydantic`, `Pytest`, `Bandit`). Because this project is implemented in **Spring Boot (Java 21)**, each tool is mapped to its standard Java ecosystem equivalent: Jakarta Bean Validation, JUnit 5 + MockMvc + JaCoCo, Checkstyle, and **SpotBugs + Find Security Bugs** (SAST).

---

## 1. Project Overview

A lightweight CRUD microservice for managing tasks (`TODO`, `IN_PROGRESS`, `DONE`) with core application code kept compact (~136 non-blank lines in `src/main/java`). It demonstrates end-to-end DevOps practices across local development, containerized orchestration, security scanning, observability, CI/CD, and Kubernetes.

## 2. Architecture Diagram

```mermaid
flowchart LR
    Client["Client / curl / ZAP"] --> API["Task API (Spring Boot 3.3 / Java 21 :8080)"]
    API -->|"/metrics (Micrometer)"| Prom["Prometheus (:9090)"]
    Prom --> Graf["Grafana Dashboard (:3000)"]
    API -->|"OTLP HTTP (:4318)"| Jaeger["Jaeger Tracing UI (:16686)"]
    API -->|"JSON stdout"| Logs["Structured JSON Logs (Logback)"]

    subgraph CICD["GitHub Actions CI/CD"]
        GH["Push / PR"] --> CS["Checkstyle + Tests + JaCoCo"]
        CS --> SAST["SpotBugs + FindSecBugs (SAST)"]
        SAST --> Build["Docker Build + Trivy Scan"]
        Build --> GHCR["Push to GHCR"]
        GHCR --> K8s["Optional K8s Deploy"]
    end
```

## 3. Technology Stack

| Layer | Technology |
| --- | --- |
| Backend | Spring Boot 3.3.5, Java 21, Maven |
| Validation | Jakarta Bean Validation (`spring-boot-starter-validation`) |
| Testing & Coverage | JUnit 5, Spring MockMvc, JaCoCo (`>= 80%` line coverage) |
| Code Quality & SAST | Checkstyle, SpotBugs + Find Security Bugs (`findsecbugs-plugin`) |
| DAST | OWASP ZAP Baseline (`ghcr.io/zaproxy/zaproxy:stable`) |
| Containerization | Docker (multi-stage, non-root `eclipse-temurin:21-jre-alpine`), Docker Compose |
| Container Security | Trivy (`aquasecurity/trivy-action`) |
| Metrics | Spring Boot Actuator + Micrometer Prometheus (`/metrics`) |
| Logging | Logback + `logstash-logback-encoder` (JSON with `request_id` & trace context) |
| Tracing | Micrometer Tracing + OpenTelemetry OTLP exporter → Jaeger |
| Dashboards | Grafana 11 (pre-provisioned datasource & dashboard JSON) |
| Orchestration | Kubernetes (Minikube or Kind) |
| CI/CD | GitHub Actions (`ci-cd.yml`, `dast.yml`) |

## 4. Repository Structure

```text
.
├── .github/
│   ├── ISSUE_TEMPLATE/task.yml
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/
│       ├── ci-cd.yml
│       └── dast.yml
├── docs/
│   ├── architecture.md
│   ├── devops-workflow.md
│   ├── kubernetes.md
│   ├── observability.md
│   ├── presentation-outline.md
│   ├── security.md
│   └── university-report.md
├── k8s/
│   ├── namespace.yaml
│   ├── configmap.yaml
│   ├── secret.yaml
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
├── observability/
│   ├── prometheus/prometheus.yml
│   └── grafana/
│       ├── provisioning/
│       └── dashboards/task-api-dashboard.json
├── scripts/
│   └── setup-github-workflow.ps1
├── security/
│   ├── zap-baseline.sh
│   └── zap-rules.tsv
├── src/
│   ├── main/java/com/devops/taskapi/
│   │   ├── TaskApiApplication.java
│   │   ├── Task.java
│   │   ├── TaskController.java
│   │   ├── ApiExceptionHandler.java
│   │   └── RequestLoggingFilter.java
│   ├── main/resources/
│   │   ├── application.yml
│   │   └── logback-spring.xml
│   └── test/java/com/devops/taskapi/
│       └── TaskControllerTest.java
├── checkstyle.xml
├── spotbugs-security-include.xml
├── spotbugs-security-exclude.xml
├── Dockerfile
├── .dockerignore
├── docker-compose.yml
└── pom.xml
```

## 5. Installation Instructions

Prerequisites:
- Java 21 (Eclipse Temurin recommended)
- Maven 3.9+
- Docker Desktop (or Docker Engine + Compose v2)
- `kubectl` and Minikube or Kind
- Git and GitHub CLI (`gh`)

Clone the repository:
```bash
git clone https://github.com/Med-Daoud/Devops-Project.git
cd Devops-Project
```

## 6. Local Execution

```bash
mvn spring-boot:run
```

The API listens on `http://localhost:8080`.
Useful environment variables:
- `SERVER_PORT` (default `8080`)
- `SPRING_APPLICATION_NAME` (default `task-api`)
- `LOG_LEVEL` (default `INFO`)
- `OTEL_TRACING_ENABLED` (default `false` locally, `true` in Docker Compose)
- `MANAGEMENT_OTLP_TRACING_ENDPOINT` (e.g. `http://localhost:4318/v1/traces`)

## 7. API Documentation & Examples

| Method | Endpoint | Description | Success | Errors |
| --- | --- | --- | --- | --- |
| `GET` | `/health` | Health check (`liveness`/`readiness` subpaths enabled) | `200 OK` | — |
| `GET` | `/metrics` | Prometheus metrics exposition | `200 OK` | — |
| `GET` | `/tasks` | List all tasks | `200 OK` | — |
| `GET` | `/tasks/{id}` | Get one task | `200 OK` | `400`, `404` |
| `POST` | `/tasks` | Create a task | `201 Created` | `400` |
| `PUT` | `/tasks/{id}` | Update a task | `200 OK` | `400`, `404` |
| `DELETE` | `/tasks/{id}` | Delete a task | `204 No Content` | `400`, `404` |

Examples:
```bash
curl -s http://localhost:8080/health
curl -s -X POST http://localhost:8080/tasks \
  -H "Content-Type: application/json" \
  -d '{"title":"Deploy to K8s","description":"Apply manifests","status":"TODO"}'
curl -s http://localhost:8080/tasks
curl -s http://localhost:8080/tasks/1
curl -s -X PUT http://localhost:8080/tasks/1 \
  -H "Content-Type: application/json" \
  -d '{"title":"Deploy to K8s","description":"Verified","status":"DONE"}'
curl -i -X DELETE http://localhost:8080/tasks/1
curl -s http://localhost:8080/metrics | head -n 20
```

## 8. Unit Testing, Coverage & Quality Checks

```bash
mvn -B checkstyle:check    # Code style check
mvn -B test                # JUnit 5 + MockMvc tests + JaCoCo report
mvn -B verify              # Full check: Checkstyle, tests, JaCoCo >= 80%, SpotBugs + FindSecBugs SAST
```

Reports generated after `mvn -B verify`:
- Surefire tests: `target/surefire-reports/`
- JaCoCo coverage: `target/site/jacoco/index.html`
- SpotBugs + FindSecBugs SAST: `target/spotbugs.html`, `target/spotbugsXml.xml`

## 9. Docker & Docker Compose

Build and start the complete stack (`task-api`, `prometheus`, `grafana`, `jaeger`):
```bash
docker compose up --build -d
```

Check container status and logs:
```bash
docker compose ps
docker compose logs -f task-api
```

Stop / restart / tear down:
```bash
docker compose stop
docker compose restart
docker compose down          # keeps volumes
docker compose down -v       # removes volumes too
```

Local URLs:
- API: `http://localhost:8080`
- Prometheus: `http://localhost:9090`
- Grafana: `http://localhost:3000` (default `admin` / `admin` — override via `GRAFANA_ADMIN_USER` / `GRAFANA_ADMIN_PASSWORD`)
- Jaeger UI (traces): `http://localhost:16686`

## 10. CI/CD Pipeline

Defined in [`.github/workflows/ci-cd.yml`](.github/workflows/ci-cd.yml) and [`.github/workflows/dast.yml`](.github/workflows/dast.yml):
1. Checkout repository & set up Java 21 with Maven cache.
2. Run Checkstyle code quality check.
3. Run JUnit 5 tests, JaCoCo coverage (`>= 80%`), and SpotBugs + FindSecBugs SAST.
4. Upload Maven test/coverage/SAST reports as artifacts.
5. Build Docker image with Buildx.
6. Scan image with Trivy (uploads JSON report; fails on fixable `CRITICAL` vulnerabilities).
7. Push image to GitHub Container Registry (`ghcr.io/med-daoud/devops-project`) on pushes to `main`/`develop` using `GITHUB_TOKEN`.
8. Deploy to Kubernetes on `main` when `vars.K8S_DEPLOY_ENABLED == 'true'` and `secrets.KUBECONFIG_B64` are set.
9. Run OWASP ZAP baseline DAST scan (`dast.yml`) on `main`, weekly, or manually.

## 11. Security Scanning

See [`docs/security.md`](docs/security.md) for full details on SpotBugs + FindSecBugs (SAST), OWASP ZAP (DAST), Trivy (container scanning), and accepted exceptions.

## 12. Observability Setup

See [`docs/observability.md`](docs/observability.md) for Prometheus queries, structured JSON log fields, OpenTelemetry/Jaeger trace inspection, and Grafana dashboard details.

## 13. Kubernetes Deployment

See [`docs/kubernetes.md`](docs/kubernetes.md) for exact Minikube/Kind commands to deploy, inspect, scale, and tear down.

## 14. Troubleshooting

- **Port already in use (`8080`, `9090`, `3000`, `16686`):** stop conflicting local processes or override `SERVER_PORT`.
- **No data in Grafana yet:** generate traffic against `http://localhost:8080/tasks` and wait 10–15 seconds for Prometheus scrape.
- **No traces in Jaeger:** verify `OTEL_TRACING_ENABLED=true` and `MANAGEMENT_OTLP_TRACING_ENDPOINT=http://jaeger:4318/v1/traces`.
- **Kubernetes `ImagePullBackOff`:** build/load the local image into Minikube/Kind (`minikube image load` / `kind load docker-image`) or make the GHCR package public / attach an `imagePullSecret`.
- **PowerShell PATH error in IDE:** ensure `C:\Windows\System32\WindowsPowerShell\v1.0` is in Windows `PATH` and restart the IDE.

## 15. Screenshots & Evidence Checklist

No fabricated screenshots or pipeline outputs are included in this repo. Capture real evidence after running each environment and save under `docs/evidence/`:
- GitHub Actions passing run screenshot (`ci-cd.yml` & `dast.yml`)
- Trivy JSON/table summary & OWASP ZAP `zap-report.html`
- Grafana `Task API - Observability Dashboard` under active load
- Jaeger trace detail for a `POST /tasks` or `GET /tasks` call
- `kubectl -n task-api get pods,svc,ingress` output
