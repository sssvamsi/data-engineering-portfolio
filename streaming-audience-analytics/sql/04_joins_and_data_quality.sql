/*
===============================================================================
DAY 04 - SQL JOINS AND DATA QUALITY VALIDATION
===============================================================================

SQL Dialect : SQLite

Learning Objectives:
    1. Understand fact and dimension tables.
    2. Understand INNER JOIN and LEFT JOIN.
    3. Identify missing lookup records.
    4. Understand duplicate lookup keys and join fanout.
    5. Validate data before and after joining.
    6. Generate network-level business reports.
    7. Investigate incorrect business metrics.

Business Scenario:
    A media company tracks viewing sessions across multiple television
    networks. Each viewing session contains a network code that can be
    joined with a network dimension table to retrieve its descriptive name.

    The objective is to enrich viewing session data while maintaining
    accurate business metrics.

Execution Instructions:
    Run the script from top to bottom in a practice database.
    Some exercises intentionally modify the network dimension table.

===============================================================================
*/


-- ============================================================================
-- SECTION 01 - DATA PREPARATION
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Table 1 - sessions
-- Fact Table: Stores measurable business events.
-- Grain: One record per viewing session.
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS sessions;

CREATE TABLE sessions (
    session_id      INTEGER PRIMARY KEY,
    watch_day       INTEGER,
    viewer_id       TEXT,
    network         TEXT,
    watch_minutes   INTEGER
);

INSERT INTO sessions (
    session_id,
    watch_day,
    viewer_id,
    network,
    watch_minutes
)
VALUES
    (1, 1, 'A', 'X', 10),
    (2, 1, 'B', 'X', 20),
    (3, 2, 'B', 'X', 15),
    (4, 2, 'C', 'Y', NULL),
    (5, 3, 'A', 'Y', 30),
    (6, 3, 'C', 'Y', 0);

SELECT *
FROM sessions
ORDER BY session_id;


/*
Important Observations:

    NULL - Watch duration is unknown.
    0    - Watch duration is known and equals zero.

    COUNT(watch_minutes), SUM(watch_minutes) and AVG(watch_minutes)
    exclude NULL values but include zero.
*/


-- ----------------------------------------------------------------------------
-- Table 2 - networks
-- Dimension Table: Stores descriptive information about networks.
-- Intended Grain: One record per network code.
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS networks;

CREATE TABLE networks (
    network         TEXT NOT NULL,
    network_name    TEXT
);

INSERT INTO networks (
    network,
    network_name
)
VALUES
    ('X', 'News'),
    ('Y', 'Sports');

SELECT *
FROM networks
ORDER BY network;


/*
Note:

    A uniqueness constraint is intentionally omitted from the network
    column to demonstrate duplicate lookup records and join fanout
    in the following exercises.
*/


-- ============================================================================
-- SECTION 02 - UNDERSTANDING SQL JOINS
-- ============================================================================


-- ----------------------------------------------------------------------------
-- A. INNER JOIN
-- ----------------------------------------------------------------------------

-- Returns records with matching join keys in both tables.

SELECT
    s.session_id,
    s.viewer_id,
    s.network,
    n.network_name,
    s.watch_minutes
FROM sessions AS s
INNER JOIN networks AS n
    ON s.network = n.network
ORDER BY s.session_id;

-- Expected Output: 6 rows.
-- Every viewing session has exactly one matching network record.


-- ----------------------------------------------------------------------------
-- B. LEFT JOIN
-- ----------------------------------------------------------------------------

-- Retains every record from the left table, even when a corresponding
-- record is missing from the right table.

SELECT
    s.session_id,
    s.viewer_id,
    s.network,
    n.network_name,
    s.watch_minutes
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network
ORDER BY s.session_id;

-- Expected Output: 6 rows.
-- Both JOINs currently return identical results.


-- ============================================================================
-- SECTION 03 - MISSING LOOKUP RECORDS
-- ============================================================================


-- Temporarily remove Network Y from the dimension table.

DELETE FROM networks
WHERE network = 'Y';

SELECT *
FROM networks;

-- Expected Output: Only Network X remains.


