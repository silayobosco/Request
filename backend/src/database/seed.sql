-- Seed some sample vendors around Makumbusho, Dar es Salaam
-- Makumbusho center approx: Longitude 39.2435, Latitude -6.7725

INSERT INTO vendors (name, phone_number, category, status, location)
VALUES 
    ('Makumbusho Gas Point', '+255700000001', 'gas_cylinder', 'ACTIVE', ST_SetSRID(ST_Point(39.2450, -6.7750), 4326)),
    ('Kijitonyama Hardware', '+255700000002', 'construction', 'ACTIVE', ST_SetSRID(ST_Point(39.2400, -6.7700), 4326)),
    ('Mwenge Supermarket', '+255700000003', 'grocery', 'ACTIVE', ST_SetSRID(ST_Point(39.2500, -6.7800), 4326)),
    ('Sinza Electronics', '+255700000004', 'electronics', 'ACTIVE', ST_SetSRID(ST_Point(39.2300, -6.7850), 4326));

-- Verify
SELECT name, category, status, ST_AsText(location) FROM vendors;
