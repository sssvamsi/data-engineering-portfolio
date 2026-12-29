/*
Project: Streaming Audience Analytics
Author: Vamsi Athota
Database: SQLite
Module: NULL Handling and Aggregations

Objective:
Understand how missing values affect aggregate
functions, average watch time and business KPIs.

Concepts Covered:
- NULL handling
- IS NULL
- COUNT(*)
- COUNT(column)
- AVG()
- COALESCE()
- Missing data analysis
- Business KPI interpretation
*/

-- STEP-1: Prepare the data

DROP TABLE IF EXISTS day_02_viewing_sessions;

CREATE TABLE day_02_viewing_sessions (
    session_id INTEGER PRIMARY KEY,
    watch_day INTEGER,
    viewer_id TEXT,
    network TEXT,
    watch_minutes INTEGER
);

INSERT INTO day_02_viewing_sessions VALUES
(1, 1, 'A', 'X', 10),
(2, 1, 'B', 'X', 20),
(3, 2, 'B', 'X', 15),
(4, 2, 'C', 'Y', NULL),
(5, 3, 'A', 'Y', 30),
(6, 3, 'C', 'Y', 0);

SELECT *
FROM day_02_viewing_sessions;


-- STEP-2: Compare counts

SELECT
    COUNT(*) AS total_sessions,
    COUNT(watch_minutes) AS known_durations
FROM day_02_viewing_sessions;
-- Expected output: 6, 5

/*
Question: Why are the two counts different?

COUNT(*) counts all rows, including rows with NULL values.
COUNT(watch_minutes) counts only non-NULL values.
Session ID 4 has a NULL duration, resulting in a difference of 1.
*/


-- STEP-3: Find missing and zero values

-- Find sessions with missing watch durations
SELECT *
FROM day_02_viewing_sessions
WHERE watch_minutes IS NULL;
-- Expected output: Session ID 4

-- Find sessions with zero watch duration
SELECT *
FROM day_02_viewing_sessions
WHERE watch_minutes = 0;
-- Expected output: Session ID 6


-- STEP-4: Compare averages

SELECT
    AVG(watch_minutes) AS original_average,
    AVG(COALESCE(watch_minutes, 0)) AS adjusted_average
FROM day_02_viewing_sessions;
-- Expected output: 15, 12.5

/*
Questions:

1. Why are the averages different?

AVG(watch_minutes) ignores NULL values.
AVG(COALESCE(watch_minutes, 0)) replaces NULL with zero,
increasing the denominator from 5 to 6.

2. Which average would you present to a business stakeholder?

I would present the average known duration of 15 minutes
alongside the missing duration count.

A missing duration does not necessarily mean zero watch time.
I would replace NULL with zero only if the business rules
explicitly define missing durations as zero.
*/


-- STEP-5: Business challenge

/*
Write a query that returns these four columns in a single row.

- Total sessions
- Known durations
- Missing durations
- Average known duration
*/

SELECT
    COUNT(*) AS total_sessions,
    COUNT(watch_minutes) AS known_durations,
    COUNT(*) - COUNT(watch_minutes) AS missing_durations,
    AVG(watch_minutes) AS average_known_duration
FROM day_02_viewing_sessions;
-- Expected output: 6, 5, 1, 15


-- Business Question

/*
Why did the average watch time decrease after replacing
missing values with zero?

The recorded total watch time remains 75 minutes,
but the denominator changes.

Excluding NULL:
75 / 5 = 15 minutes

Replacing NULL with zero:
75 / 6 = 12.5 minutes

Business Recommendation:
Report the known-duration average alongside the missing
duration count unless the business defines missing as zero.

Today's Takeaway:
How you handle missing data can change a business KPI
without changing the recorded total watch time.
*/