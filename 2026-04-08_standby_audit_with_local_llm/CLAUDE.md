# Standby Storage Audit with Local LLM — 2026-04-08

## Goal

Use Google's Gemma 4 open-weight model running locally on an O2 cluster GPU to audit ~600 TiB of Standby storage (144 TiB Standby/collaborations + 457 TiB Standby/compute) and classify folders for deletion, move to Cold, or retention.

## Background

This is part of the broader storage cleanup initiative (see `../2026-03-26_storage_limit_fix/`). HMS IT (Jessica Pierce) asked us to review Standby data. Manually inspecting hundreds of TiB across many nested directories is infeasible for any individual — so we're leveraging a local LLM to do the initial triage.

## Approach — Phased

### Step 1: Deterministic metadata crawl (on transfer node)
Run a Python script on the transfer node (only place Standby is mounted) that:
1. Crawls the Standby storage directory tree via `os.scandir()`
2. Collects per-entry metadata: path, type, size, mtime/atime/ctime, owner, group, permissions, extension
3. Computes per-directory aggregates: recursive size, file count, extension distribution, date ranges, distinct owners, presence of README/docs
4. Stores everything in a portable **SQLite database** — one file, no dependencies, queryable

### Step 2: Scripted LLM classification (on compute node with GPU)
Test Gemma 4 in a non-agentic mode. Write scripts that:
1. Query the SQLite manifest to build classification prompts per directory
2. Send prompts to the locally-served Gemma 4 model via OpenAI-compatible API
3. Collect and aggregate the model's classification responses
4. Produce a summary report for PI review

The SQLite manifest is also available as a reference for the agent/LLM to query directly if it finds that helpful.

This tests the model's judgment on storage classification before investing in a full agentic setup.

### Phase 2: Agentic harness (if needed)
If scripted prompts prove too rigid — e.g., the model needs to drill into subdirectories, read file headers, or make multi-step decisions — upgrade to a full agentic harness (Claude Code via Ollama, Aider, OpenCode, or custom agent loop) where the model can invoke filesystem tools on its own.

## Model Setup

- **Model**: Gemma 4 E4B instruction-tuned (8B total / 4.5B active params) — fits on V100 32GB, good enough for structured classification
- **Fallback**: Gemma 4 26B A4B (MoE) if E4B classification quality is insufficient (needs A100 80GB)
- **Serving**: vLLM with OpenAI-compatible API endpoint (preferred for cluster use), or Ollama as a simpler alternative
- **Hardware**: V100 32GB GPU on O2 cluster via SLURM (current node has one). Scripts should be model-agnostic — easy to swap model via config.
- **Quantization**: BF16 (~16GB VRAM for E4B) or 8-bit (~9-12GB)
- **License**: Apache 2.0 — no restrictions

## Standby Storage Under Review

| Path | Size | Notes |
|------|------|-------|
| `/n/standby/hms/neurobio/datta/compute` | ~457 TiB | Some may be ready for Cold |
| Standby/collaborations (path TBD) | ~144 TiB | From research.files, not modified since June 2021 |

**Access constraint**: Standby storage is only accessible from the **transfer node**, not from compute nodes. The metadata crawl script must be run on the transfer node. LLM inference runs on a compute node with a GPU. These are separate steps.

## Classification Categories

For each folder/dataset, the model should classify into one of:
- **DELETE** — Data is redundant, obsolete, or trivially reproducible. Requires PI acknowledgment letter.
- **COLD** — Data has long-term archival value but no foreseeable need for quick access.
- **RETAIN** — Data is still relevant or may be needed on Standby.
- **NEEDS_HUMAN_REVIEW** — Model is uncertain; flag for manual inspection.

## Constraints

- Harvard retention policy: essential research records kept 7+ years after project end
- PI (Robert) must approve all deletions via signed acknowledgment
- HMS IT can bulk-delete once approval is received
- All classification outputs are recommendations — a human reviews before any action is taken

## Directory Structure

```
2026-04-08_standby_audit_with_local_llm/
├── CLAUDE.md              # This file
├── lab_notebook.md         # Progress log
├── scripts/                # Crawl, prompt, and analysis scripts
├── prompts/                # Prompt templates
├── results/                # Model outputs and aggregated reports
└── reports/                # Final reports for PI review
```
