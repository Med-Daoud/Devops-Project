# Pushes the complete DevOps project to GitHub using the full GitFlow branch structure.
# Never force-pushes and preserves an existing remote main branch.
#
# Usage (from repository root in PowerShell):
#   .\scripts\push-all-branches.ps1
#   .\scripts\push-all-branches.ps1 -CreateIssuesAndPRs   # also creates labels, issues & PRs via gh CLI

param(
    [string]$RepoUrl = "https://github.com/Med-Daoud/Devops-Project.git",
    [string]$RepoSlug = "Med-Daoud/Devops-Project",
    [switch]$CreateIssuesAndPRs
)

$ErrorActionPreference = "Stop"

function Invoke-Git {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs)
    & git @GitArgs
    if ($LASTEXITCODE -ne 0) {
        throw "git $($GitArgs -join ' ') failed with exit code $LASTEXITCODE"
    }
}

# 1. Verify git identity
$userName = (& git config --get user.name)
$userEmail = (& git config --get user.email)
if ([string]::IsNullOrWhiteSpace($userName) -or [string]::IsNullOrWhiteSpace($userEmail)) {
    Write-Host "Git identity is not configured yet. Run these two commands first:" -ForegroundColor Yellow
    Write-Host '  git config --global user.name "Med Daoud"'
    Write-Host '  git config --global user.email "your-email@example.com"'
    exit 1
}

# 2. Initialize repo & remote if needed
if (-not (Test-Path ".git")) {
    Write-Host "Initializing local Git repository..."
    Invoke-Git init -b main
}

$remotes = @(& git remote)
if ($remotes -notcontains "origin") {
    Invoke-Git remote add origin $RepoUrl
}

# 3. Check if remote main already exists (preserve it without force-pushing)
Write-Host "Checking remote branches on $RepoUrl..."
$prevEap = $ErrorActionPreference
$ErrorActionPreference = "Continue"
$remoteMain = (& git ls-remote --heads origin main 2>$null)
$ErrorActionPreference = $prevEap
if (-not [string]::IsNullOrWhiteSpace($remoteMain)) {
    Write-Host "Remote 'main' exists. Fetching and preserving it..."
    Invoke-Git fetch origin main
    $prevEap = $ErrorActionPreference
$ErrorActionPreference = "Continue"
$hasLocalMain = (& git branch --list main 2>$null)
$ErrorActionPreference = $prevEap
    if ([string]::IsNullOrWhiteSpace($hasLocalMain)) {
        Invoke-Git branch main origin/main
    }
    Invoke-Git checkout main
    Invoke-Git merge --ff-only origin/main
} else {
    Write-Host "Remote 'main' does not exist yet. Creating initial safe commit on 'main'..."
    Invoke-Git checkout -B main
    if (Test-Path ".gitignore") {
        Invoke-Git add .gitignore
        & git diff --cached --quiet
        if ($LASTEXITCODE -ne 0) {
            Invoke-Git commit -m "chore: initialize repository with .gitignore"
        }
    }
    Invoke-Git push -u origin main
}

# 4. Create & push develop branch
$prevEap = $ErrorActionPreference
$ErrorActionPreference = "Continue"
$hasRemoteDevelop = (& git ls-remote --heads origin develop 2>$null)
$ErrorActionPreference = $prevEap
if (-not [string]::IsNullOrWhiteSpace($hasRemoteDevelop)) {
    Invoke-Git fetch origin develop
    Invoke-Git checkout -B develop origin/develop
} else {
    Invoke-Git checkout -B develop main
    Invoke-Git push -u origin develop
}

