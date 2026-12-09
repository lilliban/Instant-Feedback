INSERT INTO categories (code, name) VALUES
    ('SUPERMARKET', 'Supermarket'), ('BANK', 'Bank'), ('PHARMACY', 'Pharmacy');

-- NULL category = standard question, used when a category has no set of its own.
ALTER TABLE feedback_questions
    ADD COLUMN category VARCHAR(50) REFERENCES categories (code);

-- Prototype wording, to be confirmed by the team.
INSERT INTO feedback_questions (id, category, position, text) VALUES
    ('00000000-0000-0000-0001-000000000001', 'SUPERMARKET', 1, 'How easy was it to find what you needed?'),
    ('00000000-0000-0000-0001-000000000002', 'SUPERMARKET', 2, 'How fresh were the products?'),
    ('00000000-0000-0000-0001-000000000003', 'SUPERMARKET', 3, 'How was the waiting time at the checkout?'),
    ('00000000-0000-0000-0001-000000000004', 'SUPERMARKET', 4, 'How friendly was the staff?'),
    ('00000000-0000-0000-0002-000000000001', 'RESTAURANT', 1, 'How did the food taste?'),
    ('00000000-0000-0000-0002-000000000002', 'RESTAURANT', 2, 'How was the waiting time?'),
    ('00000000-0000-0000-0002-000000000003', 'RESTAURANT', 3, 'How friendly was the staff?'),
    ('00000000-0000-0000-0002-000000000004', 'RESTAURANT', 4, 'How clean was the place?'),
    ('00000000-0000-0000-0003-000000000001', 'BANK', 1, 'How clear was the advice?'),
    ('00000000-0000-0000-0003-000000000002', 'BANK', 2, 'Did you get what you came for?'),
    ('00000000-0000-0000-0003-000000000003', 'BANK', 3, 'How was the waiting time?');
