# How to provide new repositories
- [Create new Repository](https://github.com/accenture-issue-ops/GitHub-SelfService/issues/new?template=060-Repo-Create.yml)
- AIR Id: 312826
- Organization: Accenture-NEU
New repository is available directly. 
You can directly proceed with next step.

# Add initial files to main branch of the new repositories
If you have to setup multiple repositories, clone them to your local machine and open all new repositories and this one in VSC workspace.
Ask Copilot to create Codeowner files for each repository and to create a Readme file for all of them.
Afterwards push changes to the server

## Readme
Pattern for Readme file: [[DRAFT_README]]

## Codeowner
Codeowners are the approvers of PRs. - In general we open all repositories to all people in RIAI. But only the codeowners are allowed to approve PRs.
With the singe repos we have the codeowners addressed on top level of the repos.
- Canvas team: 312826_Canv-appr_Write
- Connector team: 312826_Cnct-appr_Write
- Control Tower team: 312826_CTwr-appr_Write
- Enterprise Memory team: 312826_EnMe-appr_Write
- Integration Hub team: 312826_IHub-appr_Write
- Tool team: 312826_Tool-appr_Write
- Marketplace team: 312826_engineering-mkpl-appr_Write
- DevOps team: 312826_devops_Write
- SRE team: 312826_sre_Write
- UMP team: 312826_ump-appr_Write
- PM team: 312826_pm_Write
For DevOps and SRE we don't have a dedicated approver team.

# Configure Repository

## BulkUpdateRepos.ps1
On top of the script you have to modify the repository/repositories you like to setup.
The script:
- Creates branches (`release` from `main`, `dev` from `release`) and pushes them to the remote.
- Sets the default branch to `dev`.
- Applies rulesets from local JSON files to each repository (with upsert logic).
- Adds teams with `write` and `admin` permissions to each repository.
- Pauses for user confirmation between each major step. - Review that one step was successful, do changes if required and proceed then.

## Review and adding Codeowner team
Open repositories in GH and review them. Manually add the Codeowner team if required. (You will recognize it by reviewing the codeowner files. - It will show you that it's invalid if the group has not write permission to the repo).