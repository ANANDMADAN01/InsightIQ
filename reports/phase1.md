# InsightIQ — Phase 1: Data Foundation & Validation

## 1. Project Overview
Phase 1 focused on importing the Brazilian Olist E-commerce dataset into PostgreSQL and establishing a working Python–PostgreSQL connection.

## 2. Dataset Import Summary

All 9 datasets were successfully imported or previously populated.

| Table | Records |
|---|---:|
| customers | 99,441 |
| orders | 99,441 |
| products | 32,951 |
| sellers | 3,095 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 99,224 |
| geolocation | 1,000,163 |
| category_translation | 71 |
| **Total** | **1,550,922** |

## 3. Database Validation

- Row count validation: PASS
- Foreign key checks performed: PASS (0 missing references in tested relationships)
- Customer primary key duplicate check: PASS
- Remaining primary/composite key duplicate checks: Executed; results to be recorded.
- Raw dataset preserved.

## 4. Python–PostgreSQL Integration

Successfully established a connection using:

- Python
- SQLAlchemy
- psycopg2
- python-dotenv

Connection configuration:
- Host: localhost
- Port: 5433
- Database: insightiq
- Server: PostgreSQL 19

Test query:
`SELECT COUNT(*) FROM customers;`

Result: 99,441

Status: SUCCESS

## 5. Phase 1 Outcome

- PostgreSQL database populated with all 9 datasets.
- Database row counts verified.
- Referential integrity checks performed.
- Python–PostgreSQL connectivity established.
- Raw data retained without destructive cleaning.

## 6. Next Phase

Phase 2: SQL Analytics, Python EDA and Statistical Analysis.