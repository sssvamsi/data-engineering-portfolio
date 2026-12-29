# Data Engineering Portfolio

## About Me

Hi, I'm Vamsi Athota, a Data Engineer building practical expertise in modern data engineering.

## Objective

This repository documents my 30-day hands-on Data Engineering learning journey.

## Learning Areas

- SQL
- Data Modeling
- Python
- ETL and ELT Pipelines
- Data Quality and Testing
- Google Cloud Platform
- AI and Automation

## Projects

### 1. Streaming Audience Analytics

An end-to-end data engineering project using fictional streaming audience data to analyze viewership, engagement and content performance.

## Technologies

- SQLite
- Python
- BigQuery
- Cloud Run
- Cloud Workflows
- Git and GitHub

## Learning Progress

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
