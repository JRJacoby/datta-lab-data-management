# Storage Limit Fix — 2026-03-26

## Context

The Datta lab has two concurrent storage management tasks:

### Task 1: Active storage over threshold
- **Path**: `/n/groups/datta` (also: `collaborations/Neurobio/DattaLab`, `collaborations/Neurobio/DattaPrivate`)
- **Current usage**: 720.71 TiB
- **Threshold**: 710.60 TiB
- **Overage**: ~10 TiB
- **Risk**: Researchers and instruments may be unable to write data
- **Action needed**: Identify data to move from Active to Standby storage
- **Status**: Weekly reminder emails since at least 2025-03-10 (`vast_advisory_violated`)

### Task 2: HMS IT cleanup request (Jessica Pierce)
HMS IT Research Data Management is running a data cleanup and lifecycle optimization initiative. They've asked us to review:

- **~144 TiB on Standby/collaborations** (from research.files folder; not modified since June 2021) — review for deletion or move to Cold
- **~457 TiB on Standby/compute** — review for move to Cold

Freeing Standby space enables moving Active data down to Standby.

## Storage tier summary

| Tier | Purpose | Paths |
|------|---------|-------|
| Active (O2) | Hot compute storage | `/n/groups/datta` |
| Active (research.files) | Hot file storage | `collaborations/Neurobio/DattaLab`, `DattaPrivate` |
| Standby/compute | Warm storage | ~457 TiB current |
| Standby/collaborations | Warm storage | ~144 TiB current (stale since 2021-06) |
| Cold | Archive | Long-term, infrequent access |

## Key constraints

- **Harvard retention policy**: Essential research records must be retained for at least 7 years after end of the research project/activity.
- **PI approval required for deletions**: HMS IT can bulk-delete, but PI must sign a written acknowledgment.
- **Snapshot recovery window**: Deleted data recoverable from snapshots for 21 days only.
- **Cold storage**: Review HMS IT "Cold Storage" section and "Guidance for Cold Storage" article before moving data.

## Resources

- **Starfish Zone dashboard**: File/folder size, last modified/accessed dates, ownership by HMS ID
- **HMS IT contact**: rdmhelp@hms.harvard.edu
- **Jessica Pierce**: HMS IT Assistant Director, Research Data Management (initiated cleanup request)
- **Active Compute Request Form**: For requesting additional active storage if needed
- **Existing utility**: `../rsync_with_permission_check.sh` — rsync wrapper that pre-checks permissions before moving data

## Goals

1. Audit Active storage to identify what can move to Standby (need to free ~10+ TiB)
2. Audit Standby/collaborations (~144 TiB) — identify what to delete vs. move to Cold
3. Audit Standby/compute (~457 TiB) — identify what to move to Cold
4. Produce actionable lists/reports for PI review and approval
5. Draft PI acknowledgment letter if bulk deletion is warranted
6. Coordinate with HMS IT on execution of moves/deletions

## Approach

- Use Starfish dashboard and filesystem queries (find, du, stat) to characterize data
- Prioritize by: last modified date, last accessed date, size, ownership, project status
- Document findings as structured reports that PI can review and approve
- Keep all analysis scripts and outputs in this directory
- Append progress, findings, and decisions to `lab_notebook.md` as work proceeds
