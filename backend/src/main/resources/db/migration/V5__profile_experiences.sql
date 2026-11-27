CREATE TABLE profile_experiences (
    profile_id uuid NOT NULL REFERENCES profiles(id),
    experience varchar(160) NOT NULL,
    PRIMARY KEY (profile_id, experience)
);
