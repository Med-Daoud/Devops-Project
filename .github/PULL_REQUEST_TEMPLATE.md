## Summary
<!-- Briefly describe what this PR implements and which issue it closes. -->
Closes #

## Changes
- 

## Type of Change
- [ ] `feat`: New feature
- [ ] `fix`: Bug fix
- [ ] `chore`: Build, CI, Docker, or tooling
- [ ] `security`: SAST, DAST, container, or secret hardening
- [ ] `docs`: Documentation or report

## Testing Evidence
<!-- Paste real command outputs (do NOT fabricate results). -->
```text
mvn -B verify
```

## Security & Quality Checklist
- [ ] No hardcoded secrets, tokens, or passwords
- [ ] Checkstyle passed (`mvn -B checkstyle:check`)
- [ ] Unit tests & JaCoCo >= 80% passed
- [ ] SpotBugs + FindSecBugs SAST passed
- [ ] Non-root container / Kubernetes securityContext preserved

## Peer Review Guide (For Classmate Reviewer)
1. Check API behavior & HTTP status codes (`200`, `201`, `204`, `400`, `404`).
2. Verify input validation and error handling do not leak stack traces.
3. Confirm Docker/K8s/CI changes use environment variables & GitHub Secrets.
4. Leave at least one constructive comment or question before approving.
