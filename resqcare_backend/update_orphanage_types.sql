-- Update existing orphanages to appropriate types based on their names
-- Run this SQL script in your database

-- Update orphanages that handle children (child care)
UPDATE orphanages 
SET type = 'orphanage' 
WHERE LOWER(name) LIKE '%child%' 
   OR LOWER(name) LIKE '%orphan%'
   OR LOWER(name) LIKE '%kid%'
   OR LOWER(name) LIKE '%children%';

-- Update orphanages that handle elderly (senior care)
UPDATE orphanages 
SET type = 'old_age_home' 
WHERE LOWER(name) LIKE '%old%' 
   OR LOWER(name) LIKE '%senior%'
   OR LOWER(name) LIKE '%elder%'
   OR LOWER(name) LIKE '%aged%';

-- If you want to manually set specific orphanages:
-- UPDATE orphanages SET type = 'orphanage' WHERE id = 1;
-- UPDATE orphanages SET type = 'old_age_home' WHERE id = 2;
-- UPDATE orphanages SET type = 'both' WHERE id = 3;
