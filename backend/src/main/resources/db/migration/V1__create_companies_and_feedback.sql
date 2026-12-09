-- Companies that can receive feedback.
CREATE TABLE companies (
    id          UUID PRIMARY KEY,
    name        VARCHAR(200) NOT NULL,
    category    VARCHAR(100) NOT NULL,
    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE INDEX idx_companies_name ON companies (LOWER(name));

-- Anonymous feedback. No user reference: the MVP does not require login.
-- idempotency_key is unique, so a repeated request creates no duplicate.
CREATE TABLE feedback (
    id               UUID PRIMARY KEY,
    company_id       UUID NOT NULL REFERENCES companies (id),
    stars            SMALLINT NOT NULL CHECK (stars BETWEEN 1 AND 5),
    comment          VARCHAR(500),
    idempotency_key  VARCHAR(100) NOT NULL UNIQUE,
    created_at       TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE INDEX idx_feedback_company ON feedback (company_id, created_at);
