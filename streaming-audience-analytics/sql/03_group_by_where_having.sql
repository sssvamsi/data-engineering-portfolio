/*
Project: Streaming Audience Analytics
Author: Vamsi Athota
Database: SQLite
Module: Grouping and Filtering Aggregated Data

Objective:
Analyze streaming session data by network and viewer
to calculate audience engagement metrics, understand
changes in data grain, and evaluate the impact of
filtering on business KPIs.

Concepts Covered:
- GROUP BY
- WHERE vs HAVING
- SUM(), COUNT(), AVG(), MAX(), MIN()
- COUNT(DISTINCT)
- ORDER BY
- Data Grain and Aggregation
- Row-level and Group-level Filtering
- Business KPI Interpretation
*/

-- Prepare the data
DROP TABLE IF EXISTS sessions;

CREATE TABLE sessions (
    id INTEGER,
    day INTEGER,
    viewer TEXT,
    network TEXT,
    minutes INTEGER
);

INSERT INTO sessions VALUES
    (1, 1, 'A', 'X', 10),
    (2, 1, 'B', 'X', 20),
    (3, 2, 'B', 'X', 15),
    (4, 2, 'C', 'Y', NULL),
    (5, 3, 'A', 'Y', 30),
    (6, 3, 'C', 'Y', 0);

SELECT *
FROM sessions;


-- A. GROUP BY
-- Business question: How many total minutes were watched on each network?

SELECT
    network,
    SUM(minutes) AS total_watch_minutes
FROM sessions
GROUP BY network;

-- Expected output: X = 45, Y = 30

/*
Note:
Grain changes after aggregation.

- Before grouping: One row per session.
- After grouping: One row per network.
*/


-- B. WHERE
-- Business question: What are the total watch minutes
-- for each network, considering only positive watch durations?

SELECT
    network,
    SUM(minutes) AS total_watch_minutes
FROM sessions
WHERE minutes > 0
GROUP BY network;

-- Expected output: X = 45, Y = 30

/*
Note:
Sessions 4 and 6 are excluded before aggregation
because NULL and 0 do not satisfy minutes > 0.
*/


-- C. HAVING
-- Business question: Which networks have more than 35 total watch minutes?

SELECT
    network,
    SUM(minutes) AS total_watch_minutes
FROM sessions
GROUP BY network
HAVING SUM(minutes) > 35;

-- Expected output: X = 45


-- Task 1 - Basic Aggregation
-- Question: Calculate the total watch minutes for each network.

SELECT
    network,
    SUM(minutes) AS total_watch_minutes
FROM sessions
GROUP BY network;

-- Expected output: X = 45, Y = 30


-- Task 2 - Multiple Aggregations

/*
For each network, calculate the following:
- Total sessions
- Unique viewers
- Total watch minutes
- Average watch minutes
- Maximum watch minutes
- Minimum watch minutes
*/

SELECT
    network,
    COUNT(*) AS total_sessions,
    COUNT(DISTINCT viewer) AS unique_viewers,
    SUM(minutes) AS total_watch_minutes,
    AVG(minutes) AS avg_watch_minutes,
    MAX(minutes) AS max_watch_minutes,
    MIN(minutes) AS min_watch_minutes
FROM sessions
GROUP BY network;

/*
Expected output:
Network X: 3 sessions, 2 unique viewers, 45 total minutes,
           15 average minutes, 20 maximum, 10 minimum.

Network Y: 3 sessions, 2 unique viewers, 30 total minutes,
           15 average minutes, 30 maximum, 0 minimum.
*/


-- Task 3 - Filtering Aggregated Results
-- Question: Display only networks having more than 35 total watch minutes.

SELECT
    network,
    SUM(minutes) AS total_watch_minutes
FROM sessions
GROUP BY network
HAVING SUM(minutes) > 35;

-- Expected output: X = 45


-- Task 4 - Filtering Before Aggregation
-- Question: Exclude sessions where watch minutes are zero or unknown.
-- Calculate total watch minutes and unique viewers per network.

SELECT
    network,
    SUM(minutes) AS total_watch_minutes,
    COUNT(DISTINCT viewer) AS unique_viewers
FROM sessions
WHERE minutes > 0
GROUP BY network;

/*
Expected output:
Network X: 45 total watch minutes, 2 unique viewers.
Network Y: 30 total watch minutes, 1 unique viewer.

Observation:
Network Y's unique viewer count decreased from 2 to 1,
while total watch minutes remained unchanged at 30.

Reason:
Viewer C has two sessions:
- Session 4: NULL minutes
- Session 6: 0 minutes

Both sessions are excluded by WHERE minutes > 0.

Business Impact:
Filtering conditions can affect individual KPIs
differently. Understanding these differences is
essential for accurate dashboard reporting.
*/


-- Task 5 - Combining GROUP BY, WHERE and HAVING

/*
Write a single query that performs the following operations:
- Consider only sessions with positive watch minutes.
- Group by network.
- Calculate total watch minutes and unique viewers.
- Retain networks with more than 35 total watch minutes.
- Sort by total watch minutes in descending order.
*/

SELECT
    network,
    SUM(minutes) AS total_watch_minutes,
    COUNT(DISTINCT viewer) AS unique_viewers
FROM sessions
WHERE minutes > 0
GROUP BY network
HAVING SUM(minutes) > 35
ORDER BY total_watch_minutes DESC;

-- Expected output: Network X = 45 total watch minutes, 2 unique viewers.


-- Task 6 - Interview Challenge
-- Question: Find viewers who have watched more than 30 minutes
-- in total across all networks.

SELECT
    viewer,
    SUM(minutes) AS total_watch_minutes
FROM sessions
GROUP BY viewer
HAVING SUM(minutes) > 30;

-- Expected output: A = 40, B = 35


/*
Key Learnings:
- GROUP BY changes the grain of the output.
- WHERE filters individual rows before aggregation.
- HAVING filters groups after aggregation.
- COUNT(DISTINCT) helps measure unique audiences.
- Filtering conditions can affect business KPIs differently.
- Session-level data can be aggregated into network-level
  and viewer-level metrics for dashboard reporting.
*/