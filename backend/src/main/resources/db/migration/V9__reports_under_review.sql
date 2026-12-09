-- A feedback with enough reports is hidden until the moderation decides.
ALTER TABLE feedback DROP CONSTRAINT IF EXISTS feedback_review_status_check;
ALTER TABLE feedback
    ADD CONSTRAINT feedback_review_status_check
        CHECK (review_status IN ('PENDING', 'APPROVED', 'REJECTED', 'UNDER_REVIEW'));

-- One report for each reporter and feedback. The reporter is an account or a device,
-- stored only as a key, never as an email or a name.
CREATE TABLE feedback_reports (
    id           UUID        PRIMARY KEY,
    feedback_id  UUID        NOT NULL REFERENCES feedback (id) ON DELETE CASCADE,
    reporter_key VARCHAR(80) NOT NULL,
    reason       VARCHAR(20) NOT NULL CHECK (reason IN ('SPAM', 'OFFENSIVE', 'FALSE_CONTENT', 'OTHER')),
    created_at   TIMESTAMP WITH TIME ZONE NOT NULL,
    UNIQUE (feedback_id, reporter_key)
);
