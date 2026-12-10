-- German texts for categories and questions. The app sends Accept-Language;
-- "de" gets these texts, everything else gets the English ones.
-- Prototype wording, to be checked by a German speaker.
ALTER TABLE categories ADD COLUMN name_de VARCHAR(100);
ALTER TABLE feedback_questions ADD COLUMN text_de VARCHAR(500);

UPDATE categories SET name_de = CASE code
    WHEN 'SHOP' THEN 'Geschäft'
    WHEN 'RESTAURANT' THEN 'Restaurant'
    WHEN 'OTHER' THEN 'Andere'
    WHEN 'SUPERMARKET' THEN 'Supermarkt'
    WHEN 'BANK' THEN 'Bank'
    WHEN 'PHARMACY' THEN 'Apotheke'
    WHEN 'HAIRDRESSER' THEN 'Coiffeur'
END;

UPDATE feedback_questions SET text_de =
    'Gesamtzufriedenheit: Wie zufrieden warst du insgesamt mit deinem Erlebnis?'
    WHERE id = '00000000-0000-0000-0004-000000000001';
UPDATE feedback_questions SET text_de =
    'Qualität: Wie würdest du die Qualität des Produkts oder der Dienstleistung bewerten?'
    WHERE id = '00000000-0000-0000-0004-000000000002';
UPDATE feedback_questions SET text_de =
    'Wie wahrscheinlich ist es, dass du uns einem Freund weiterempfiehlst?'
    WHERE id = '00000000-0000-0000-0004-000000000003';
