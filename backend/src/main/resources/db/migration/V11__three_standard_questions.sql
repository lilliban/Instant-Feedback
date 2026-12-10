-- One standard set of three questions for all companies (MVP).
-- Old questions are switched off, not deleted: sent feedbacks still point to them.
UPDATE feedback_questions SET is_active = FALSE;

INSERT INTO feedback_questions (id, position, text) VALUES
    ('00000000-0000-0000-0004-000000000001', 1,
     'Overall satisfaction: How satisfied were you with your overall experience?'),
    ('00000000-0000-0000-0004-000000000002', 2,
     'Quality: How would you rate the quality of the product or service?'),
    ('00000000-0000-0000-0004-000000000003', 3,
     'How likely are you to recommend our services to a friend?');
