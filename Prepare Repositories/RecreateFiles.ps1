$baseDir = "C:\Users\melanie.wolf\source\repos"
$org = "Accenture-NEU"
$repos = @(
    "312826_sre-sec-and-gov-control-plane-otel-consumer",
    "312826_sre-sec-and-gov-control-plane-audit-consumer",
    "312826_mkp-velero",
    "312826_mkp-vectormcp",
    "312826_mkp-secretstoremcp",
    "312826_mkp-scmmcp",
    "312826_mkp-postgresql-ha",
    "312826_mkp-pgadmin4",
    "312826_mkp-objectstoremcp",
    "312826_mkp-gitlab",
    "312826_mkp-databasemcp",
    "312826_mkp-cert-manager"
)

foreach ($repo in $repos) {
    Write-Host "`n=== $repo ===" -ForegroundColor Cyan
    $repoPath = "$baseDir\$repo"

    # Check the local directory exists
    if (!(Test-Path $repoPath)) {
        Write-Host "  [SKIP] Directory not found: $repoPath" -ForegroundColor Red
        continue
    }
    Write-Host "  Directory found: $repoPath" -ForegroundColor DarkGray

    Push-Location $repoPath

    # Check if this is a git repository
    if (!(Test-Path ".git")) {
        Write-Host "  Not a git repo — initializing..." -ForegroundColor Yellow
        git init
        git checkout -b main
    } else {
        Write-Host "  Git repo already initialized." -ForegroundColor DarkGray
    }

    # Show current branch
    $branch = git branch --show-current 2>&1
    Write-Host "  Current branch: $branch" -ForegroundColor DarkGray

    # Verify or set the remote origin
    $remoteUrl = "https://github.com/$org/$repo.git"
    $existingRemote = git remote get-url origin 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  No remote found, adding origin: $remoteUrl" -ForegroundColor Yellow
        git remote add origin $remoteUrl
    } else {
        Write-Host "  Remote origin already set: $existingRemote" -ForegroundColor DarkGray
    }

    # Show what files are present locally
    $localFiles = Get-ChildItem -Recurse -File | Select-Object -ExpandProperty FullName
    if ($localFiles) {
        Write-Host "  Local files:" -ForegroundColor DarkGray
        $localFiles | ForEach-Object { Write-Host "    $_" -ForegroundColor DarkGray }
    } else {
        Write-Host "  [WARN] No local files found in $repoPath" -ForegroundColor Yellow
    }

    # Stage all files and commit if there are changes
    git add -A
    $status = git status --porcelain
    Write-Host "  Git status: $(if ($status) { $status } else { '(clean)' })" -ForegroundColor DarkGray

    if ($status) {
        Write-Host "  Committing local files..." -ForegroundColor Yellow
        git commit -m "chore: initial setup - add README and CODEOWNERS"
        if ($LASTEXITCODE -ne 0) {
            Write-Host "  [FAIL] Commit failed!" -ForegroundColor Red
            Pop-Location
            continue
        }
        Write-Host "  [OK] Commit successful." -ForegroundColor Green
    } else {
        Write-Host "  Nothing to commit — all files already committed." -ForegroundColor DarkGray
    }

    # Push to main — force in case GitHub created an initial commit on recreate
    Write-Host "  Pushing to origin/main..." -ForegroundColor Yellow
    git push -u origin main --force 2>&1 | Tee-Object -Variable pushResult
    Write-Host "  Push output: $pushResult" -ForegroundColor DarkGray
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] Pushed successfully." -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] Push failed! Exit code: $LASTEXITCODE" -ForegroundColor Red
    }

    Pop-Location
    Write-Host "  Finished $repo" -ForegroundColor Green
}