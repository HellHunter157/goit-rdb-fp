CREATE SCHEMA IF NOT EXISTS pandemic;
USE pandemic;

SELECT COUNT(*) AS total_rows FROM infectious_cases;

DROP TABLE IF EXISTS infectious_cases_normalized;
DROP TABLE IF EXISTS entities;

CREATE TABLE entities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(255) NOT NULL,
    code VARCHAR(50)
);

INSERT INTO entities (entity, code)
SELECT DISTINCT Entity, Code FROM infectious_cases;

CREATE TABLE infectious_cases_normalized (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity_id INT NOT NULL,
    Year INT,
    Number_yaws FLOAT,
    polio_cases FLOAT,
    cases_guinea_worm FLOAT,
    Number_rabies FLOAT,
    Number_malaria FLOAT,
    Number_hiv FLOAT,
    Number_tuberculosis FLOAT,
    Number_smallpox FLOAT,
    Number_cholera_cases FLOAT,
    FOREIGN KEY (entity_id) REFERENCES entities(id)
);

INSERT INTO infectious_cases_normalized (entity_id, Year, Number_yaws, polio_cases, cases_guinea_worm, Number_rabies, Number_malaria, Number_hiv, Number_tuberculosis, Number_smallpox, Number_cholera_cases)
SELECT
    e.id,
    NULLIF(ic.Year, ''),
    NULLIF(ic.Number_yaws, ''),
    NULLIF(ic.polio_cases, ''),
    NULLIF(ic.cases_guinea_worm, ''),
    NULLIF(ic.Number_rabies, ''),
    NULLIF(ic.Number_malaria, ''),
    NULLIF(ic.Number_hiv, ''),
    NULLIF(ic.Number_tuberculosis, ''),
    NULLIF(ic.Number_smallpox, ''),
    NULLIF(ic.Number_cholera_cases, '')
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity AND (ic.Code = e.code OR (ic.Code IS NULL AND e.code IS NULL));

SELECT 'entities' AS table_name, COUNT(*) AS rows_count FROM entities
UNION ALL
SELECT 'infectious_cases_normalized', COUNT(*) FROM infectious_cases_normalized;

SELECT
    e.entity,
    e.code,
    AVG(n.Number_rabies) AS avg_rabies,
    MIN(n.Number_rabies) AS min_rabies,
    MAX(n.Number_rabies) AS max_rabies,
    SUM(n.Number_rabies) AS sum_rabies
FROM infectious_cases_normalized n
JOIN entities e ON n.entity_id = e.id
WHERE n.Number_rabies IS NOT NULL
GROUP BY e.entity, e.code
ORDER BY avg_rabies DESC
LIMIT 10;

SELECT
    Year,
    MAKEDATE(Year, 1)                                 AS year_start_date,
    CURDATE()                                         AS today,
    TIMESTAMPDIFF(YEAR, MAKEDATE(Year, 1), CURDATE()) AS year_diff
FROM infectious_cases_normalized
WHERE Year IS NOT NULL
LIMIT 10;

DROP FUNCTION IF EXISTS year_diff_from_year;

DELIMITER //
CREATE FUNCTION year_diff_from_year(input_year INT)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(YEAR, MAKEDATE(input_year, 1), CURDATE());
END //
DELIMITER ;

SELECT
    Year,
    year_diff_from_year(Year) AS years_passed
FROM infectious_cases_normalized
WHERE Year IS NOT NULL
LIMIT 10;