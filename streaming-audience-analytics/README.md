# Streaming Audience Analytics

## Business Problem

A streaming platform wants to understand how viewers consume content across different networks.

## Business Questions

- How many unique viewers are there?
- How many viewing sessions occurred?
- How many minutes were watched?
- Which network has the highest engagement?
- How does viewership change over time?
- How do missing and duplicate network mappings affect audience metrics?
- How can data quality issues be identified before generating business reports?

## Dataset

Fictional streaming audience viewing sessions and network reference data.

| Table | Type | Description |
|-------|------|-------------|
| sessions | Fact Table | Stores individual viewing sessions and watch durations |
| networks | Dimension Table | Stores network codes and their descriptive names |

## Data Grain

- **sessions:** One row represents one viewing session.
- **networks:** Each network code is expected to have one corresponding record.

## Learning Objectives

- SQL querying
- Data modeling
- Data transformation
- Pipeline development
- Data quality validation
- Cloud deployment

## SQL Analysis

| Day | Topic | Concepts | SQL Script |
|-----|-------|----------|------------|
| 01 | Data Grain and Record Counting | COUNT, DISTINCT, SUM, WHERE | [View SQL](sql/01_data_grain_and_counts.sql) |
| 02 | NULL Handling and Aggregations | COUNT, AVG, COALESCE, IS NULL | [View SQL](sql/02_null_handling_and_aggregations.sql) |
| 03 | Grouping and Filtering Aggregated Data | GROUP BY, WHERE, HAVING, SUM, COUNT(DISTINCT), AVG, MAX, MIN, ORDER BY | [View SQL](sql/03_group_by_where_having.sql) |
| 04 | SQL Joins and Data Quality Validation | INNER JOIN, LEFT JOIN, IS NULL, GROUP BY, HAVING, COUNT(DISTINCT), Join Fanout | [View SQL](sql/04_joins_and_data_quality.sql) |

## Key Business Insights

### Day 01 – Data Grain and Record Counting

- A viewer can have multiple viewing sessions.
- Counting sessions as viewers inflates audience metrics.
- COUNT(DISTINCT viewer_id) provides the unique viewer count.

### Day 02 – NULL Handling and Aggregations

- Missing watch duration and zero watch duration have different meanings.
- Average known watch duration is 15 minutes.
- Replacing missing durations with zero reduces the average to 12.5 minutes.
- Missing data should be reported alongside business KPIs.
- Business rules should determine how missing values are handled.

### Day 03 – Grouping and Filtering Aggregated Data

- Network X recorded 45 watch minutes, compared with 30 minutes for Network Y.
- Both networks recorded an average known watch duration of 15 minutes.
- Network X was the only network exceeding 35 total watch minutes.
- Excluding zero and unknown watch durations reduced Network Y's unique viewer count from 2 to 1 without changing its total watch minutes.
- Filtering conditions can affect audience metrics and engagement KPIs differently.
- Aggregating session-level data enables network-level and viewer-level performance analysis.

### Day 04 – SQL Joins and Data Quality Validation

- The original dataset contains 6 viewing sessions, 3 unique viewers and 75 total watch minutes.
- Missing Network Y from the dimension table reduced total watch minutes from 75 to 45 when using an INNER JOIN, resulting in 40% underreporting.
- A LEFT JOIN preserved all 6 viewing sessions despite missing network information.
- Duplicate Network X records increased the joined row count from 6 to 9 and total watch minutes from 75 to 120, resulting in 60% overreporting.
- Unique session and viewer counts remained unchanged despite inflated watch minutes.
- Network-level unique viewer counts cannot be directly summed to calculate overall audience reach because viewers may watch multiple networks.
- Validating lookup key uniqueness, unmatched records and business metrics before and after joining helps maintain reporting accuracy.
