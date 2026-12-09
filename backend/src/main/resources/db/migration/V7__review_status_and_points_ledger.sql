-- Feedback is approved or rejected by an automatic check. Older entries stay visible.
ALTER TABLE feedback
    ADD COLUMN review_status    VARCHAR(20) NOT NULL DEFAULT 'APPROVED'
        CHECK (review_status IN ('PENDING', 'APPROVED', 'REJECTED')),
    -- Hash of the one-time token that lets a guest claim the feedback later.
    ADD COLUMN claim_token_hash VARCHAR(64) UNIQUE;

-- Points ledger: the balance is the sum of the rows.
CREATE TABLE reward_transactions (
    id          UUID        PRIMARY KEY,
    user_id     UUID        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    company_id  UUID        NOT NULL REFERENCES companies (id),
    -- A feedback can create only one credit.
    feedback_id UUID        NOT NULL UNIQUE REFERENCES feedback (id),
    type        VARCHAR(20) NOT NULL CHECK (type = 'CREDIT'),
    points      INTEGER     NOT NULL,
    feedback_at TIMESTAMP WITH TIME ZONE NOT NULL
);
CREATE INDEX idx_reward_transactions_user ON reward_transactions (user_id);

-- Credit for feedback already sent by registered users: one per company and day.
INSERT INTO reward_transactions (id, user_id, company_id, feedback_id, type, points, feedback_at)
SELECT DISTINCT ON (user_id, company_id, (created_at AT TIME ZONE 'Europe/Zurich')::date)
       gen_random_uuid(), user_id, company_id, id, 'CREDIT', 10, created_at
FROM feedback
WHERE user_id IS NOT NULL
ORDER BY user_id, company_id, (created_at AT TIME ZONE 'Europe/Zurich')::date, created_at;
