# Automates GitHub labels, issues, branches, and PR scaffolding using `gh` CLI.
# Run from the repository root AFTER fixing PowerShell PATH and verifying `gh auth status`.
# NOTE: Review before executing — creating issues/branches/PRs writes to GitHub.

param(
    [string]$Repo = "Med-Daoud/Devops-Project"
)

$ErrorActionPreference = "Stop"

Write-Host "Checking GitHub authentication..."
gh auth status

Write-Host "Creating repository labels..."
$labels = @(
    @{ name = "priority:P0"; color = "B60205"; desc = "Critical blocker" },
    @{ name = "priority:P1"; color = "D93F0B"; desc = "High priority" },
    @{ name = "priority:P2"; color = "FBCA04"; desc = "Medium priority" },
    @{ name = "backend"; color = "0E8A16"; desc = "Spring Boot REST API" },
    @{ name = "testing"; color = "1D76DB"; desc = "Automated unit/integration tests" },
    @{ name = "docker"; color = "0052CC"; desc = "Containerization & Compose" },
    @{ name = "observability"; color = "5319E7"; desc = "Metrics, logs, tracing, Grafana" },
    @{ name = "security"; color = "B60205"; desc = "SAST, DAST, Trivy" },
    @{ name = "kubernetes"; color = "326CE5"; desc = "Kubernetes manifests & deployment" },
    @{ name = "ci-cd"; color = "006B75"; desc = "GitHub Actions workflows" },
    @{ name = "docs"; color = "C5DEF5"; desc = "Documentation & report" }
)
foreach ($l in $labels) {
    gh label create $l.name -R $Repo --color $l.color --description $l.desc --force
}

Write-Host "Creating GitHub Issues..."
$issues = @(
    @{ title = "[Backend] Implement Task Management REST API"; labels = "backend,priority:P0"; body = "Implement CRUD endpoints (/tasks, /tasks/{id}), /health, /metrics with Jakarta Validation and exception handling under 150 lines.`n`nAcceptance Criteria:`n- [ ] GET/POST/PUT/DELETE /tasks work with proper HTTP codes`n- [ ] GET /health and GET /metrics return 200`n- [ ] Core Java code < 150 lines" },
    @{ title = "[Testing] Add JUnit 5 MockMvc tests and JaCoCo coverage"; labels = "testing,priority:P1"; body = "Add automated integration tests covering CRUD, validation, error handling, /health, and /metrics with >=80% line coverage." },
    @{ title = "[Docker] Containerize API and configure Docker Compose"; labels = "docker,priority:P1"; body = "Create multi-stage non-root Dockerfile, .dockerignore, and docker-compose.yml running task-api, Prometheus, Grafana, and Jaeger." },
    @{ title = "[Observability] Configure Prometheus, JSON logs, OTel tracing & Grafana"; labels = "observability,priority:P1"; body = "Expose /metrics, structured JSON logs with request_id, OTel OTLP tracing to Jaeger, and preconfigured Grafana dashboard." },
    @{ title = "[Security] Add SAST (SpotBugs/FindSecBugs), DAST (ZAP) & Trivy"; labels = "security,priority:P0"; body = "Configure SpotBugs + FindSecBugs (Java SAST), OWASP ZAP baseline scan (DAST), and Trivy container image scanning." },
    @{ title = "[Kubernetes] Create production-style K8s manifests"; labels = "kubernetes,priority:P1"; body = "Add namespace, configmap, secret template, deployment (2 replicas, non-root, probes, limits), service, and ingress manifests." },
    @{ title = "[CI/CD] Implement GitHub Actions pipeline"; labels = "ci-cd,priority:P0"; body = "Automate Checkstyle, tests, JaCoCo, SpotBugs/FindSecBugs, Docker build, Trivy scan, GHCR push, ZAP DAST, and optional K8s deploy." },
    @{ title = "[Docs] Write README, technical docs, report & presentation outline"; labels = "docs,priority:P2"; body = "Document architecture, workflow, security, observability, Kubernetes, 1-2 page university report, and 10-minute presentation outline." }
)
foreach ($i in $issues) {
    gh issue create -R $Repo --title $i.title --label $i.labels --body $i.body
}

Write-Host "Done creating labels and issues. Next, create/push branches and open PRs targeting develop:"
Write-Host "  git checkout -b develop && git push -u origin develop"
Write-Host "  git checkout -b feature/backend-api && git push -u origin feature/backend-api"
Write-Host "  # Repeat per branch in docs/devops-workflow.md"
