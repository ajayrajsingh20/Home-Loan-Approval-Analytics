-- Home Loan Approval Analytics | SQLite
-- Original queries extracted from the project notebook.

-- Query 01: Overall Retail Portfolio KPIs
SELECT
    COUNT(*) AS total_applications,
    SUM(loan_approved) AS approved,
    COUNT(*) - SUM(loan_approved) AS rejected,
    ROUND(AVG(loan_approved) * 100, 2)
        AS approval_rate_pct,
    ROUND((1 - AVG(loan_approved)) * 100, 2)
        AS rejection_rate_pct,
    ROUND(SUM(loan_amount), 2)
        AS total_requested_amount,
    ROUND(AVG(loan_amount), 2)
        AS avg_requested_amount
FROM retail_applications;

-- Query 02: Product-wise Approval Performance
SELECT
    loan_purpose,
    COUNT(*) AS applications,
    SUM(loan_approved) AS approved,
    COUNT(*) - SUM(loan_approved) AS rejected,
    ROUND(AVG(loan_approved) * 100, 2)
        AS approval_rate_pct,
    ROUND(AVG(loan_amount), 2)
        AS avg_requested_amount
FROM retail_applications
GROUP BY loan_purpose
ORDER BY approval_rate_pct DESC;

-- Query 03: CIBIL Score Segmentation
WITH credit_segments AS (

    SELECT
        loan_approved,
        CASE
            WHEN cibil_score < 550 THEN '300-549'
            WHEN cibil_score < 650 THEN '550-649'
            WHEN cibil_score < 700 THEN '650-699'
            WHEN cibil_score < 750 THEN '700-749'
            ELSE '750-900'
        END AS cibil_band

    FROM home_loan_applications
)

SELECT
    cibil_band,
    COUNT(*) AS applications,
    SUM(loan_approved) AS approved,
    COUNT(*) - SUM(loan_approved) AS rejected,
    ROUND(AVG(loan_approved) * 100, 2)
        AS approval_rate_pct
FROM credit_segments
GROUP BY cibil_band
ORDER BY cibil_band;

-- Query 04: Previous Defaults vs Approval
SELECT
    previous_loan_defaults,
    COUNT(*) AS applications,
    SUM(loan_approved) AS approved,
    COUNT(*) - SUM(loan_approved) AS rejected,
    ROUND(AVG(loan_approved) * 100, 2)
        AS approval_rate_pct,
    ROUND((1 - AVG(loan_approved)) * 100, 2)
        AS rejection_rate_pct
FROM home_loan_applications
GROUP BY previous_loan_defaults
ORDER BY previous_loan_defaults;

-- Query 05: Employment Profile Analysis
SELECT
    employment_type,
    COUNT(*) AS applications,
    SUM(loan_approved) AS approved,
    ROUND(AVG(loan_approved) * 100, 2)
        AS approval_rate_pct,
    ROUND(AVG(annual_income_verified) / 12, 2)
        AS avg_monthly_verified_income,
    ROUND(AVG(employment_tenure_years), 2)
        AS avg_employment_tenure
FROM home_loan_applications
GROUP BY employment_type
HAVING COUNT(*) >= 30
ORDER BY approval_rate_pct DESC;

-- Query 06: Financial Affordability Analysis
SELECT
    CASE
        WHEN loan_approved = 1 THEN 'Approved'
        ELSE 'Rejected'
    END AS loan_status,

    COUNT(*) AS applications,

    ROUND(AVG(monthly_verified_income), 2)
        AS avg_monthly_income,

    ROUND(AVG(emi_obligations), 2)
        AS avg_existing_emi,

    ROUND(AVG(calculated_dti) * 100, 2)
        AS avg_existing_dti_pct,

    ROUND(AVG(calculated_lti), 2)
        AS avg_loan_to_income,

    ROUND(AVG(proposed_foir_pct), 2)
        AS avg_estimated_foir_pct,

    COUNT(monthly_verified_income)
        AS verified_income_records

FROM home_loan_applications
GROUP BY loan_approved;

-- Query 07: Yearly Home Loan Approval Trend
SELECT
    strftime('%Y', application_date)
        AS application_year,

    COUNT(*) AS applications,

    SUM(loan_approved) AS approved,

    COUNT(*) - SUM(loan_approved) AS rejected,

    ROUND(AVG(loan_approved) * 100, 2)
        AS approval_rate_pct

FROM home_loan_applications
GROUP BY application_year
ORDER BY application_year;

