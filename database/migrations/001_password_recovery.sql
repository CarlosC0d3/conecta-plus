-- Incremental and non-destructive migration for an existing Conecta+ PostgreSQL database.
BEGIN;
ALTER TABLE user_accounts ADD COLUMN IF NOT EXISTS recovery_hash varchar(64);
ALTER TABLE user_accounts ADD COLUMN IF NOT EXISTS recovery_expires_at timestamptz;
ALTER TABLE user_accounts ADD COLUMN IF NOT EXISTS recovery_requested_at timestamptz;
COMMIT;
