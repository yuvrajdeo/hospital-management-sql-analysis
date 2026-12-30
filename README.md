# Hospital Management System — End-to-End SQL Analysis

An end-to-end SQL data analytics case study using **MySQL 8.0** to analyze hospital operations, patient demographics, doctor workload, billing health, and risk segmentation across five normalized relational tables.

---

## Project Overview

This project transforms raw hospital operational data into actionable business insights for leadership (COO & CFO-level reporting), covering everything from initial data exploration to reusable reporting views and performance optimization.

### Dataset Schema (5 CSV Files)
| File | Description | Key Identifiers |
| :--- | :--- | :--- |
| `patients.csv` | Patient demographics, location & registration dates | `patient_id` (PK) |
| `doctors.csv` | Doctor profiles, specializations & experience | `doctor_id` (PK) |
| `appointments.csv` | Scheduling records, visit reasons & status | `appointment_id` (PK), `patient_id`, `doctor_id` |
| `treatments.csv` | Medical procedures performed & treatment costs | `treatment_id` (PK), `appointment_id` |
| `billing.csv` | Billing amounts, dates & payment statuses | `bill_id` (PK), `treatment_id` |

---

## Repository Structure

All files are located directly in the project root directory:

```text
hospital-management-sql-analysis/
│
├── appointments.csv
├── billing.csv
├── doctors.csv
├── patients.csv
├── treatments.csv
├── hospital_management_case_study.sql                  # Complete documented SQL script (Parts 2–9)
├── Hospital Management System SQL Project Report.pdf   # Detailed PDF analysis report
└── README.md                                           # Project overview & key insights