-- ----------------------------------------------------------------------------
-- A. INNER JOIN with Missing Lookup Records
-- ----------------------------------------------------------------------------

SELECT
    s.session_id,
    s.viewer_id,
    s.network,
    n.network_name,
    s.watch_minutes
FROM sessions AS s
INNER JOIN networks AS n
    ON s.network = n.network
ORDER BY s.session_id;

-- Expected Output: 3 rows.
-- Only sessions belonging to Network X are returned.


-- ----------------------------------------------------------------------------
-- B. LEFT JOIN with Missing Lookup Records
-- ----------------------------------------------------------------------------

SELECT
    s.session_id,
    s.viewer_id,
    s.network,
    n.network_name,
    s.watch_minutes
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network
ORDER BY s.session_id;

-- Expected Output: 6 rows.
-- Sessions belonging to Network Y are retained.
-- Their network_name values are NULL.


/*
Business Impact:

    INNER JOIN:
        Total Sessions      = 3
        Total Watch Minutes = 45

    LEFT JOIN:
        Total Sessions      = 6
        Total Watch Minutes = 75

    Using an INNER JOIN with incomplete dimension data can cause
    business metrics to be underreported.
*/


-- Restore the missing network record.

INSERT INTO networks (network, network_name)
VALUES ('Y', 'Sports');


-- ============================================================================
-- SECTION 04 - DUPLICATE RECORDS AND JOIN FANOUT
-- ============================================================================


/*
Join Fanout:

    Join fanout occurs when a single record from one table matches
    multiple records in another table, producing additional output rows.

    In this example, every session belonging to Network X will match
    twice when Network X is duplicated in the dimension table.
*/


-- Intentionally create a duplicate lookup record.

INSERT INTO networks (network, network_name)
VALUES ('X', 'News');

SELECT *
FROM networks
ORDER BY network;

-- Expected Output:
-- X | News
-- X | News
-- Y | Sports


-- Observe row multiplication.

SELECT
    s.session_id,
    s.viewer_id,
    s.network,
    n.network_name,
    s.watch_minutes
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network
ORDER BY s.session_id;

-- Expected Output: 9 rows.
-- Session IDs 1, 2 and 3 appear twice.


-- Measure the impact of join fanout.

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT s.session_id) AS unique_sessions,
    COUNT(DISTINCT s.viewer_id) AS unique_viewers,
    SUM(s.watch_minutes) AS total_watch_minutes
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network;

-- Expected Output: 9, 6, 3, 120


/*
Business Impact:

    Metric                  Before JOIN     After JOIN
    --------------------------------------------------
    Total Rows                   6               9
    Unique Sessions              6               6
    Unique Viewers               3               3
    Total Watch Minutes         75             120

    Percentage Increase in Watch Minutes:

        ((120 - 75) / 75) * 100 = 60%

    The dashboard would incorrectly report a 60% increase in
    watch minutes without any additional viewing activity.

Key Learning:

    A LEFT JOIN guarantees that every left-side record is retained.
    It does not guarantee that the output row count remains unchanged.

    Both INNER JOIN and LEFT JOIN can produce join fanout.
*/


-- Restore the original dimension data.

DELETE FROM networks;

INSERT INTO networks (network, network_name)
VALUES
    ('X', 'News'),
    ('Y', 'Sports');


-- ============================================================================
-- SECTION 05 - DATA QUALITY VALIDATION WITH JOINS
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Check 1 - Validate Baseline Metrics Before Joining
-- ----------------------------------------------------------------------------

SELECT
    COUNT(*) AS total_sessions,
    SUM(watch_minutes) AS total_watch_minutes
FROM sessions;

-- Expected Output: 6, 75


-- ----------------------------------------------------------------------------
-- Check 2 - Identify Duplicate Lookup Keys
-- ----------------------------------------------------------------------------

SELECT
    network,
    COUNT(*) AS record_count
FROM networks
GROUP BY network
HAVING COUNT(*) > 1;

-- Expected Output: 0 rows.
-- Each network code appears exactly once.


-- ----------------------------------------------------------------------------
-- Check 3 - Validate Metrics After Joining
-- ----------------------------------------------------------------------------

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT s.session_id) AS unique_sessions,
    SUM(s.watch_minutes) AS total_watch_minutes
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network;

