# Nested CTEs vs Large CASE WHEN (SQL Server)

This repo shows a practical example where nested CTEs make SQL easier to reason about than a single dense query full of `CASE WHEN` logic.

## Problem

A customer can have multiple address records. We need to select **one “best” address per customer** using these rules:

1. Ignore invalid addresses (`IsValid = 0`)
2. Prefer verified addresses (`IsVerified = 1`)
3. Prefer the most recently updated (`UpdatedAtUtc`)
4. If still tied, prefer the most complete address (simple completeness score)

## Files

- `sql/01_schema_and_seed.sql`  
  Creates table `dbo.CustomerAddress` and inserts demo data.

- `sql/02_before_case_when_not_exists.sql`  
  “Before” approach: `CASE WHEN` + `NOT EXISTS` to eliminate worse candidates.

- `sql/03_after_nested_ctes.sql`  
  “After” approach: nested CTEs to express the same logic as a decision pipeline.

## How to run

Run the scripts in this order in SQL Server (SSMS, Azure Data Studio, etc.):

1. `sql/01_schema_and_seed.sql`
2. `sql/02_before_case_when_not_exists.sql`
3. `sql/03_after_nested_ctes.sql`

Both queries should produce the same result set: **one chosen address per customer**.

## Why the CTE version is the point

The “before” query is correct, but the rules are buried inside a single dense comparison expression.

The CTE version applies the same logic step by step:

- filter valid candidates
- compute reusable signals (scores)
- rank deterministically per customer
- pick the winner

That structure makes the query easier to review, debug, and change as rules evolve.
