ALTER TABLE user_settings ADD COLUMN learning_consent boolean NOT NULL DEFAULT false;
ALTER TABLE connection_requests ADD COLUMN requester_snapshot varchar(16000);
ALTER TABLE connection_requests ADD COLUMN recipient_snapshot varchar(16000);
ALTER TABLE connection_requests ADD COLUMN snapshot_at timestamp with time zone;