-- Expected Output: 6, 6, 75
-- The baseline metrics are preserved.


-- ----------------------------------------------------------------------------
-- Check 4 - Identify Unmatched Records
-- ----------------------------------------------------------------------------

SELECT
    s.*
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network
WHERE n.network IS NULL;

-- Expected Output: 0 rows.
-- Every session has a corresponding network mapping.


/*
Important:

    Duplicate lookup keys and missing lookup keys are independent
    data quality issues.

    Duplicate Keys:
        Can cause row multiplication and inflated business metrics.

    Missing Keys:
        Can cause record loss with an INNER JOIN or missing
        descriptive information with a LEFT JOIN.

    These four validation checks are particularly useful when
    developing and testing data pipelines.
*/


-- ============================================================================
-- SECTION 06 - HANDS-ON PRACTICE ASSESSMENT
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Task 1 - Establish Baseline Metrics
-- ----------------------------------------------------------------------------

/*
Calculate the following before joining:

    - Total sessions
    - Unique viewers
    - Total watch minutes
    - Sessions with known watch durations
*/

SELECT
    COUNT(*) AS total_sessions,
    COUNT(DISTINCT viewer_id) AS unique_viewers,
    SUM(watch_minutes) AS total_watch_minutes,
    COUNT(watch_minutes) AS known_watch_durations
FROM sessions;

-- Expected Output: 6, 3, 75, 5


/*
Explanation:

    COUNT(*) counts all six sessions.

    COUNT(DISTINCT viewer_id) counts three unique viewers.

    SUM(watch_minutes) excludes NULL values.

    COUNT(watch_minutes) counts all non-NULL watch durations,
    including zero and repeated values.
*/


-- ----------------------------------------------------------------------------
-- Task 2 - Basic INNER JOIN
-- ----------------------------------------------------------------------------

/*
Join both tables and display:

    - Session ID
    - Viewer ID
    - Network code
    - Network name
    - Watch minutes
*/

SELECT
    s.session_id,
    s.viewer_id,
    s.network,
    n.network_name,
    s.watch_minutes
FROM sessions AS s
INNER JOIN networks AS n
    ON s.network = n.network
ORDER BY s.session_id;

-- Expected Output: 6 rows.


-- ----------------------------------------------------------------------------
-- Task 3 - Basic LEFT JOIN
-- ----------------------------------------------------------------------------

-- Repeat Task 2 using a LEFT JOIN.

SELECT
    s.session_id,
    s.viewer_id,
    s.network,
    n.network_name,
    s.watch_minutes
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network
ORDER BY s.session_id;

-- Expected Output: 6 rows.


/*
Question:
    Why do both JOINs currently return the same number of rows?

Answer:
    Every network code in the sessions table has exactly one matching
    record in the networks table.

    Therefore, no sessions are excluded or duplicated during the JOIN.
*/


-- ----------------------------------------------------------------------------
-- Task 4 - Missing Lookup Records
-- ----------------------------------------------------------------------------

-- Temporarily remove Network Y.

DELETE FROM networks
WHERE network = 'Y';

SELECT *
FROM networks;

-- Expected Output: Only Network X remains.


/*
Independently calculate the following for both JOIN types:

    - Total rows
    - Total watch minutes
    - Unique viewers
*/


-- A. Using INNER JOIN

SELECT
    COUNT(*) AS total_rows,
    SUM(s.watch_minutes) AS total_watch_minutes,
    COUNT(DISTINCT s.viewer_id) AS unique_viewers
FROM sessions AS s
INNER JOIN networks AS n
    ON s.network = n.network;

-- Expected Output: 3, 45, 2


-- B. Using LEFT JOIN

SELECT
    COUNT(*) AS total_rows,
    SUM(s.watch_minutes) AS total_watch_minutes,
    COUNT(DISTINCT s.viewer_id) AS unique_viewers
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network;

-- Expected Output: 6, 75, 3


