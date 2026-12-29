# Streaming Audience Analytics

## Business Problem

A streaming platform wants to understand how viewers consume content across different networks.

## Business Questions

- How many unique viewers are there?
- How many viewing sessions occurred?
- How many minutes were watched?
- Which network has the highest engagement?
- How does viewership change over time?

## Dataset

Fictional streaming audience viewing sessions.

## Data Grain

One row represents one viewing session.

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
