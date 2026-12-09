-- Address and map place id come from the map check when a company is added.
-- Both are nullable so that companies created before this migration stay valid.
ALTER TABLE companies
    ADD COLUMN address           VARCHAR(300),
    ADD COLUMN external_place_id VARCHAR(200);

-- The same place from the map provider must not be stored twice.
CREATE UNIQUE INDEX uq_companies_external_place_id
    ON companies (external_place_id)
    WHERE external_place_id IS NOT NULL;
