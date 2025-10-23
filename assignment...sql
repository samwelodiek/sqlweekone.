-- Create Village_location table
CREATE TABLE Village_location (
    village VARCHAR(100) PRIMARY KEY,
    district VARCHAR(100),
    region VARCHAR(100),
    latitude DECIMAL(10, 6),
    longitude DECIMAL(10, 6),
    population INT
);

-- Create Beneficiary_Partner_Data table
CREATE TABLE Beneficiary_Partner_Data (
    partner_id INT PRIMARY KEY,
    partner VARCHAR(100),
    village VARCHAR(100),
    beneficiaries INT,
    beneficiary_type VARCHAR(50),
    FOREIGN KEY (village) REFERENCES Village_location(village)
);

-- Create Jurisdiction_Hierarchy table
CREATE TABLE Jurisdiction_Hierarchy (
    village VARCHAR(100),
    district VARCHAR(100),
    region VARCHAR(100),
    PRIMARY KEY (village, district, region),
    FOREIGN KEY (village) REFERENCES Village_location(village)
);

-- Insert sample data into Village_location
INSERT INTO Village_location VALUES 
('Village_A', 'District_1', 'Region_A', 2.5, 45.3, 10000),
('Village_B', 'District_1', 'Region_A', 2.6, 45.4, 15000),
('Village_C', 'District_2', 'Region_B', 3.1, 46.0, 12000),
('Village_D', 'District_2', 'Region_B', 3.2, 46.1, 8000),
('Village_E', 'District_3', 'Region_C', 4.1, 47.0, 20000);

-- Insert sample data into Jurisdiction_Hierarchy
INSERT INTO Jurisdiction_Hierarchy VALUES 
('Village_A', 'District_1', 'Region_A'),
('Village_B', 'District_1', 'Region_A'),
('Village_C', 'District_2', 'Region_B'),
('Village_D', 'District_2', 'Region_B'),
('Village_E', 'District_3', 'Region_C');

-- Insert sample data into Beneficiary_Partner_Data
INSERT INTO Beneficiary_Partner_Data VALUES 
(1, 'Partner_X', 'Village_A', 100, 'HH'),
(2, 'Partner_X', 'Village_B', 150, 'Individual'),
(3, 'Partner_Y', 'Village_C', 200, 'HH'),
(4, 'Partner_Y', 'Village_D', 50, 'Individual'),
(5, 'Partner_Z', 'Village_E', 300, 'HH'),
(6, 'Partner_X', 'Village_C', 75, 'HH');

-- Create District_summary View
CREATE VIEW District_summary AS
SELECT 
    jh.district AS "District Name",
    jh.region AS "Region Name",
    SUM(CASE 
            WHEN bpd.beneficiary_type = 'HH' THEN bpd.beneficiaries * 6 
            ELSE bpd.beneficiaries 
        END) AS "No. of Individual Beneficiaries",
    ROUND(
        (SUM(CASE 
                WHEN bpd.beneficiary_type = 'HH' THEN bpd.beneficiaries * 6 
                ELSE bpd.beneficiaries 
            END) * 100.0 / NULLIF(SUM(vl.population), 0)),
        2
    ) AS "Beneficiaries % of District Population"
FROM Jurisdiction_Hierarchy jh
JOIN Beneficiary_Partner_Data bpd ON jh.village = bpd.village
JOIN Village_location vl ON jh.village = vl.village
GROUP BY jh.district, jh.region;

-- Create Partner_summary View
CREATE VIEW Partner_summary AS
SELECT 
    bpd.partner AS "Partner Name",
    COUNT(DISTINCT bpd.village) AS "No. of Villages reached by partner",
    COUNT(DISTINCT jh.district) AS "No. of Districts reached by partner"
FROM Beneficiary_Partner_Data bpd
JOIN Jurisdiction_Hierarchy jh ON bpd.village = jh.village
GROUP BY bpd.partner;

-- Query the summary tables to verify results
SELECT '=== District Summary ===' AS '';
SELECT * FROM District_summary;

SELECT '=== Partner Summary ===' AS '';
SELECT * FROM Partner_summary;