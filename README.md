# Home Loan Approval Analytics

End-to-end banking analytics portfolio project using Python, machine learning, SQLite, Excel and Power BI to investigate loan approval outcomes in a synthetic Indian retail lending dataset.

## Business objectives

- Measure retail and home loan approval performance.
- Explore associations between approval, credit history, employment and affordability.
- Compare classification models for predicting recorded approval outcomes.
- Build an interactive dashboard for portfolio monitoring.

## Dataset

Source: [Synthetic Indian Retail Loan Approval Dataset — Kaggle](https://www.kaggle.com/datasets/rahulp1102/synthetic-indian-retail-loan-approval-dataset).

- 10,000 retail applications, 43 original features/fields (including the target and identifier).
- 2,782 home loan applications; January 2020–June 2024.
- Target: `loan_approved` (1 = approved, 0 = rejected).
- Synthetic data; not actual bank customer records.

## Workflow

1. Data understanding, missing-value analysis and validation.
2. Exploratory analysis and statistical association testing.
3. Feature engineering: calculated DTI, LTI, estimated EMI and proposed FOIR.
4. Machine learning: dummy baseline, logistic regression and random forest; chronological train/test split and training-only preprocessing.
5. SQLite analytics: 12 queries covering segmentation, trends, window functions, ranking and joins.
6. Excel pivot analysis and interactive Power BI reporting using DAX.

## Key portfolio metrics

| Metric | Result |
|---|---:|
| Retail applications | 10,000 |
| Retail approval rate | 55.89% |
| Home loan applications | 2,782 |
| Approved | 1,652 |
| Rejected | 1,130 |
| Home loan approval rate | 59.38% |
| Total requested amount | INR 437.08 crore |
| Average requested amount | INR 15.71 lakh |
| Average calculated DTI | 23.24% |
| Average calculated LTI | 5.44x |
| Average proposed FOIR | 91.22% |

## Machine learning results

Logistic regression was selected using training cross-validation ROC-AUC. The chronological split contains 2,222 training and 560 test applications. The classification threshold is 0.5.

| Model | Test accuracy | Test F1 | Test ROC-AUC |
|---|---:|---:|---:|
| Dummy baseline | 57.68% | 0.7316 | 0.5000 |
| Logistic regression | 82.86% | 0.8584 | 0.8846 |
| Random forest | 79.64% | 0.8371 | 0.8652 |

Selected model mean training CV ROC-AUC: **0.8820**. Test confusion matrix: TN = 173, FP = 64, FN = 32, TP = 291 (approval is the positive class).

Offered interest rate and derived proposed EMI/FOIR were excluded from model inputs to reduce potential decision-stage leakage. Demographic attributes were reserved for exploratory audits rather than prediction.

## Business findings

- Approval increases from 16.17% in the CIBIL 300–549 group to 82.35% in the 750–900 group.
- Applicants with zero previous defaults have a 72.68% approval rate, compared with 2.99% for three previous defaults.
- Private salaried applicants form the largest employment segment (1,137 applications).
- Approval declines from 61.55% in 2020 to 56.37% in January–June 2024.
- Approved applications have lower average calculated DTI (21.91%) and proposed FOIR (84.26%) than rejected applications (25.19% and 101.38%, respectively).

These are descriptive associations in synthetic data, not causal findings or lending rules.

## Power BI dashboard

![Home Loan Approval Dashboard](images/Home_Loan_Dashboard.png)

The single-page report contains nine KPI cards, four analytical charts and dropdown slicers for application year, employment type, CIBIL group and city tier. Test model accuracy is intentionally independent of portfolio slicers.

## Repository structure

```text
Home-Loan-Approval-Analytics/
├── data/                 # Dataset or source instructions
├── notebooks/            # Python analysis and ML notebook
├── sql/                  # SQLite database and analytical queries
├── excel/                # Excel analysis
├── powerbi/              # Power BI report
├── images/               # Dashboard preview
├── models/               # Model and metadata
├── results/              # Evaluation and audit outputs
├── documentation/        # Supporting documentation
├── requirements.txt
└── README.md
```

## Reproduce the project

1. Obtain the original dataset from Kaggle and place it in the data directory, subject to its license.
2. Install the Python dependencies (pandas, numpy, scipy, matplotlib, seaborn, scikit-learn, joblib and openpyxl as needed).
3. Open `notebooks/home_loan_approval_analysis.ipynb`, adjust Kaggle-specific input/output paths for your environment and run the cells in order.
4. Open the generated SQLite database and execute `sql/loan_analytics_queries.sql`.
5. Open the Excel workbook and Power BI report; update local data-source paths if necessary.

## Limitations and future scope

- Synthetic approval labels do not establish actual repayment risk or default probability.
- Full-dataset exploratory analysis preceded the split, so test performance is exploratory rather than untouched external validation.
- Property valuation and co-applicant income are unavailable; true LTV and combined affordability cannot be calculated.
- Proposed FOIR uses estimated EMI and may be unusually high in synthetic records.
- 2024 covers only the first half of the year.
- Future work: external validation, calibration, fairness evaluation, and monitoring on appropriately authorized real-world data.

**Intended use:** educational analytics portfolio only; not a production credit decision system. Verify dataset redistribution permissions before publishing raw or derived data files.
