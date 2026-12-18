# SQLite v1 proposal

Single local profile. Enable foreign keys per connection. Every child key below is prefixed by player_id referencing player_profile. Store amounts as integers and timestamps in UTC.

| Table | Key after profile | Other fields |
| --- | --- | --- |
| player_profile | player_id alone | coins, total_xp, created_at |
| level_progress | level_id | status, stars, attempts, best_time_ms |
| active_session | mode | level_id, seed, schema_version, generator_version, revision, snapshot_json |
| wallet_transactions | transaction_id | amount, reason, created_at |
| achievements | achievement_id | progress, unlocked_at |
| daily_challenges | challenge_date | seed, generator_version, status |
| inventory | item_id | item_type, unlocked_at |
| statistics | profile alone | total_moves, levels_completed, play_time_ms, hints_used |

Snapshot includes puzzle definition, placements, tray, orientations, history, counts and status. Validate on restore. Preserve unreadable saves for recovery. Use distinct stable transaction IDs for first clear, first three stars and daily date. Insert once and update balance, progression and snapshot in the same transaction. Reject negative balances. Store preferences separately.

Version database and snapshots independently. Apply ordered migrations in a transaction, validate foreign keys and balances, then advance the version. Roll back on error. Test upgrades from every shipped version and refuse destructive downgrade.
