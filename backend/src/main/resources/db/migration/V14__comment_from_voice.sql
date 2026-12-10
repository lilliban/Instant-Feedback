-- True when the comment was spoken and turned into text. The audio is never stored.
ALTER TABLE feedback ADD COLUMN via_voice BOOLEAN NOT NULL DEFAULT FALSE;
