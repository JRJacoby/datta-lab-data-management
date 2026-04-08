# Storage Limit Fix — Lab Notebook

## 2026-03-25

### Initial setup
- Created project folder `2026-03-26_storage_limit_fix/` and CLAUDE.md with goals and context.
- Two concurrent tasks:
  1. Active storage (`/n/groups/datta`) at 720.71 TiB, need to get below 710.60 TiB threshold.
  2. HMS IT cleanup request from Jessica Pierce — review ~144 TiB Standby/collaborations and ~457 TiB Standby/compute for deletion or move to Cold.

### Tim's move_to_standby folder
- Ran a Claude agent to summarize the contents of Tim's `move_to_standby` folder.
- Checked with Bob (PI) — he confirmed the data is relevant to their current work.
- **Decision: Do not touch Tim's move_to_standby folder.**
