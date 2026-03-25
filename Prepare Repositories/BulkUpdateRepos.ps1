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

# Create branches in each repository
foreach ($repo in $repos) {
     Write-Host "`n=== $repo ===" -ForegroundColor Cyan
     Push-Location "$baseDir\$repo"

     Write-Host "Checking out main branch..."
     git checkout main
     if ($LASTEXITCODE -ne 0) { Write-Host "Failed to checkout main branch!" -ForegroundColor Red; Pop-Location; continue }

     Write-Host "Pulling latest from origin/main..."
     git pull origin main
     if ($LASTEXITCODE -ne 0) { Write-Host "Failed to pull main!" -ForegroundColor Red; Pop-Location; continue }

     Write-Host "Creating release branch from main..."
     git checkout -b release
     if ($LASTEXITCODE -ne 0) { Write-Host "Failed to create release branch! (May already exist)" -ForegroundColor Yellow }
     else {
         Write-Host "Pushing release branch..."
         git push -u origin release
         if ($LASTEXITCODE -ne 0) { Write-Host "Failed to push release branch!" -ForegroundColor Red }
     }

     Write-Host "Creating dev branch from release..."
     git checkout -b dev
     if ($LASTEXITCODE -ne 0) { Write-Host "Failed to create dev branch! (May already exist)" -ForegroundColor Yellow }
     else {
         Write-Host "Pushing dev branch..."
         git push -u origin dev
         if ($LASTEXITCODE -ne 0) { Write-Host "Failed to push dev branch!" -ForegroundColor Red }
     }

     Write-Host "Returning to main branch..."
     git checkout main
     if ($LASTEXITCODE -ne 0) { Write-Host "Failed to checkout main branch at end!" -ForegroundColor Red }

     Pop-Location

     Write-Host "Setting default branch to dev..."
     gh repo edit "$org/$repo" --default-branch dev 2>&1 | Tee-Object -Variable result
     if ($LASTEXITCODE -eq 0) {
         Write-Host "  [OK] Default branch set to dev." -ForegroundColor Green
     } else {
         Write-Host "  [FAIL] Could not set default branch for $repo`: $result" -ForegroundColor Red
     }

     Write-Host "Finished $repo" -ForegroundColor Green
}

Write-Host "`n[DONE] Branches loop complete. Press any key to continue to rulesets..." -ForegroundColor White
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# Apply rulesets to each repository via GitHub API
Write-Host "`n--- Applying rulesets to each repository ---" -ForegroundColor Magenta
$rulesetsDir = "$PSScriptRoot\Rulesets"
$rulesets = Get-ChildItem -Path $rulesetsDir -Filter *.json

foreach ($repo in $repos) {
    Write-Host "`nProcessing $repo..." -ForegroundColor Cyan

    # Fetch existing rulesets for this repo to enable upsert logic
    $existingRulesets = gh api `
        -H "Accept: application/vnd.github+json" `
        "/repos/$org/$repo/rulesets" 2>&1 | ConvertFrom-Json

    foreach ($ruleset in $rulesets) {
        Write-Host "  Applying ruleset '$($ruleset.BaseName)' to $repo..." -ForegroundColor Yellow

        # Load the JSON and strip fields that are specific to the source repository
        $raw = Get-Content -Path $ruleset.FullName -Raw | ConvertFrom-Json
        $raw.PSObject.Properties.Remove("id")
        $raw.PSObject.Properties.Remove("source")
        $raw.PSObject.Properties.Remove("source_type")
        $raw.PSObject.Properties.Remove("created_at")
        $raw.PSObject.Properties.Remove("updated_at")
        $raw.PSObject.Properties.Remove("node_id")
        # Remove conditions if null — GitHub API rejects null, field must be absent
        if ($null -eq $raw.conditions) {
            $raw.PSObject.Properties.Remove("conditions")
        }
        $payload = $raw | ConvertTo-Json -Depth 20

        # Check if a ruleset with the same name already exists
        $existing = $existingRulesets | Where-Object { $_.name -eq $raw.name }

        try {
            if ($existing) {
                # PATCH — update existing ruleset
                Write-Host "  Ruleset '$($ruleset.BaseName)' already exists (id: $($existing.id)), updating..." -ForegroundColor DarkYellow
                $result = $payload | gh api `
                    --method PUT `
                    -H "Accept: application/vnd.github+json" `
                    "/repos/$org/$repo/rulesets/$($existing.id)" `
                    --input - 2>&1
            } else {
                # POST — create new ruleset
                $result = $payload | gh api `
                    --method POST `
                    -H "Accept: application/vnd.github+json" `
                    "/repos/$org/$repo/rulesets" `
                    --input - 2>&1
            }

            if ($LASTEXITCODE -eq 0) {
                Write-Host "  [OK] Ruleset '$($ruleset.BaseName)' applied successfully." -ForegroundColor Green
            } else {
                Write-Host "  [FAIL] Ruleset '$($ruleset.BaseName)' failed: $result" -ForegroundColor Red
            }
        } catch {
            Write-Host "  [ERROR] Exception applying '$($ruleset.BaseName)'`: $_" -ForegroundColor Red
        }
    }
    Write-Host "Finished $repo" -ForegroundColor Green
}

Write-Host "`n[DONE] Rulesets loop complete. Press any key to continue to teams..." -ForegroundColor White
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# Add teams to each repository
$writeTeams = @(
    "312826_engineering-mkpl_write",
    "312826_engineering_write",
    "312826_sre_write", "312826_engineering_admin"
)
$adminTeams = @(
    "312826_devops_maint"
)

Write-Host "`n--- Adding teams to each repository ---" -ForegroundColor Magenta
foreach ($repo in $repos) {
    Write-Host "`nProcessing $repo..." -ForegroundColor Cyan

    foreach ($team in $writeTeams) {
        Write-Host "  Adding team '$team' with role 'write'..." -ForegroundColor Yellow
        $result = gh api `
            --method PUT `
            -H "Accept: application/vnd.github+json" `
            "/orgs/$org/teams/$team/repos/$org/$repo" `
            -f permission=push 2>&1

        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] Team '$team' added with write access." -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Could not add team '$team'`: $result" -ForegroundColor Red
        }
    }

    foreach ($team in $adminTeams) {
        Write-Host "  Adding team '$team' with role 'admin'..." -ForegroundColor Yellow
        $result = gh api `
            --method PUT `
            -H "Accept: application/vnd.github+json" `
            "/orgs/$org/teams/$team/repos/$org/$repo" `
            -f permission=admin 2>&1

        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] Team '$team' added with admin access." -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Could not add team '$team'`: $result" -ForegroundColor Red
        }
    }

    Write-Host "Finished $repo" -ForegroundColor Green
}

Write-Host "`n[DONE] Teams loop complete. All steps finished!" -ForegroundColor Green
Write-Host "Press any key to exit..." -ForegroundColor White
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")