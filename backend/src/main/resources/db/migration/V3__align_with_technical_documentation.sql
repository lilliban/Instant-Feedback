-- Categories. Provisional list: the documentation does not define one yet.
CREATE TABLE categories (
    code VARCHAR(50)  PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);
INSERT INTO categories (code, name) VALUES
    ('SHOP', 'Shop'), ('RESTAURANT', 'Restaurant'), ('OTHER', 'Other');

-- The map check confirms an address, so several companies can share one place id.
DROP INDEX uq_companies_external_place_id;

ALTER TABLE companies
    DROP COLUMN address,
    ADD COLUMN street              VARCHAR(200),
    ADD COLUMN postal_code         VARCHAR(20),
    ADD COLUMN city                VARCHAR(100),
    ADD COLUMN latitude            DOUBLE PRECISION,
    ADD COLUMN longitude           DOUBLE PRECISION,
    ADD COLUMN verification_status VARCHAR(20) NOT NULL DEFAULT 'USER_CREATED';

-- One standard set of questions for all companies (MVP).
CREATE TABLE feedback_questions (
    id        UUID         PRIMARY KEY,
    position  INTEGER      NOT NULL,
    text      VARCHAR(200) NOT NULL,
    is_active BOOLEAN      NOT NULL DEFAULT TRUE
);
-- Only this question appears in the documentation. The full set is still to be defined.
INSERT INTO feedback_questions (id, position, text)
VALUES ('00000000-0000-0000-0000-000000000001', 1, 'How was the service?');

CREATE TABLE feedback_answers (
    feedback_id UUID     NOT NULL REFERENCES feedback (id) ON DELETE CASCADE,
    question_id UUID     NOT NULL REFERENCES feedback_questions (id),
    stars       SMALLINT NOT NULL CHECK (stars BETWEEN 1 AND 5),
    PRIMARY KEY (feedback_id, question_id)
);
