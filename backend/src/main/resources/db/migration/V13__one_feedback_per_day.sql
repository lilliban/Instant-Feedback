-- Recognises a repeated feedback from the same phone. The value is a hash of the
-- device id and the company, so it does not link a guest across companies.
ALTER TABLE feedback ADD COLUMN device_hash VARCHAR(64);

CREATE INDEX idx_feedback_company_created ON feedback (company_id, created_at);
