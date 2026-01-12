# Setup Guide

This guide walks you through the full setup for the n8n issue triage system. Follow the steps in order.

## 1) Prerequisites
- Docker Desktop running
- Git installed
- A GitHub personal access token (PAT) with `repo` scope for private repos
- n8n reachable at `http://localhost:5678`

## 2) Configure environment
1. Copy `.env.example` to `.env`.
2. Update values as needed:
   - `GITHUB_OWNER`, `GITHUB_REPO`
   - `OLLAMA_BASE_URL`, `TRIAGE_MODEL`
   - `TRIAGE_SIMILARITY_THRESHOLD`, `REPO_IMPORTANCE`

## 3) Start the services
```powershell
docker compose up -d
```

## 4) Pull the LLM model
```powershell
docker exec -it <ollama-container> ollama pull llama3.1:8b
```
Tip: run `docker ps` to find the Ollama container name.

## 5) Create credentials in n8n
Create these credentials in n8n before importing the workflows:
- GitHub API credential (use your PAT)
- Postgres credential:
  - Host: `postgres`
  - Database: `n8n`
  - User/Password: from `.env`

## 6) Import workflows (use Workflows_v2)
1. In n8n, choose Import → File.
2. Import:
   - `Workflows_v2/Issue Triage - Main_v2.json`
   - `Workflows_v2/Issue Triage - Error Handler_V2.json`
3. Ignore the `workflows/` directory (legacy exports).

## 7) Assign credentials
Open each workflow and assign the credentials to:
- GitHub nodes
- Postgres nodes

## 8) Set repo values
The sanitized workflows use example values (`example-org/example-repo`).
Update them to your repo using one of these options:
- Replace the values in the nodes directly, or
- Use environment variables and expressions (recommended)

Check these areas:
- `List Issues (HTTP)` URL
- Any code nodes that fall back to `example-org/example-repo`

## 9) Choose your trigger
- For local setups, Cron polling is simplest.
- If you have a public domain and webhook support, enable the GitHub Trigger.

Only one trigger should be active at a time.

## 10) Activate workflows
1. Activate the main workflow.
2. In n8n settings, set the error workflow as the global error handler.

## 11) Verify the workflow
1. Create a test issue in your repo.
2. Confirm:
   - Labels are applied
   - A comment is posted
   - Logs are written to `triage.issue_logs`
3. If something fails, check `triage.issue_errors`.