/*
Question:
    Why do the results differ between INNER JOIN and LEFT JOIN?

Answer:
    After removing Network Y, only sessions belonging to Network X
    have matching records in the dimension table.

    INNER JOIN returns only those three matching sessions.

    LEFT JOIN retains all six sessions and returns NULL for the
    missing network names.
*/


-- ----------------------------------------------------------------------------
-- Task 5 - Identify Unmatched Records
-- ----------------------------------------------------------------------------

/*
Identify viewing sessions that do not have a corresponding
network mapping.
*/

SELECT
    s.session_id,
    s.viewer_id,
    s.network,
    n.network_name,
    s.watch_minutes
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network
WHERE n.network IS NULL
ORDER BY s.session_id;

-- Expected Output: Session IDs 4, 5 and 6.


/*
Explanation:

    Checking the right table's join key identifies unmatched records.

    Checking network_name instead could incorrectly identify a matched
    record whose descriptive name happens to be NULL.

    This pattern is commonly referred to as a LEFT ANTI JOIN.
*/


-- ----------------------------------------------------------------------------
-- Task 6 - Duplicate Lookup Records
-- ----------------------------------------------------------------------------

-- Restore Network Y and intentionally duplicate Network X.

INSERT INTO networks (network, network_name)
VALUES
    ('Y', 'Sports'),
    ('X', 'News');


/*
Perform a LEFT JOIN and calculate:

    - Total rows
    - Unique session IDs
    - Unique viewers
    - Total watch minutes
*/

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT s.session_id) AS unique_sessions,
    COUNT(DISTINCT s.viewer_id) AS unique_viewers,
    SUM(s.watch_minutes) AS total_watch_minutes
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network;

-- Expected Output: 9, 6, 3, 120


/*
Question:
    Why do some metrics increase while others remain unchanged?

Answer:
    The duplicate Network X record causes each of its three viewing
    sessions to appear twice in the joined result.

    Total Rows:
        Increased from 6 to 9.

    Total Watch Minutes:
        Increased from 75 to 120 because an additional
        10 + 20 + 15 = 45 minutes were counted.

    Unique Sessions:
        Remained at 6 because COUNT(DISTINCT session_id)
        excludes repeated session IDs.

    Unique Viewers:
        Remained at 3 because COUNT(DISTINCT viewer_id)
        excludes repeated viewer IDs.

    This is an example of join fanout.
*/


-- ----------------------------------------------------------------------------
-- Task 7 - Data Quality Validation
-- ----------------------------------------------------------------------------

/*
Identify duplicate network keys in the dimension table.

Display:

    - Network code
    - Number of occurrences
*/

SELECT
    network,
    COUNT(*) AS number_of_occurrences
FROM networks
GROUP BY network
HAVING COUNT(*) > 1;

-- Expected Output: X, 2


-- Additional validation: Identify sessions affected by join fanout.

SELECT
    s.session_id,
    COUNT(*) AS rows_after_join
FROM sessions AS s
LEFT JOIN networks AS n
    ON s.network = n.network
GROUP BY s.session_id
HAVING COUNT(*) > 1
ORDER BY s.session_id;

-- Expected Output:
-- session_id | rows_after_join
-- 1          | 2
-- 2          | 2
-- 3          | 2


-- ----------------------------------------------------------------------------
-- Task 8 - Business Reporting
-- ----------------------------------------------------------------------------

-- Restore the original lookup data before generating the report.

DELETE FROM networks;

INSERT INTO networks (network, network_name)
VALUES
    ('X', 'News'),
    ('Y', 'Sports');

SELECT *
FROM networks
ORDER BY network;


/*
Generate a network-level business report containing:

    - Network code
    - Network name
    - Total sessions
    - Unique viewers
    - Total watch minutes
    - Average watch minutes

Sort the results by total watch minutes in descending order.
*/

SELECT
    s.network,
    n.network_name,
    COUNT(*) AS total_sessions,
    COUNT(DISTINCT s.viewer_id) AS unique_viewers,
    SUM(s.watch_minutes) AS total_watch_minutes,
    AVG(s.watch_minutes) AS avg_watch_minutes
FROM sessions AS s
INNER JOIN networks AS n
    ON s.network = n.network
