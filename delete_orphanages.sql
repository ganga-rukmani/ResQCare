-- Keep only one orphanage and delete the rest
-- First delete related records, then orphanages

DELETE FROM orphanage_facilities 
WHERE orphanage_id NOT IN (
    SELECT id FROM (
        SELECT MIN(id) as id FROM orphanages
    ) AS temp
);

DELETE FROM donations 
WHERE orphanage_id NOT IN (
ELETE FROM orphanages 
WHERE id NOT IN (
    SELECT id FROM (
        SELECT MIN(id) as id FROM orphanages
    ) AS temp
);    SELECT id FROM (
        SELECT MIN(id) as id FROM orphanages
    ) AS temp
);

DELETE FROM reports 
WHERE orphanage_id NOT IN (
    SELECT id FROM (
        SELECT MIN(id) as id FROM orphanages
    ) AS temp
);

D
