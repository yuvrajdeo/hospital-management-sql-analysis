# Hospital Management System — End-to-End SQL Analysis

An end-to-end SQL data analytics case study using **MySQL 8.0** to analyze hospital operations, patient demographics, doctor workload, billing health, and risk segmentation across five normalized relational tables.

---

## Project Overview

This project transforms raw hospital operational data into actionable business insights for leadership (COO & CFO-level reporting), covering everything from initial data exploration to reusable reporting views and performance optimization.

### Dataset Schema (5 CSV Files)
| Table | Description | Key Identifiers |
| :--- | :--- | :--- |
| `patients` | Patient demographics, location & registration dates | `patient_id` (PK) |
| `doctors` | Doctor profiles, specializations & experience | `doctor_id` (PK) |
| `appointments` | Scheduling records, visit reasons & status | `appointment_id` (PK), `patient_id`, `doctor_id` |
| `treatments` | Medical procedures performed & treatment costs | `treatment_id` (PK), `appointment_id` |
| `billing` | Billing amounts, dates & payment statuses | `bill_id` (PK), `treatment_id` |

---

## Analytical Roadmap (Parts 1–9)

1. **Data Exploration & Quality Checks (`Part 2`):** Row counts, schema validation, cost/billing ranges, and identification of orphaned records (2 patients registered without appointments).
2. **Patient & Doctor Segmentation (`Part 3`):** Address-based clustering, dynamic age-group segmentation (`Under 18`, `18–35`, `36–55`, `56+`), monthly registration trends, and specialization demand vs. coverage risk.
3. **Cross-Table Integration (`Part 4`):** Multi-table `JOIN`s to create readable appointment views, treatment-to-billing gap checks, and an end-to-end patient journey view (`patients → appointments → treatments → billing`).
4. **Financial & Performance Metrics (`Part 5`):** Realized revenue vs. unpaid risk breakdown and appointment-to-revenue conversion analysis.
5. **Risk & Anomaly Detection (`Part 6`):** Failed payment exposure, statistical high-cost treatment outliers (`AVG + 2 * STDDEV`), and single-visit retention risk checks.
6. **Time-Series & Window Functions (`Part 7`):** Top doctor rankings, treatment frequency rankings (`RANK()`), monthly seasonality trends, and chronological visit numbering (`ROW_NUMBER()`).
7. **Strategic Reporting & Automation (`Part 8`):** Reusable CTEs for Patient Lifetime Value (PLV) and Risk Segmentation, plus a `patient_360` database view.
8. **Performance Optimization (`Part 9`):** Added prefix indexes on `appointments(appointment_date)`, `billing(payment_status, bill_date)`, `treatments(treatment_type)`, and `patients(patient_id)`.

---

## Key Business Insights

* **Zero Billing Leakage, High Collection Risk:** 100% of recorded treatments (200) have corresponding billing entries (0 unbilled treatments). However, unpaid amounts—**Pending (₹1,84,612.00)** and **Failed (₹1,93,212.94 across 67 transactions)**—exceed **Paid realized revenue (₹1,73,424.90)**, highlighting a major cash-flow recovery opportunity.
* **Staffing & Specialization Risk:** Pediatrics and Dermatology lead appointment demand, while **Oncology relies on only 2 doctors**, creating operational dependency risk if availability changes.
* **Pricing Consistency:** Treatment costs range from **~₹534 to ~₹4,974** (average **~₹2,756**) with **0 statistical outliers** above the `Mean + 2 * StdDev` threshold.
* **Strong Patient Retention:** **0 single-visit patients** were flagged in the dataset, indicating repeat engagement and follow-up visits; the `18–35` age group represents the largest patient segment.
* **Seasonality:** Monthly revenue peaks occur in **June** and **September**, supporting targeted capacity planning and outreach in slower months.

---

## Tools & Skills Used
* **Database:** MySQL 8.0, MySQL Workbench
* **SQL Concepts:** `JOIN`s (`INNER`, `LEFT`), Aggregations, Conditional Aggregation (`CASE WHEN`), Date Functions (`TIMESTAMPDIFF`, `YEAR`, `MONTH`, `DATEDIFF`), Subqueries, Window Functions (`RANK()`, `ROW_NUMBER()`), CTEs (`WITH`), Database Views (`CREATE OR REPLACE VIEW`), and Indexing.

---

## Repository Structure
```text
hospital-management-sql-analysis/
│
├── data/
│   ├── patients.csv
│   ├── doctors.csv
│   ├── appointments.csv
│   ├── treatments.csv
│   └── billing.csv
│
├── hospital_management_case_study.sql   # Complete documented SQL script
└── README.md                            # Project overview & key insights
