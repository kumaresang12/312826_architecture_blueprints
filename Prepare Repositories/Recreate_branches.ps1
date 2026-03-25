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

# ─────────────────────────────────────────────
# STEP 1 — Remove all rulesets from each repo
# ─────────────────────────────────────────────
Write-Host "`n========================================" -ForegroundColor Magenta
Write-Host " STEP 1: Removing all rulesets" -ForegroundColor Magenta
Write-Host "========================================" -ForegroundColor Magenta

foreach ($repo in $repos) {
    Write-Host "`nProcessing $repo..." -ForegroundColor Cyan

    $existingRulesets = gh api `
        -H "Accept: application/vnd.github+json" `
        "/repos/$org/$repo/rulesets" 2>&1 | ConvertFrom-Json

    if (!$existingRulesets -or $existingRulesets.Count -eq 0) {
        Write-Host "  No rulesets found." -ForegroundColor DarkGray
        continue
    }

    foreach ($ruleset in $existingRulesets) {
        Write-Host "  Deleting ruleset '$($ruleset.name)' (id: $($ruleset.id))..." -ForegroundColor Yellow
        gh api `
            --method DELETE `
            -H "Accept: application/vnd.github+json" `
            "/repos/$org/$repo/rulesets/$($ruleset.id)" 2>&1 | Tee-Object -Variable r

        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] Deleted '$($ruleset.name)'." -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Could not delete '$($ruleset.name)'`: $r" -ForegroundColor Red
        }
    }
}

Write-Host "`n[STEP 1 COMPLETE] All rulesets removed." -ForegroundColor Green
Write-Host "Press any key to continue to STEP 2 (push branches)..." -ForegroundColor White
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# ─────────────────────────────────────────────
# STEP 2 — Push branches (release from main, dev from release)
# ─────────────────────────────────────────────
Write-Host "`n========================================" -ForegroundColor Magenta
Write-Host " STEP 2: Pushing branches" -ForegroundColor Magenta
Write-Host "========================================" -ForegroundColor Magenta

foreach ($repo in $repos) {
    Write-Host "`n=== $repo ===" -ForegroundColor Cyan
    $repoPath = "$baseDir\$repo"

    if (!(Test-Path $repoPath)) {
        Write-Host "  [SKIP] Directory not found: $repoPath" -ForegroundColor Red
        continue
    }

    Push-Location $repoPath

    # Show local and remote branches
    $localBranches = git branch 2>&1
    Write-Host "  Local branches: $localBranches" -ForegroundColor DarkGray
    $remoteBranches = git branch -r 2>&1
    Write-Host "  Remote branches: $remoteBranches" -ForegroundColor DarkGray

    # Switch to main and pull
    Write-Host "  Switching to main..." -ForegroundColor Yellow
    git checkout main 2>&1 | Write-Host
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  [FAIL] Could not switch to main. Skipping $repo." -ForegroundColor Red
        Pop-Location
        continue
    }
    git pull origin main 2>&1 | Write-Host

    # --- release branch ---
    $hasLocalRelease = git branch --list release
    if ($hasLocalRelease) {
        Write-Host "  release exists locally — pushing to origin..." -ForegroundColor DarkYellow
        git push -u origin release 2>&1 | Tee-Object -Variable r
    } else {
        Write-Host "  Creating release from main..." -ForegroundColor Yellow
        git checkout -b release 2>&1 | Write-Host
        git push -u origin release 2>&1 | Tee-Object -Variable r
    }
    if ($LASTEXITCODE -eq 0) { Write-Host "  [OK] release pushed." -ForegroundColor Green }
    else { Write-Host "  [FAIL] release push failed: $r" -ForegroundColor Red }

    # --- dev branch ---
    git checkout release 2>&1 | Write-Host
    $hasLocalDev = git branch --list dev
    if ($hasLocalDev) {
        Write-Host "  dev exists locally — pushing to origin..." -ForegroundColor DarkYellow
        git push -u origin dev 2>&1 | Tee-Object -Variable r
    } else {
        Write-Host "  Creating dev from release..." -ForegroundColor Yellow
        git checkout -b dev 2>&1 | Write-Host
        git push -u origin dev 2>&1 | Tee-Object -Variable r
    }
    if ($LASTEXITCODE -eq 0) { Write-Host "  [OK] dev pushed." -ForegroundColor Green }
    else { Write-Host "  [FAIL] dev push failed: $r" -ForegroundColor Red }

    # Return to main and set default branch
    git checkout main 2>&1 | Write-Host

    Write-Host "  Setting default branch to dev..." -ForegroundColor Yellow
    gh repo edit "$org/$repo" --default-branch dev 2>&1 | Tee-Object -Variable r
    if ($LASTEXITCODE -eq 0) { Write-Host "  [OK] Default branch set to dev." -ForegroundColor Green }
    else { Write-Host "  [FAIL] Could not set default branch: $r" -ForegroundColor Red }

    Pop-Location
    Write-Host "  Finished $repo" -ForegroundColor Green
}

Write-Host "`n[STEP 2 COMPLETE] All branches pushed." -ForegroundColor Green
Write-Host "Press any key to continue to STEP 3 (recreate rulesets)..." -ForegroundColor White
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# ─────────────────────────────────────────────
# STEP 3 — Recreate rulesets
# ─────────────────────────────────────────────
Write-Host "`n========================================" -ForegroundColor Magenta
Write-Host " STEP 3: Recreating rulesets" -ForegroundColor Magenta
Write-Host "========================================" -ForegroundColor Magenta

$rulesetsDir = "$PSScriptRoot\Rulesets"
$rulesets = Get-ChildItem -Path $rulesetsDir -Filter *.json

foreach ($repo in $repos) {
    Write-Host "`nProcessing $repo..." -ForegroundColor Cyan

    foreach ($ruleset in $rulesets) {
        Write-Host "  Applying '$($ruleset.BaseName)'..." -ForegroundColor Yellow

        $raw = Get-Content -Path $ruleset.FullName -Raw | ConvertFrom-Json
        $raw.PSObject.Properties.Remove("id")
        $raw.PSObject.Properties.Remove("source")
        $raw.PSObject.Properties.Remove("source_type")
        $raw.PSObject.Properties.Remove("created_at")
        $raw.PSObject.Properties.Remove("updated_at")
        $raw.PSObject.Properties.Remove("node_id")
        if ($null -eq $raw.conditions) {
            $raw.PSObject.Properties.Remove("conditions")
        }
        $payload = $raw | ConvertTo-Json -Depth 20

        try {
            $result = $payload | gh api `
                --method POST `
                -H "Accept: application/vnd.github+json" `
                "/repos/$org/$repo/rulesets" `
                --input - 2>&1

            if ($LASTEXITCODE -eq 0) {
                Write-Host "  [OK] '$($ruleset.BaseName)' applied." -ForegroundColor Green
            } else {
                Write-Host "  [FAIL] '$($ruleset.BaseName)'`: $result" -ForegroundColor Red
            }
        } catch {
            Write-Host "  [ERROR] '$($ruleset.BaseName)'`: $_" -ForegroundColor Red
        }
    }
    Write-Host "  Finished $repo" -ForegroundColor Green
}

Write-Host "`n[STEP 3 COMPLETE] All rulesets recreated." -ForegroundColor Green
Write-Host "`nAll done!" -ForegroundColor Magenta
