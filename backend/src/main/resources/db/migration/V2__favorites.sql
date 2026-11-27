CREATE TABLE favorites (
 id uuid PRIMARY KEY,
 owner_id uuid NOT NULL REFERENCES user_accounts(id),
 target_id uuid NOT NULL REFERENCES user_accounts(id),
 CONSTRAINT favorites_unique UNIQUE(owner_id,target_id),
 CONSTRAINT favorites_not_self CHECK(owner_id <> target_id)
);
CREATE INDEX favorites_owner_idx ON favorites(owner_id);