GROUP BY
    s.network,
    n.network_name
ORDER BY total_watch_minutes DESC;


/*
Expected Output:

    Network  Name    Sessions  Viewers  Total Minutes  Avg Minutes
    -------------------------------------------------------------
    X        News        3         2          45           15.0
    Y        Sports      3         2          30           15.0

Explanation:

    Network X:
        Average Watch Minutes = (10 + 20 + 15) / 3
                              = 15.0

    Network Y:
        Average Watch Minutes = (30 + 0) / 2
                              = 15.0

    AVG() excludes NULL values but includes zero.

    Network Y has three sessions, but only two sessions have
    known watch durations.

Additional Business Observation:

    The sum of network-level unique viewers is 4.

    However, the overall number of unique viewers is 3 because
    Viewer A watched both networks.

    Distinct viewer counts are non-additive across networks.
*/


-- ----------------------------------------------------------------------------
-- Task 9 - Interview Challenge
-- ----------------------------------------------------------------------------

/*
Scenario:

    Your manager reports that total watch minutes increased from
    75 to 120 immediately after joining a dimension table.


Question 1:
    What could have caused this?

Answer:
    One possible cause is duplicate join keys in the dimension table.

    When a fact table record matches multiple dimension records,
    the JOIN produces additional rows.

    Aggregating those rows can inflate business metrics.

    In this example, Network X appears twice in the dimension table,
    causing an additional 45 watch minutes to be counted.


Question 2:
    Which SQL queries would you run to investigate?

Answer:
    Step 1:
        Calculate baseline row counts and total watch minutes
        before joining.

    Step 2:
        Identify duplicate dimension keys using GROUP BY
        and HAVING COUNT(*) > 1.

    Step 3:
        Compare total rows, distinct session IDs and total watch
        minutes after joining.

    Step 4:
        Group the joined results by session_id to identify
        individual sessions that appear multiple times.

    Step 5:
        Check for unmatched records to identify missing
        dimension mappings.

    The SQL queries are demonstrated in Section 05 and Task 7.


Question 3:
    How would you prevent this issue in production?

Answer:
    1. Define and document the intended grain of each table.

    2. Enforce PRIMARY KEY or UNIQUE constraints on lookup keys
       where supported and appropriate.

    3. Validate dimension key uniqueness before joining.

    4. Validate the expected relationship between fact and
       dimension tables.

    5. Compare row counts and business metrics before and
       after joining.

    6. Monitor missing dimension mappings.

    7. Automate data quality checks within the data pipeline.

    8. Trigger alerts or stop publication when critical
       validation checks fail.


Question 4:
    Would using SELECT DISTINCT always solve this problem?

Answer:
    No.

    SELECT DISTINCT removes duplicate combinations of the
    selected columns.

    It may remove identical joined rows in some situations.

    However:

        - Duplicate lookup keys may contain different attributes.
        - Legitimate business records may have identical values.
        - Applying DISTINCT after aggregation cannot reverse
          an already inflated SUM.
        - SUM(DISTINCT watch_minutes) can exclude legitimate
          sessions with equal watch durations.

    The correct approach is to investigate the join relationship,
    resolve unintended duplicate keys and validate the resulting
    business metrics.
*/


-- ============================================================================
-- SECTION 07 - KEY TAKEAWAYS
-- ============================================================================

/*
    1. INNER JOIN returns matching records from both tables.

    2. LEFT JOIN retains every record from the left table.

    3. Missing dimension records can cause underreporting
       when using an INNER JOIN.

    4. Duplicate dimension keys can cause join fanout and
       inflated business metrics.

    5. COUNT(*) counts all rows.

    6. COUNT(column) counts non-NULL values.

    7. COUNT(DISTINCT column) counts unique non-NULL values.

    8. SUM() and AVG() exclude NULL values but include zero.

    9. Distinct counts are not always additive across groups.

   10. Validate both row counts and business metrics before
       and after joining tables.

   11. SELECT DISTINCT is not a universal solution for
       join fanout.

   12. Understanding table grain is essential for accurate
       data engineering and business reporting.
*/


-- ============================================================================
-- END OF DAY 04
-- ============================================================================