-- Query 08: Monthly Growth Using LAG()
WITH monthly_summary AS (

    SELECT
        strftime('%Y-%m', application_date)
            AS application_month,

        COUNT(*) AS applications,

        SUM(loan_approved) AS approved,

        AVG(loan_approved) * 100
            AS approval_rate_pct

    FROM home_loan_applications
    GROUP BY application_month
),

monthly_comparison AS (

    SELECT
        *,
        LAG(applications) OVER (
            ORDER BY application_month
        ) AS previous_month_applications,

        LAG(approval_rate_pct) OVER (
            ORDER BY application_month
        ) AS previous_approval_rate

    FROM monthly_summary
)

SELECT
    application_month,
    applications,
    approved,
    ROUND(approval_rate_pct, 2)
        AS approval_rate_pct,

    previous_month_applications,

    ROUND(
        100.0 *
        (applications - previous_month_applications)
        / NULLIF(previous_month_applications, 0),
        2
    ) AS mom_application_growth_pct,

    ROUND(
        approval_rate_pct - previous_approval_rate,
        2
    ) AS approval_rate_change_pp

FROM monthly_comparison
ORDER BY application_month;

-- Query 09: Product Ranking Using Window Function
WITH product_summary AS (

    SELECT
        loan_purpose,
        COUNT(*) AS applications,
        SUM(loan_approved) AS approved,
        AVG(loan_approved) * 100
            AS approval_rate_pct

    FROM retail_applications
    GROUP BY loan_purpose
)

SELECT
    loan_purpose,
    applications,
    approved,
    ROUND(approval_rate_pct, 2)
        AS approval_rate_pct,

    RANK() OVER (
        ORDER BY approval_rate_pct DESC
    ) AS approval_rate_rank,

    ROUND(
        100.0 * applications
        / SUM(applications) OVER (),
        2
    ) AS portfolio_share_pct

FROM product_summary
ORDER BY approval_rate_rank;

-- Query 10: Home Loan Credit History Segments
WITH credit_history AS (

    SELECT
        loan_approved,

        CASE
            WHEN previous_loan_defaults = 0
                THEN 'No Previous Defaults'
            WHEN previous_loan_defaults = 1
                THEN 'One Previous Default'
            ELSE 'Multiple Previous Defaults'
        END AS default_history,

        CASE
            WHEN cibil_score < 650
                THEN 'Below 650'
            WHEN cibil_score < 750
                THEN '650-749'
            ELSE '750 and Above'
        END AS cibil_band

    FROM home_loan_applications
)

SELECT
    default_history,
    cibil_band,
    COUNT(*) AS applications,
    SUM(loan_approved) AS approved,
    ROUND(AVG(loan_approved) * 100, 2)
        AS approval_rate_pct

FROM credit_history
GROUP BY default_history, cibil_band
HAVING COUNT(*) >= 10
ORDER BY default_history, cibil_band;

-- Query 11: ML Confusion Matrix Using INNER JOIN
WITH prediction_analysis AS (

    SELECT
        h.applicant_id,
        h.loan_approved AS actual_status,
        p.predicted_approval AS predicted_status,

        CASE
            WHEN h.loan_approved = 1
                 AND p.predicted_approval = 1
                THEN 'True Positive'

            WHEN h.loan_approved = 0
                 AND p.predicted_approval = 0
                THEN 'True Negative'

            WHEN h.loan_approved = 0
                 AND p.predicted_approval = 1
                THEN 'False Positive'

            ELSE 'False Negative'
        END AS prediction_category

    FROM home_loan_applications h

    INNER JOIN model_predictions p
        ON h.applicant_id = p.applicant_id
)

SELECT
    prediction_category,
    COUNT(*) AS records,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_test_records

FROM prediction_analysis
GROUP BY prediction_category
ORDER BY records DESC;

-- Query 12: Prediction Coverage Using LEFT JOIN
SELECT
    CASE
        WHEN p.applicant_id IS NULL
            THEN 'Training Period - No Test Prediction'
        ELSE 'Testing Period - Prediction Available'
    END AS prediction_coverage,

    COUNT(*) AS applications,

    SUM(h.loan_approved) AS actual_approved,

    COUNT(p.applicant_id)
        AS available_predictions,

    ROUND(AVG(h.loan_approved) * 100, 2)
        AS actual_approval_rate_pct

FROM home_loan_applications h

LEFT JOIN model_predictions p
    ON h.applicant_id = p.applicant_id

GROUP BY prediction_coverage;
