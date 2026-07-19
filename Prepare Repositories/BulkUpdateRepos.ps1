param(
    [ValidateSet("All", "Branches", "Rulesets", "Teams")]
    [string]$Step = "All"
)

$baseDir = "C:\Users\melanie.wolf\source\repos"
$org = "Accenture-NEU"
$repos = @(
    "312826_AMS-Modules",
    "312826_Canvas",
    "312826_Canvas-Agents",
    "312826_Construct_VSCode",
    "312826_Control-Tower",
    "312826_DeveloperToolsAutomation",
    "312826_Enterprise-Memory",
    "312826_Enterprise-Memory-Cognee",
    "312826_Enterprise-Memory-Eval",
    "312826_Enterprise-Memory-Spikes",
    "312826_Framework",
    "312826_Guardrails",
    "312826_Infrastructure",
    "312826_Integration-Hub",
    "312826_Integration-Hub-Agents",
    "312826_Integration-Hub-Reverse-Agent",
    "312826_Marketplace",
    "312826_OPA",
    "312826_OPA-Management",
    "312826_OPA_Policies",
    "312826_SRE-KX",
    "312826_SRE_RunOps_Internal",
    "312826_TestAutomation",
    "312826_Tools",
    "312826_api-agent",
    "312826_architecture-security-poc",
    "312826_architecture_blueprints",
    "312826_assets",
    "312826_audit-lib",
    "312826_canvas-enterprise-memory",
    "312826_ci-cd",
    "312826_controlplane-api",
    "312826_controlplane-superadmin",
    "312826_controlplane-ui",
    "312826_events-producer",
    "312826_fde-tak",
    "312826_microsite",
    "312826_mkp-a2avalidator",
    "312826_mkp-agent-framework",
    "312826_mkp-api",
    "312826_mkp-branding-agent",
    "312826_mkp-code-compliance",
    "312826_mkp-code-structure",
    "312826_mkp-compliance-generation",
    "312826_mkp-containerregistry-mcp",
    "312826_mkp-databasemcp",
    "312826_mkp-db",
    "312826_mkp-devops-pipeline-migration-bot",
    "312826_mkp-gitlab",
    "312826_mkp-helmgenerator-agent",
    "312826_mkp-imagegenerator-agent",
    "312826_mkp-lang-translation-agent",
    "312826_mkp-mcp",
    "312826_mkp-objectstoremcp",
    "312826_mkp-responsible-ai",
    "312826_mkp-runagent",
    "312826_mkp-scmmcp",
    "312826_mkp-secretstoremcp",
    "312826_mkp-security-agent",
    "312826_mkp-superadmin-api",
    "312826_mkp-superadmin-ui",
    "312826_mkp-ui",
    "312826_mkp-vectormcp",
    "312826_mkp-velero",
    "312826_notifications-lib",
    "312826_pm-doc",
    "312826_sre-sec-and-gov-control-plane-api",
    "312826_sre-sec-and-gov-control-plane-audit-consumer",
    "312826_sre-sec-and-gov-control-plane-consumer",
    "312826_sre-sec-and-gov-control-plane-maintenance-jobs",
    "312826_sre-sec-and-gov-control-plane-otel-consumer",
    "312826_talent-aquisition",
    "312826_ump",
    "312826_ump-product-docs",
    "312826_ump-productmanagement",
    "312826_ump-ux"
)

# Create branches in each repository
if ($Step -eq "All" -or $Step -eq "Branches") {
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

Write-Host "`n[DONE] Branches loop complete." -ForegroundColor Green
if ($Step -eq "All") {
Write-Host "`n[DONE] Branches loop complete. Press any key to continue to rulesets..." -ForegroundColor White
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}
} else {
    Write-Host "[SKIPPED] Branches step (use -Step All|Branches to include)" -ForegroundColor Gray
}

