-- ============================================================================
-- PROJECT: Hospital Management System - End-to-End SQL Analysis
-- AUTHOR : Yuvraj Kumar Deo
-- DATABASE: hospital_manegment (MySQL 8.0)
-- DESCRIPTION: Comprehensive, submission-ready SQL script organized by
--              analytical theme with Business Questions, Commented Queries,
--              and Result Interpretations as outlined in Part 9.
-- ============================================================================

-- Step 1: Database Setup
CREATE DATABASE IF NOT EXISTS hospital_manegment;
USE hospital_manegment;


-- ============================================================================
-- PART 2: DATA EXPLORATION & INITIAL UNDERSTANDING
-- Objective: Validate table structure, row counts, value ranges, and data quality.
-- ============================================================================

-- 2.1 Exploring the patients Table
-- Business Question (Q1): What is the total number of registered patients?
SELECT COUNT(*) AS total_patients
FROM patients;
-- Interpretation: Establishes the overall patient base for demand and churn analysis.

-- Business Question (Q2): Preview sample patient records to validate schema & formatting.
SELECT *
FROM patients
LIMIT 10;
-- Interpretation: Confirms column names, data types, and demographic completeness.


-- 2.2 Exploring the doctors Table
-- Business Question (Q3): What is the total number of doctors in the hospital?
SELECT COUNT(*) AS total_doctors
FROM doctors;
-- Interpretation: Shows total medical workforce size for ratio & workload analysis.

-- Business Question (Q4): What medical specializations are currently offered?
SELECT DISTINCT specialization
FROM doctors;
-- Interpretation: Offers Dermatology, Pediatrics, and Oncology; indicates focused service scope.


-- 2.3 Exploring the appointments Table
-- Business Question (Q5): What is the total number of appointments recorded?
SELECT COUNT(*) AS total_appointments
FROM appointments;
-- Interpretation: 200 total appointments provide a solid base for operational analysis.

-- Business Question (Q6): How are appointments distributed by status?
SELECT status, COUNT(*) AS appointment_count
FROM appointments
GROUP BY status;
-- Interpretation: Highlights No-show and Cancelled appointments, showing scheduling drop-offs.


-- 2.4 Exploring the treatments Table
-- Business Question (Q7): How many total treatments have been recorded?
SELECT COUNT(*) AS total_treatments
FROM treatments;
-- Interpretation: 200 treatments recorded, aligning closely with total appointment volume.

-- Business Question (Q8): What is the minimum, maximum, and average treatment cost?
SELECT
  MIN(cost) AS min_cost,
  MAX(cost) AS max_cost,
  AVG(cost) AS avg_cost
FROM treatments;
-- Interpretation: Costs range from ~534 to ~4,974 (avg ~2,756), mixing routine & specialized care.


-- 2.5 Exploring the billing Table
-- Business Question (Q9): How many total billing records exist?
SELECT COUNT(*) AS total_bills
FROM billing;
-- Interpretation: Should align with treatments to verify no revenue leakage.

-- Business Question (Q10): What is the distribution of payment statuses?
SELECT payment_status, COUNT(*) AS bill_count
FROM billing
GROUP BY payment_status;
-- Interpretation: Significant Pending and Failed bills indicate cash flow & collection risk.

-- Business Question (Q11): What are the minimum, maximum, and average bill amounts?
SELECT
  MIN(amount) AS min_bill,
  MAX(amount) AS max_bill,
  AVG(amount) AS avg_bill
FROM billing;
-- Interpretation: Aligns closely with treatment cost range, showing pricing-to-billing consistency.


-- 2.6 Initial Data Quality Checks
-- Business Question (Q12): Are there registered patients with zero appointments?
SELECT COUNT(*) AS patients_without_appointments
FROM patients p
LEFT JOIN appointments a ON p.patient_id = a.patient_id
WHERE a.appointment_id IS NULL;
-- Interpretation: 2 registered patients have no appointments (early onboarding/follow-up gap).


-- ============================================================================
-- PART 3: PATIENT AND DOCTOR SEGMENTATION ANALYSIS
-- Objective: Understand demographics, geographic clustering, and staffing risks.
-- ============================================================================

-- A1. Patient distribution by address
-- Business Question: Which addresses have the highest concentration of registered patients?
SELECT address, COUNT(*) AS patient_count
FROM patients
GROUP BY address
ORDER BY patient_count DESC;
-- Interpretation: Addresses like 321 Maple Dr & 789 Pine Dr show clusters / referral hotspots.

