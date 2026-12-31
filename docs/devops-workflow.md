# DevOps & GitHub Workflow

## Branch Strategy

| Branch | Purpose |
| --- | --- |
| `main` | Stable, production-ready code (protected — PRs only) |
| `develop` | Integration branch for completed features |
| `feature/backend-api` | Spring Boot REST API & validation |
| `feature/unit-tests` | JUnit 5, MockMvc & JaCoCo coverage |
| `feature/docker` | Dockerfile, `.dockerignore`, `docker-compose.yml` |
| `feature/observability` | Prometheus, Logback JSON, OTel/Jaeger, Grafana |
| `feature/security` | Checkstyle, SpotBugs/FindSecBugs, ZAP, Trivy |
| `feature/kubernetes` | Kubernetes manifests & runbook |
| `feature/cicd` | GitHub Actions workflows & templates |
| `docs/project-documentation` | README, docs, report & presentation outline |

## Conventional Commits
Use structured commit prefixes:
- `feat:` — new API or user-facing feature
- `test:` — automated tests and coverage
- `chore:` — Docker, build, or tooling setup
- `ci:` — GitHub Actions pipelines
- `sec:` / `fix(security):` — security hardening and scans
- `docs:` — documentation, report, presentation

## Automating Issues & Branches Locally

Once `git` and `gh` are available in your terminal (with `gh auth status` succeeding as `Med-Daoud`):

1. Create labels and issues on GitHub:
   ```powershell
   .\scripts\setup-github-workflow.ps1 -Repo Med-Daoud/Devops-Project
   ```

2. Initialize Git (if not already cloned) and create `develop`:
   ```powershell
   git init
   git remote add origin https://github.com/Med-Daoud/Devops-Project.git
   git fetch origin
   # If the remote already has main:
   git checkout -b main origin/main
   # Otherwise create initial empty/README commit on main first, then branch develop:
   git checkout -b develop
   git push -u origin develop
   ```

3. For each feature branch, commit only its matching files, push, and open a PR targeting `develop`:
   ```powershell
   git checkout develop
   git checkout -b feature/backend-api
   git add pom.xml checkstyle.xml src/main/
   git commit -m "feat(api): implement Spring Boot Task Management REST API"
   git push -u origin feature/backend-api
   gh pr create --base develop --head feature/backend-api --title "feat(api): Task Management REST API" --body-file .github/PULL_REQUEST_TEMPLATE.md
   ```

Repeat the same pattern for:
- `feature/unit-tests` (`src/test/`)
- `feature/docker` (`Dockerfile`, `.dockerignore`, `.gitignore`, `docker-compose.yml`)
- `feature/observability` (`observability/`)
- `feature/security` (`spotbugs-security-*.xml`, `security/`)
- `feature/kubernetes` (`k8s/`)
- `feature/cicd` (`.github/`)
- `docs/project-documentation` (`README.md`, `docs/`, `scripts/`)

4. After peer review on GitHub, merge PRs into `develop`, then open a release PR from `develop` into `main`.

## Peer Review Instructions (For a Real Classmate)
- Do **not** fabricate reviews or self-approve as another person.
- Assign a classmate as reviewer on each PR targeting `develop`.
- Ask them to review HTTP status codes, validation, Dockerfile non-root setup, K8s security context, and CI/CD secret handling, and leave concrete comments before merging.
