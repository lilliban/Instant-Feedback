-- Name shown with a review, only when its author chose to. NULL = anonymous.
ALTER TABLE feedback ADD COLUMN author_name VARCHAR(100);
ALTER TABLE users ADD COLUMN show_name BOOLEAN NOT NULL DEFAULT FALSE;

-- Role BUSINESS owner: one account per company in the prototype.
CREATE TABLE business_members (
    company_id UUID PRIMARY KEY REFERENCES companies (id) ON DELETE CASCADE,
    user_id    UUID NOT NULL UNIQUE REFERENCES users (id) ON DELETE CASCADE
);
