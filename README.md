# AI-Driven Open-Source Issue Triage and Automated Response System Using n8n

Start here: `Guide.md` contains the step-by-step setup and onboarding.

## Overview
This project delivers a fully automated GitHub issue triage pipeline using n8n. It ingests new issues, cleans and fingerprints content, detects duplicates, classifies with a local open-source LLM, scores priority deterministically, posts a tailored response, applies labels, and logs every major stage to a local PostgreSQL database.

## Architecture Summary
1. Issue detection via GitHub webhook or Cron polling.
2. Preprocessing and hashing for normalization and dedupe.
3. Duplicate detection using pg_trgm similarity and hash match.
4. LLM-based classification and urgency estimation (Ollama).
5. Deterministic priority scoring and label selection.
6. Automated response generation and GitHub updates.
7. Full stage-by-stage logging to PostgreSQL.
8. Error workflow logs failures to the database.

## Tech Stack
- n8n (workflow orchestration)
- PostgreSQL (audit logs and issue history)
- Ollama (local open-source LLM inference)
- GitHub API (issues, comments, labels)

## Project Layout
- `docker-compose.yml` - local stack for n8n, Postgres, and Ollama
- `.env.example` - environment defaults
- `Workflows_v2/Issue Triage - Main_v2.json` - main triage workflow (sanitized)
- `Workflows_v2/Issue Triage - Error Handler_V2.json` - error handler workflow (sanitized)
- `workflows/` - legacy exports (ignore)
- `sql/01-triage-schema.sql` - database schema
- `report.txt` - change log for major updates

## Notes on Sanitized Workflows
- The workflows in `Workflows_v2/` use example repo values (`example-org/example-repo`).
- Credentials are not embedded; you must assign GitHub and Postgres credentials after import.

## GitHub Trigger vs Cron Polling
- The main workflow includes both triggers.
- Enable the GitHub Trigger for instant webhook-based intake.
- Enable the Cron Trigger for scheduled polling.
- You can disable the trigger you do not need.

## Database and Logging
- All logs are written to the `triage.issue_logs` table.
- Issues are stored in `triage.issues` and are idempotent by repo/issue number.
- Error workflow logs into `triage.issue_errors`.

## Notes on Idempotency
- The workflow upserts by `(repo_full_name, issue_number)` and checks `processed_at`.
- Duplicate detection uses both hash and similarity for safety.

## Customization Ideas
- Adjust priority weights inside the `Score Priority` code node.
- Tune duplicate detection threshold in `.env`.
- Modify response templates in `Generate Response Draft`.

