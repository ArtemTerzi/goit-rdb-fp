SELECT COUNT(*) AS quantity
FROM infectious_cases;

CREATE TABLE entities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(255),
    code VARCHAR(50)
);

INSERT INTO entities (entity, code)
SELECT DISTINCT Entity, Code
FROM infectious_cases;

CREATE TABLE cases (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity_id INT,
    year INT,
    number_rabies VARCHAR(50),
    FOREIGN KEY (entity_id) REFERENCES entities(id)
);

INSERT INTO cases (entity_id, year, number_rabies)
SELECT 
    e.id,
    ic.Year,
    ic.Number_rabies
FROM infectious_cases ic
JOIN entities e 
    ON ic.Entity = e.entity 
   AND ic.Code = e.code;

SELECT 
    e.entity,
    e.code,
    AVG(CAST(c.number_rabies AS DECIMAL(10,2))) AS avg_rabies,
    MIN(CAST(c.number_rabies AS DECIMAL(10,2))) AS min_rabies,
    MAX(CAST(c.number_rabies AS DECIMAL(10,2))) AS max_rabies,
    SUM(CAST(c.number_rabies AS DECIMAL(10,2))) AS sum_rabies
FROM cases c
JOIN entities e ON c.entity_id = e.id
WHERE 
    c.number_rabies IS NOT NULL
    AND c.number_rabies <> ''
GROUP BY 
    e.entity, e.code
ORDER BY avg_rabies DESC
LIMIT 10;

SELECT 
    year,
    STR_TO_DATE(CONCAT(year, '-01-01'), '%Y-%m-%d') AS start_of_year,
    CURDATE() AS curr_date,
    TIMESTAMPDIFF(YEAR, 
        STR_TO_DATE(CONCAT(year, '-01-01'), '%Y-%m-%d'),
        CURDATE()
    ) AS year_diff
FROM cases;

DELIMITER //

CREATE FUNCTION fn_year_diff(input_year INT)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(
        YEAR,
        STR_TO_DATE(CONCAT(input_year, '-01-01'), '%Y-%m-%d'),
        CURDATE()
    );
END //

DELIMITER ;

SELECT 
    year,
    fn_year_diff(year) AS year_diff
FROM cases;