-- A2. Age-Based Patient Segmentation (Individual Age Calculation)
-- Business Question: What is the current age of each patient derived from date_of_birth?
SELECT
  patient_id,
  CONCAT(first_name, ' ', last_name) AS patient_name,
  gender,
  TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) AS age
FROM patients;
-- Interpretation: Dynamically calculates patient age without requiring a static age column.

-- A2. Age Group Segmentation
-- Business Question: How are patients distributed across key age brackets?
SELECT
  CASE
    WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) < 18 THEN 'Under 18'
    WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 18 AND 35 THEN '18-35'
    WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) BETWEEN 36 AND 55 THEN '36-55'
    ELSE '56+'
  END AS age_group,
  COUNT(*) AS patient_count
FROM patients
GROUP BY age_group
ORDER BY patient_count DESC;
-- Interpretation: 18-35 is the largest segment; 56+ is smaller but clinically high-priority.

-- A3. Patient Registration Trend (Month-wise)
-- Business Question: Which months recorded higher patient registrations?
SELECT
  YEAR(registration_date) AS year,
  MONTH(registration_date) AS month,
  COUNT(*) AS patient_count
FROM patients
GROUP BY year, month
ORDER BY year, month;
-- Interpretation: Irregular monthly acquisition with periodic spikes (e.g., Sep 2021, Apr/Jun 2023).

-- B1. Doctor Specialization Demand
-- Business Question: Which medical specializations handle the most appointments?
SELECT
  d.specialization,
  COUNT(a.appointment_id) AS total_appointments
FROM appointments a
JOIN doctors d
  ON a.doctor_id = d.doctor_id
GROUP BY d.specialization
ORDER BY total_appointments DESC;
-- Interpretation: Pediatrics leads demand, followed by Dermatology; Oncology has fewer visits.

-- B2. Specialization Coverage Risk Analysis
-- Business Question: Which specializations have <= 2 doctors (staffing continuity risk)?
SELECT
  specialization,
  COUNT(*) AS total_doctors
FROM doctors
GROUP BY specialization
HAVING COUNT(*) <= 2;
-- Interpretation: Oncology (only 2 doctors) poses high operational dependency risk.


-- ============================================================================
-- PART 4: CROSS-TABLE ANALYSIS – CONNECTING THE DOTS
-- Objective: Trace patient journeys and validate clinical-to-billing alignment.
-- ============================================================================

-- 4.1 Patient–Doctor–Appointment Integration
-- Business Question: Display readable appointment details with patient & doctor names.
SELECT
  a.appointment_id,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
  d.specialization,
  a.appointment_date,
  a.appointment_time,
  a.reason_for_visit,
  a.status
FROM appointments a
JOIN patients p
  ON a.patient_id = p.patient_id
JOIN doctors d
  ON a.doctor_id = d.doctor_id
ORDER BY a.appointment_date DESC
LIMIT 5;
-- Interpretation: Creates an operations-friendly view for front-desk & audit reviews.

-- 4.2 Treatment ↔ Billing Gap Analysis (Revenue Leakage Check)
-- Business Question: Are there any treatments without a corresponding billing record?
SELECT
  t.treatment_id,
  t.appointment_id,
  t.treatment_type,
  t.cost,
  t.treatment_date
FROM treatments t
LEFT JOIN billing b
  ON t.treatment_id = b.treatment_id
WHERE b.bill_id IS NULL;
-- Interpretation: 0 rows returned — confirms 100% billing coverage with zero unbilled leakage.

-- 4.3 Complete Patient Journey View (End-to-End Traceability)
-- Business Question: View complete patient flow from appointment -> treatment -> billing.
SELECT
  p.patient_id,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  a.appointment_id,
  a.appointment_date,
  a.status AS appointment_status,
  t.treatment_id,
  t.treatment_type,
  t.cost AS treatment_cost,
  b.bill_id,
  b.amount AS billed_amount,
  b.payment_status
FROM patients p
JOIN appointments a
  ON p.patient_id = a.patient_id
LEFT JOIN treatments t
  ON a.appointment_id = t.appointment_id
LEFT JOIN billing b
  ON t.treatment_id = b.treatment_id
ORDER BY p.patient_id, a.appointment_date;
-- Interpretation: Provides end-to-end traceability across clinical and financial records.


