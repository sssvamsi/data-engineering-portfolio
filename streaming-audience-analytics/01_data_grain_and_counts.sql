/*
Project: Streaming Audience Analytics
Author: Vamsi Athota
Database: SQLite
Module: Data Grain and Record Counting

Objective:
Understand data grain, distinguish viewing
sessions from unique viewers, and calculate
accurate audience metrics.

Concepts Covered:
- CREATE TABLE
- INSERT INTO
- SELECT
- WHERE
- COUNT
- DISTINCT
- SUM
- NULL handling
*/

DROP TABLE IF EXISTS viewing_sessions;

CREATE TABLE viewing_sessions(
  session_id INTEGER PRIMARY KEY,
  watch_date DATE,
  viewer_id VARCHAR(10),
  network VARCHAR(50),
  watch_minutes INTEGER
 );
 
 INSERT INTO viewing_sessions VALUES
(1, '2026-01-10', 'A', 'News', 10),
(2, '2026-01-12', 'B', 'News', 20),
(3, '2026-02-02', 'B', 'News', 15),
(4, '2026-02-11', 'C', 'Sports', NULL),
(5, '2026-02-21', 'A', 'Sports', 30),
(6, '2026-03-06', 'C', 'Sports', 0),
(7, '2026-03-07', 'C', 'Sports', 5);

SELECT * 
FROM viewing_sessions;

-- Count total sessions
SELECT COUNT(*) AS total_sessions 
FROM viewing_sessions;

-- Count unique viewers
SELECT COUNT(DISTINCT viewer_id) AS unique_viewers 
FROM viewing_sessions;

-- Compare different counts
SELECT
    COUNT(*) AS total_sessions,
    COUNT(watch_minutes) AS known_durations,
    COUNT(DISTINCT viewer_id) AS unique_viewers,
    SUM(watch_minutes) AS total_minutes
FROM viewing_sessions;

-- DAY-1 Assignment
-- Retrieve all sessions belonging to viewer A.
SELECT * 
FROM viewing_sessions 
WHERE viewer_id = 'A'; --  Expected output: two Viewer A sessions with session ID's 1 and 5

-- Find the total number of Sports sessions.
SELECT COUNT(*) AS total_sports_sessions 
FROM viewing_sessions
WHERE network = 'Sports'; --  Expected output: 4

-- Calculate the total watch time for News.
SELECT SUM(watch_minutes) AS total_watch_minutes 
FROM viewing_sessions
WHERE network = 'News'; -- Expected output: 45

-- Find sessions having missing watch durations.
SELECT * 
FROM viewing_sessions
WHERE watch_minutes IS NULL; -- Expected output: viewer_C with session_id 4

-- Count sessions where watch time is greater than zero.
SELECT COUNT(*) AS positive_watch_sessions
FROM viewing_sessions
WHERE watch_minutes > 0; -- Expected output: 5

-- Find unique viewers who watched Sports for at least one minute.
SELECT DISTINCT viewer_id 
FROM viewing_sessions
WHERE network = 'Sports' AND watch_minutes >= 1; -- Expected output: viewers A and C

/*
Business Problem:
The dashboard reports 7 viewers, while
the business team expects 3.

Root Cause:
Each row represents a viewing session.
A single viewer can have multiple sessions.
Counting all rows inflates the viewer count.

Solution:
Use COUNT(DISTINCT viewer_id) to calculate
the number of unique viewers.

Expected Results:
Total Sessions: 7
Unique Viewers: 3
*/

SELECT
    COUNT(*) AS total_sessions,
    COUNT(DISTINCT viewer_id) AS unique_viewers
FROM viewing_sessions;
