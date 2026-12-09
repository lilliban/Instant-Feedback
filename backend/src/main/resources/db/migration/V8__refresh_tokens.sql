-- Only the hash of a refresh token is stored. Each one can be used once.
CREATE TABLE refresh_tokens (
    token_hash VARCHAR(64) PRIMARY KEY,
    user_id    UUID        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL
);

-- End the long sessions of the previous version.
DELETE FROM sessions;
