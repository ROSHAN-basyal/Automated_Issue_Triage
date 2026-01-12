# Workflow Logic Reference

## Main Workflow Stages
- Intake: GitHub Trigger or Cron Trigger
- Preprocess: Normalize Issue -> Preprocess Text -> Compute Hash
- Persist: Prepare SQL Literals -> Upsert Issue Record
- Dedupe: Duplicate Detection -> Is Duplicate?
- Classification: Build Classification Prompt -> Classify Issue (LLM) -> Parse Classification
- Scoring: Score Priority
- Response: Generate Response Draft -> Refine Response (LLM) -> Post Comment
- GitHub Updates: Apply Labels (duplicate or non-duplicate)
- Logging: Issue logs inserted at preprocess, dedupe, classification, scoring, and response stages

## Duplicate Detection
- Exact hash match has highest priority.
- Similarity uses pg_trgm via `similarity(cleaned_body, input)`.
- Threshold controlled by `TRIAGE_SIMILARITY_THRESHOLD`.

## Priority Labels
- `p0` to `p3` derived from score bands in the `Score Priority` node.
- Labels applied as `priority/p0` etc.

## Error Workflow
- `Issue Triage - Error Handler` listens for errors and inserts into `triage.issue_errors`.

## Tables
- `triage.issues` stores normalized issue data and triage decisions.
- `triage.issue_logs` stores per-stage input/output/decision snapshots.
- `triage.issue_errors` stores error metadata.

