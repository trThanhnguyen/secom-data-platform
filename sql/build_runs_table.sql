CREATE TABLE runs (
	id integer PRIMARY KEY,
	passed bool,
	run_ts timestamp 
);

CREATE TEMP TABLE staging_table (
	id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	pass int,
	raw_date text
);

COPY staging_table (pass, raw_date)
FROM 'path/to/secom_data/secom_labels.data'
WITH (FORMAT CSV, DELIMITER ' ');

INSERT INTO runs (id, passed, run_ts)
SELECT 
	id,
	CASE pass
		WHEN -1 THEN TRUE
		WHEN 1 THEN FALSE
	END,
	TO_TIMESTAMP(raw_date, 'DD/MM/YYYY HH24:MI:SS')::timestamp
FROM staging_table;

DROP TABLE staging_table;

-- SELECT * FROM RUNS

/* Test pass
SELECT id, passed
FROM runs
WHERE passed = true;

>> Total rows: 1463
*/

/* Test fail
SELECT id, passed 
FROM runs
WHERE NOT passed;

>> Total rows: 104
*/

-- First timestamp
SELECT id, run_ts
FROM runs
ORDER BY run_ts ASC
LIMIT 1;
-- 2008-07-19 11:55:00

-- Last timestamp
SELECT id, run_ts
FROM runs
ORDER BY run_ts DESC
LIMIT 1;
-- 2008-10-17 06:07:00