# Apply rulesets to each repository via GitHub API
Write-Host "`n--- Applying rulesets to each repository ---" -ForegroundColor Magenta
if ($Step -eq "All" -or $Step -eq "Rulesets") {
$rulesetsDir = "$PSScriptRoot\Rulesets"
$rulesets = Get-ChildItem -Path $rulesetsDir -Filter *.json

foreach ($repo in $repos) {
    Write-Host "`nProcessing $repo..." -ForegroundColor Cyan

    # Fetch existing rulesets for this repo
    $existingRulesets = gh api `
        -H "Accept: application/vnd.github+json" `
        "/repos/$org/$repo/rulesets" 2>&1 | ConvertFrom-Json

    # Delete all existing rulesets first
    if ($existingRulesets -and $existingRulesets.Count -gt 0) {
        Write-Host "  Deleting existing rulesets..." -ForegroundColor Magenta
        foreach ($existing in $existingRulesets) {
            Write-Host "    Deleting ruleset '$($existing.name)' (id: $($existing.id))..." -ForegroundColor DarkYellow
            $deleteResult = gh api `
                --method DELETE `
                -H "Accept: application/vnd.github+json" `
                "/repos/$org/$repo/rulesets/$($existing.id)" 2>&1

            if ($LASTEXITCODE -eq 0) {
                Write-Host "    [OK] Ruleset '$($existing.name)' deleted." -ForegroundColor Green
            } else {
                Write-Host "    [WARN] Could not delete ruleset '$($existing.name)'`: $deleteResult" -ForegroundColor Yellow
            }
        }
    }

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

        try {
            # POST — create new ruleset (all old ones were deleted)
            Write-Host "  Creating ruleset '$($ruleset.BaseName)'..." -ForegroundColor Yellow
            $result = $payload | gh api `
                --method POST `
                -H "Accept: application/vnd.github+json" `
                "/repos/$org/$repo/rulesets" `
                --input - 2>&1

            if ($LASTEXITCODE -eq 0) {
                Write-Host "  [OK] Ruleset '$($ruleset.BaseName)' created successfully." -ForegroundColor Green
            } else {
                Write-Host "  [FAIL] Ruleset '$($ruleset.BaseName)' failed: $result" -ForegroundColor Red
            }
        } catch {
            Write-Host "  [ERROR] Exception creating '$($ruleset.BaseName)'`: $_" -ForegroundColor Red
        }
    }
    Write-Host "Finished $repo" -ForegroundColor Green
}

Write-Host "`n[DONE] Rulesets loop complete." -ForegroundColor Green
if ($Step -eq "All") {
Write-Host "`n[DONE] Rulesets loop complete. Press any key to continue to teams..." -ForegroundColor White
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}
} else {
    Write-Host "[SKIPPED] Rulesets step (use -Step All|Rulesets to include)" -ForegroundColor Gray
}

# Add teams to each repository
if ($Step -eq "All" -or $Step -eq "Teams") {
$writeTeams = @(
    "312826_engineering-mkpl_Write",
    "312826_engineering_Write",
    "312826_fdetak_Write",
    "312826_talent_Write",
    "312826_sre_Write",
    "312826_ump_Write",
    "312826_ump-pm_Write",
    "312826_pm_Write",
    "312826_srerunops_Write"
)
$adminTeams = @(
    "312826_devops_Maint"
)

$readTeams = @(
    "312826_ReInventionAI_Read"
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

        foreach ($team in $readTeams) {
        Write-Host "  Adding team '$team' with role 'read'..." -ForegroundColor Yellow
        $result = gh api `
            --method PUT `
            -H "Accept: application/vnd.github+json" `
            "/orgs/$org/teams/$team/repos/$org/$repo" `
            -f permission=pull 2>&1

        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] Team '$team' added with admin access." -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Could not add team '$team'`: $result" -ForegroundColor Red
        }
    }

    # Special-case: add marketplace admin team for mkp repositories
    if ($repo -like "312826_mkp*") {
        $mkpWrite = "312826_engineering-mkpl-appr_Write"
        Write-Host "  Adding team '$mkpWrite' with role 'write' (mkp repos)..." -ForegroundColor Yellow
        $result = gh api `
            --method PUT `
            -H "Accept: application/vnd.github+json" `
            "/orgs/$org/teams/$mkpWrite/repos/$org/$repo" `
            -f permission=push 2>&1

        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] Team '$mkpWrite' added with write access." -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Could not add team '$mkpWrite'`: $result" -ForegroundColor Red
        }

        $mkpAdmin = "312826_engineering-mkpl_Admin"
        Write-Host "  Adding team '$mkpAdmin' with role 'admin' (mkp repos)..." -ForegroundColor Yellow
        $result = gh api `
            --method PUT `
            -H "Accept: application/vnd.github+json" `
            "/orgs/$org/teams/$mkpAdmin/repos/$org/$repo" `
            -f permission=admin 2>&1

        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] Team '$mkpAdmin' added with admin access." -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Could not add team '$mkpAdmin'`: $result" -ForegroundColor Red
        }
    }

    Write-Host "Finished $repo" -ForegroundColor Green
}

Write-Host "`n[DONE] Teams loop complete. All steps finished!" -ForegroundColor Green
Write-Host "Press any key to exit..." -ForegroundColor White
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
} else {
    Write-Host "[SKIPPED] Teams step (use -Step All|Teams to include)" -ForegroundColor Gray
}