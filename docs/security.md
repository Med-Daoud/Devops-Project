# Security Documentation

## Tooling Overview (Python → Spring Boot Mapping)
| Security Layer | Prompt Template (Python) | This Project (Spring Boot / Java 21) |
| --- | --- | --- |
| SAST (Source/Bytecode) | Bandit | **SpotBugs + Find Security Bugs (`findsecbugs-plugin`)** |
| Code Quality | Ruff / Flake8 | **Checkstyle** |
| DAST (Running API) | OWASP ZAP Baseline | **OWASP ZAP Baseline (`ghcr.io/zaproxy/zaproxy:stable`)** |
| Container Image Scan | Trivy | **Trivy (`aquasecurity/trivy-action`)** |

> Bandit only parses Python ASTs and cannot scan Java/Spring Boot source code. SpotBugs with Find Security Bugs is the standard OWASP-recommended SAST combination for Java/Spring Boot bytecode.

## Hardening Controls Implemented
1. **Input validation:** `@NotBlank`, `@Size`, and `@Pattern(regexp = "TODO|IN_PROGRESS|DONE")` on `Task.Request`.
2. **Error hygiene:** `server.error.include-stacktrace: never` and `ApiExceptionHandler` returning safe JSON messages without stack traces.
3. **Log & header injection defense:** `RequestLoggingFilter` validates `X-Request-Id` against `[a-zA-Z0-9-]{1,64}` (otherwise replaces it with a random UUID) and strips `\r`/`\n` from logged method/URI strings.
4. **Container hardening:** Multi-stage Alpine build, non-root user `10001:10001`, `read_only: true` root filesystem with `/tmp` tmpfs, `cap_drop: [ALL]`, `no-new-privileges:true`.
5. **Kubernetes hardening:** `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`, `seccompProfile: RuntimeDefault`, `automountServiceAccountToken: false`, CPU/memory limits.
6. **Secret hygiene:** `k8s/secret.yaml` is a safe placeholder template only; CI uses `GITHUB_TOKEN` and repository secrets (`KUBECONFIG_B64`).

## Running Security Scans

### SAST (SpotBugs + FindSecBugs)
```bash
mvn -B verify
```
Reports: `target/spotbugs.html` and `target/spotbugsXml.xml`.

### DAST (OWASP ZAP Baseline)
Start the API locally (`docker compose up -d` or `mvn spring-boot:run`), then run:
```bash
bash security/zap-baseline.sh http://host.docker.internal:8080
```
Reports: `security/reports/zap-report.html` and `security/reports/zap-report.json`.
On GitHub Actions, [`.github/workflows/dast.yml`](../.github/workflows/dast.yml) runs automatically on `main`, weekly, and via manual dispatch.

### Container Scan (Trivy)
```bash
docker build -t task-api:local .
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:0.57.1 \
  image --severity CRITICAL,HIGH --ignore-unfixed task-api:local
```

## Accepted Exceptions & Remediation Policy
- **SAST exclusion (`spotbugs-security-exclude.xml`):** Only `*Test` classes and the immutable `Task` record are excluded. Any new `SECURITY` finding in controller/filter/handler code must be fixed, not suppressed.
- **ZAP rules (`security/zap-rules.tsv`):** `Cookie without SameSite` (`INFO`) is not applicable to a stateless JSON API with no cookies; HTML headers (`X-Frame-Options`, `CSP`) are set to `WARN` for review because endpoints return `application/json`.
- **Trivy policy:** CI fails the build on any **fixable `CRITICAL`** vulnerability (`exit-code: "1"`). Update base images (`eclipse-temurin:21-jre-alpine`, `maven:3.9.9-eclipse-temurin-21-alpine`) and Spring Boot parent version regularly to remediate CVEs.
