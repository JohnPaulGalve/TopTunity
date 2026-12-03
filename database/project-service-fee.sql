-- Store the platform fee rate with each project contract. Run after contracts.sql.
-- Existing active contracts receive the current rate the first time settings change
-- or their project-specific rate is calculated.
ALTER TABLE projects
  ADD COLUMN IF NOT EXISTS service_fee_percent TINYINT UNSIGNED NULL DEFAULT NULL;