-- ============================================================================
-- PART 5: FINANCIAL & PERFORMANCE METRICS
-- Objective: Measure realized revenue, unpaid risk, and conversion efficiency.
-- ============================================================================

-- 5.1 Overall Revenue Analysis
-- Business Question: What is the total realized revenue from paid bills?
SELECT
  SUM(amount) AS total_revenue
FROM billing
WHERE payment_status = 'Paid';
-- Interpretation: Actual realized cash inflow is ₹173,424.90.

-- 5.2 Payment Risk Analysis
-- Business Question: How much billing value is stuck in Pending vs Failed statuses?
SELECT
  payment_status,
  COUNT(*) AS bill_count,
  SUM(amount) AS total_amount
FROM billing
GROUP BY payment_status;
-- Interpretation: Pending (₹184,612) & Failed (₹193,212.94) exceed Paid revenue — high cash flow risk.

-- 5.3 Appointment -> Revenue Conversion Efficiency
-- Business Question: How effectively do appointments convert into paid revenue?
SELECT
  COUNT(DISTINCT a.appointment_id) AS total_appointments,
  COUNT(DISTINCT b.bill_id) AS total_bills,
  SUM(b.amount) AS total_revenue
FROM appointments a
LEFT JOIN treatments t
  ON a.appointment_id = t.appointment_id
LEFT JOIN billing b
  ON t.treatment_id = b.treatment_id
WHERE b.payment_status = 'Paid';
-- Interpretation: 64 paid appointments generated ₹173,424.90 in realized revenue.
-- NOTE: Filtering WHERE b.payment_status = 'Paid' evaluates only paid rows. For true
-- conversion rate across all appointments, use conditional aggregation without WHERE.


-- ============================================================================
-- PART 6: TRENDS, RISK & ANOMALY DETECTION
-- Objective: Identify payment failures, pricing outliers, and retention risks.
-- ============================================================================

-- 6.1 Payment Failure Risk Analysis
-- Business Question: How much revenue is lost/at risk due to failed transactions?
SELECT
  COUNT(*) AS failed_bill_count,
  SUM(amount) AS failed_amount
FROM billing
WHERE payment_status = 'Failed';
-- Interpretation: 67 failed bills totaling ₹193,212.94 represent immediate recovery opportunity.

-- 6.2 High-Cost Treatment Outlier Detection
-- Business Question: Are there treatments priced above Mean + 2 * StdDev?
SELECT
  treatment_id,
  treatment_type,
  cost
FROM treatments
WHERE cost > (
  SELECT AVG(cost) + 2 * STDDEV(cost)
  FROM treatments
);
-- Interpretation: 0 rows returned — confirms consistent pricing with no extreme outliers.

-- 6.3 Patient Utilization Risk (Single-Visit Patients)
-- Business Question: Which registered patients visited only once (churn risk)?
SELECT
  p.patient_id,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  COUNT(a.appointment_id) AS appointment_count
FROM patients p
LEFT JOIN appointments a
  ON p.patient_id = a.patient_id
GROUP BY p.patient_id, patient_name
HAVING appointment_count = 1;
-- Interpretation: 0 rows returned — indicates strong repeat engagement and low early churn.


-- ============================================================================
-- PART 7: TIME-SERIES ANALYSIS & RANKING
-- Objective: Identify top performers, seasonality, and visit sequences.
-- ============================================================================

-- 7.1 Rank Doctors by Total Appointments (Top Performers)
-- Business Question: Who are the top 5 busiest doctors?
SELECT
  CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
  d.specialization,
  COUNT(a.appointment_id) AS total_appointments
FROM doctors d
JOIN appointments a
  ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id, doctor_name, d.specialization
ORDER BY total_appointments DESC
LIMIT 5;
-- Interpretation: Dermatology & Pediatrics dominate top workload; monitor for burnout.

-- 7.2 Rank Treatments by Frequency
-- Business Question: Which treatments are performed most frequently?
SELECT
  treatment_type,
  COUNT(*) AS treatment_count,
  RANK() OVER (ORDER BY COUNT(*) DESC) AS frequency_rank
FROM treatments
GROUP BY treatment_type;
-- Interpretation: Chemotherapy ranks highest, followed closely by X-Ray and ECG diagnostics.

