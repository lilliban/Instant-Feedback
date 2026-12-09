CREATE TABLE users (
    id            UUID         PRIMARY KEY,
    email         VARCHAR(200) NOT NULL UNIQUE,
    display_name  VARCHAR(100) NOT NULL,
    password_hash VARCHAR(200) NOT NULL,
    created_at    TIMESTAMPTZ  NOT NULL
);

-- Only a hash of the session token is stored.
CREATE TABLE sessions (
    token_hash VARCHAR(64) PRIMARY KEY,
    user_id    UUID        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    expires_at TIMESTAMPTZ NOT NULL
);

-- NULL = anonymous feedback. The author is never part of the public response.
ALTER TABLE feedback ADD COLUMN user_id UUID REFERENCES users (id) ON DELETE SET NULL;
CREATE INDEX idx_feedback_user ON feedback (user_id);

CREATE TABLE redemptions (
    id           UUID        PRIMARY KEY,
    user_id      UUID        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    reward_code  VARCHAR(50) NOT NULL,
    points       INTEGER     NOT NULL,
    voucher_code VARCHAR(50) NOT NULL UNIQUE,
    created_at   TIMESTAMPTZ NOT NULL
);