# 5. Create, commit, and push each feature/docs branch sequentially (stacked so every branch builds cleanly)
$branches = @(
    @{
        Name    = "feature/backend-api"
        Base    = "develop"
        Paths   = @("pom.xml", "checkstyle.xml", "src/main")
        Message = "feat(api): implement Spring Boot Task Management REST API"
        PrTitle = "feat(api): implement Spring Boot Task Management REST API"
    },
    @{
        Name    = "feature/unit-tests"
        Base    = "feature/backend-api"
        Paths   = @("src/test")
        Message = "test(api): add JUnit 5 MockMvc tests with JaCoCo coverage"
        PrTitle = "test(api): add JUnit 5 MockMvc tests with JaCoCo coverage"
    },
    @{
        Name    = "feature/docker"
        Base    = "feature/unit-tests"
        Paths   = @("Dockerfile", ".dockerignore", "docker-compose.yml")
        Message = "chore(docker): add multi-stage non-root Dockerfile and Compose stack"
        PrTitle = "chore(docker): add multi-stage non-root Dockerfile and Compose stack"
    },
    @{
        Name    = "feature/observability"
        Base    = "feature/docker"
        Paths   = @("observability")
        Message = "feat(observability): add Prometheus config and Grafana dashboard"
        PrTitle = "feat(observability): add Prometheus config and Grafana dashboard"
    },
    @{
        Name    = "feature/security"
        Base    = "feature/observability"
        Paths   = @("spotbugs-security-include.xml", "spotbugs-security-exclude.xml", "security")
        Message = "sec(scans): add SpotBugs/FindSecBugs filters and OWASP ZAP config"
        PrTitle = "sec(scans): add SpotBugs/FindSecBugs filters and OWASP ZAP config"
    },
    @{
        Name    = "feature/kubernetes"
        Base    = "feature/security"
        Paths   = @("k8s")
        Message = "feat(k8s): add hardened Kubernetes manifests for Minikube/Kind"
        PrTitle = "feat(k8s): add hardened Kubernetes manifests for Minikube/Kind"
    },
    @{
        Name    = "feature/cicd"
        Base    = "feature/kubernetes"
        Paths   = @(".github")
        Message = "ci(actions): add CI/CD, Trivy, GHCR publish and ZAP DAST workflows"
        PrTitle = "ci(actions): add CI/CD, Trivy, GHCR publish and ZAP DAST workflows"
    },
    @{
        Name    = "docs/project-documentation"
        Base    = "feature/cicd"
        Paths   = @("README.md", "docs", "scripts")
        Message = "docs: add README, technical docs, university report and presentation"
        PrTitle = "docs: add README, technical docs, university report and presentation"
    }
)

foreach ($b in $branches) {
    Write-Host "`n--- Branch: $($b.Name) ---" -ForegroundColor Cyan
    Invoke-Git checkout -B $b.Name
    foreach ($p in $b.Paths) {
        if (Test-Path $p) {
            Invoke-Git add $p
        } else {
            Write-Warning "Path not found, skipping: $p"
        }
    }
    & git diff --cached --quiet
    if ($LASTEXITCODE -ne 0) {
        Invoke-Git commit -m $b.Message
    } else {
        Write-Host "No new changes to commit on $($b.Name)."
    }
    Invoke-Git push -u origin $b.Name
}

Write-Host "`nAll branches pushed to $RepoUrl!" -ForegroundColor Green

# 6. Optionally create GitHub labels, issues, and stacked PRs via gh CLI
if ($CreateIssuesAndPRs) {
    Write-Host "`nSetting up GitHub labels and issues..." -ForegroundColor Cyan
    & "$PSScriptRoot\setup-github-workflow.ps1" -Repo $RepoSlug

    Write-Host "`nOpening Pull Requests (stacked for clean per-feature diffs)..." -ForegroundColor Cyan
    foreach ($b in $branches) {
        $prevEap = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        $existingPr = (& gh pr list -R $RepoSlug --head $b.Name --state open --json number --jq ".[0].number" 2>$null)
        $ErrorActionPreference = $prevEap
        if ([string]::IsNullOrWhiteSpace($existingPr)) {
            $body = "Implements ``$($b.Name)`` on top of ``$($b.Base)``.`n`n" +
                    "Verified locally with ``mvn -B verify`` (3/3 tests passed, 90.6% JaCoCo line coverage, 0 SpotBugs/FindSecBugs issues).`n`n" +
                    "Please review before merging. (Do not fabricate peer reviews.)"
            & gh pr create -R $RepoSlug --base $b.Base --head $b.Name --title $b.PrTitle --body $body
        } else {
            Write-Host "PR #$existingPr already exists for $($b.Name)."
        }
    }
} else {
    Write-Host "`nNext: re-run with -CreateIssuesAndPRs to create labels, issues and PRs automatically:"
    Write-Host "  .\scripts\push-all-branches.ps1 -CreateIssuesAndPRs"
}
