# Waddy Le3b — Database Design & Business Analytics

A normalized **MySQL (8.0+ / InnoDB)** database architecture and business analytics suite modeled for **Waddy Le3b**, an Egyptian sports-tech platform (featured on *Shark Tank Egypt*) that organizes amateur football matches (5v5–11v11) with prepaid match packs, referee management, player stats, and optional YouTube match recordings.

---

## Key Features

- **14-Table 3NF Schema:** Covers users, referees, governorates, stadiums, match scheduling, recordings, bookings, stats, prepaid packs, promotional offers, and payments.
- **Database-Enforced Integrity:**
  - Subtype specialization tables (`referees`, `match_recordings`) with a composite FK `(match_id, match_type)` and `CHECK (match_type = 'recorded')` preventing recordings on regular matches.
  - Unified `payments` ledger with an XOR `CHECK` constraint guaranteeing every transaction links to *either* a single-match booking *or* a prepaid pack.
  - Composite PK `(user_id, match_id)` on `booking_match` enforcing one booking per player per match.
- **Wallet & Promo Modeling:** 4-table ledger (`packs`, `offers`, `user_packs`, `payments`) tracking expiry windows, discounts, bonus matches, and pack breakage.
- **Automated Progression Trigger:** `trg_update_user_tier_level` (`AFTER INSERT` on `user_match_stats`) materializes player loyalty **Tier** (`Bronze`–`Diamond`) and skill **Level** (`mobtade2`, `raye2`, `mo7trf`) on `users` for O(1) profile reads.
- **Query Optimization:** Equality-first composite indexes (`idx_matches_search`, `idx_matches_stadium_date`, `idx_referee_schedule`, `idx_payments_revenue`) aligned with match discovery and revenue reporting.

---

## ERD

![Waddy Le3b ERD](diagramsAndBusiness/Waddy_Le3b_ERD.drawio.png)

---

## Repository Structure

```text
Waddy_Le3b/
├── 01_schema.sql                  # Full MySQL schema (14 tables, constraints, indexes, trigger)
├── 02_seed.sql                    # Sample dataset across 8 Egyptian governorates & 11 stadiums
├── queries/                       # 9 analytical SQL queries (CTEs, window functions, KPIs)
└── diagramsAndBusiness/
    ├── Waddy_Le3b_ERD.drawio.png
    ├── Business Summary and Requirements.pdf
    ├── Decision_Log.pdf
    └── Growth_Plan .pdf
```

---

## Analytical Queries (`queries/`)

| Query | Business Question |
| --- | --- |
| [`net_profit.sql`](queries/net_profit.sql) | Revenue, rental + referee costs, net profit, and gross margin % per completed match |
| [`monthly_revenue_growth.sql`](queries/monthly_revenue_growth.sql) | Month-over-month revenue growth using `LAG()` window functions |
| [`monthly_revenue_by_governorate.sql`](queries/monthly_revenue_by_governorate.sql) | Monthly paid bookings and revenue broken down by governorate |
| [`pack_vs_single_revenue.sql`](queries/pack_vs_single_revenue.sql) | Monthly revenue split (%) between prepaid packs and single-match bookings |
| [`regular_vs_recorded_profitability.sql`](queries/regular_vs_recorded_profitability.sql) | Total and average profitability comparing regular vs. recorded matches |
| [`offer_performance.sql`](queries/offer_performance.sql) | Promo ROI: packs sold, discounted revenue, and total discount given per offer |
| [`top_stadiums.sql`](queries/top_stadiums.sql) | Stadium ranking by completed revenue, scheduled/completed count, and cancellations |
| [`referee_workload_payouts.sql`](queries/referee_workload_payouts.sql) | Completed matches officiated and total fee payouts per referee |
| [`customers_who_stoped.sql`](queries/customers_who_stoped.sql) | Churned players (active Sep–Oct, inactive Nov–Dec) ranked by lifetime spend |

---

## Quick Start

Requires **MySQL 8.0+** (uses enforced `CHECK` constraints, CTEs, and window functions).

```sql
CREATE DATABASE waddy_le3b;
SOURCE 01_schema.sql;
SOURCE 02_seed.sql;
```

Then execute any file inside `queries/` against `waddy_le3b`.

---

## Documentation

- [Business Summary and Requirements](diagramsAndBusiness/Business%20Summary%20and%20Requirements.pdf) — Platform model, user roles (Player, Referee, Admin), and functional scope.
- [Decision Log](diagramsAndBusiness/Decision_Log.pdf) — Architecture trade-offs (6 recorded decisions covering ledger design, subtype enforcement, triggers, composite keys, and indexing).
- [Growth Plan](diagramsAndBusiness/Growth_Plan%20.pdf) — 100× scaling strategy covering denormalization, async counter updates, and Redis caching.