-- 7.3 Monthly Appointment Trend (Seasonality)
-- Business Question: How do appointment volumes fluctuate month-over-month?
SELECT
  YEAR(appointment_date) AS year,
  MONTH(appointment_date) AS month,
  COUNT(*) AS appointment_count
FROM appointments
GROUP BY year, month
ORDER BY year, month;
-- Interpretation: Reveals seasonal appointment demand for capacity & staffing planning.

-- 7.4 Monthly Revenue Trend
-- Business Question: How does realized monthly revenue fluctuate over time?
SELECT
  YEAR(bill_date) AS year,
  MONTH(bill_date) AS month,
  SUM(amount) AS total_revenue
FROM billing
WHERE payment_status = 'Paid'
GROUP BY year, month
ORDER BY year, month;
-- Interpretation: June and September emerge as peak revenue months.

-- 7.5 Appointment Sequence per Patient
-- Business Question: Number each patient's visits chronologically.
SELECT
  patient_id,
  appointment_id,
  appointment_date,
  ROW_NUMBER() OVER (PARTITION BY patient_id ORDER BY appointment_date) AS visit_number
FROM appointments;
-- Interpretation: Tracks repeat visit progression and chronic/ongoing care engagement.


-- ============================================================================
-- PART 8: STRATEGIC REPORTING & AUTOMATION (CTEs & VIEWS)
-- Objective: Enable reusable, management-ready reporting structures.
-- ============================================================================

-- 8.1 Patient Lifetime Value (PLV) CTE
-- Business Question: Calculate total visits, total spent, and average spend per patient.
WITH patient_ltv AS (
  SELECT
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    COUNT(DISTINCT a.appointment_id) AS total_visits,
    SUM(b.amount) AS total_spent,
    AVG(b.amount) AS avg_spend
  FROM patients p
  LEFT JOIN appointments a ON p.patient_id = a.patient_id
  LEFT JOIN billing b ON p.patient_id = b.patient_id AND b.payment_status = 'Paid'
  GROUP BY p.patient_id, patient_name
)
SELECT * FROM patient_ltv;
-- Interpretation: Highlights VIP patients (e.g., P005, P010, P012) and unpaid gaps.

-- 8.2 Patient Risk Segmentation CTE
-- Business Question: Flag patients with inactivity (>180 days), >=2 drop-offs, or pending bills.
WITH patient_risk AS (
  SELECT
    p.patient_id,
    MAX(a.appointment_date) AS last_visit,
    SUM(CASE WHEN a.status IN ('Cancelled','No-show') THEN 1 ELSE 0 END) AS dropoffs,
    SUM(CASE WHEN b.payment_status = 'Pending' THEN 1 ELSE 0 END) AS pending_payments
  FROM patients p
  LEFT JOIN appointments a ON p.patient_id = a.patient_id
  LEFT JOIN billing b ON p.patient_id = b.patient_id
  GROUP BY p.patient_id
)
SELECT *
FROM patient_risk
WHERE
  DATEDIFF(CURDATE(), last_visit) > 180
  OR dropoffs >= 2
  OR pending_payments >= 1;
-- Interpretation: Supports targeted retention campaigns & blocked revenue recovery.

-- 8.3 Patient 360 View (Reusable Database View)
-- Business Question: Create a unified front-desk view of patient history and spend.
CREATE OR REPLACE VIEW patient_360 AS
SELECT
  p.patient_id,
  CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
  COUNT(DISTINCT a.appointment_id) AS total_appointments,
  SUM(b.amount) AS total_spent,
  MAX(a.appointment_date) AS last_visit
FROM patients p
LEFT JOIN appointments a ON p.patient_id = a.patient_id
LEFT JOIN billing b ON p.patient_id = b.patient_id AND b.payment_status = 'Paid'
GROUP BY p.patient_id, patient_name;

SELECT * FROM patient_360;
-- Interpretation: Eliminates repetitive joins for front-desk & reporting dashboards.


-- ============================================================================
-- PART 9: RECOMMENDED INDEXES FOR PERFORMANCE OPTIMIZATION
-- ============================================================================
CREATE INDEX idx_appointments_date ON appointments(appointment_date(20));
CREATE INDEX idx_billing_status_date ON billing(payment_status(20), bill_date(20));
CREATE INDEX idx_treatments_type ON treatments(treatment_type(50));
CREATE INDEX idx_patients_id ON patients(patient_id(20));
