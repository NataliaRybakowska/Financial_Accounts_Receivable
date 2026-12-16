# Financial Accounts Receivable Analysis

## Project Overview

This project focuses on analyzing accounts receivable and financial transactions using a synthetic financial dataset.

The objective is to evaluate invoice payment statuses, identify outstanding balances and overpayments, analyze payment patterns, and detect inconsistencies in financial records.

The project combines data cleaning, SQL-based financial analysis, and interactive data visualization in Power BI.

## Business Objectives

- Analyze invoice amounts and payment statuses.
- Identify unpaid, partially paid, and overpaid invoices.
- Analyze payment methods and monthly payment trends.
- Validate relationships between invoices and payments.
- Detect inconsistencies between declared invoice statuses and actual payment records.
- Present key financial metrics through an interactive dashboard.

## Tools & Technologies

- **Microsoft Excel** – data cleaning and initial data quality checks.
- **SQL Server 2022** – data querying, transformation, and financial analysis.
- **SQL Server Management Studio (SSMS)** – SQL development and execution.
- **Microsoft Power BI** – data visualization, KPI reporting, and interactive dashboard development.
- **GitHub** – project documentation and version control.

## Dataset

The project uses the Financial Transaction Insights synthetic dataset.

- 200 invoices
- 150 payments
- Invoice and payment records covering 2022–2023

Source: https://databasesample.com/datasets/financial-transaction-insights

License: CC0 1.0 (as stated by the dataset provider).

## Key Analyses

1. Invoice status distribution.
2. Payment distribution across invoices.
3. Payment methods and monthly payment trends.
4. Invoice-level payment balance analysis.
5. Identification of overpayments and underpayments.
6. Data quality validation.
7. Comparison of declared invoice statuses with actual payment coverage.

## Key Findings

- 200 invoices with a total value of 639,987.58.
- 150 payments with a total value of 520,989.57.
- 141 invoices showed an outstanding balance.
- 59 invoices showed an overpayment.
- 67 invoices were flagged for inconsistencies between their declared status and payment coverage.

## Data Quality Observations

The analysis identified inconsistencies in invoice payment references and differences between declared invoice statuses and aggregated payment amounts.

These findings were treated as data quality issues requiring further investigation rather than automatically corrected.

## Power BI Dashboard
![Power BI Dashboard](dashboard_preview.png)
An interactive Power BI dashboard was developed to present the main findings.

The dashboard includes:

- Total Invoice Amount
- Total Payments
- Total Invoices
- Overdue Invoices
- Overdue Amount
- Invoice Status Distribution
- Payment Methods Distribution
- Monthly Payments Trend
- Invoice Amount by Status

Interactive filters allow users to explore the data by invoice status, payment method, and issue date.

## Project Structure

```text
Financial_Accounts_Receivable/
│
├── data/
│   ├── data_raw/
│   └── data_processed/
│
├── sql/
│   └── financial_accounts_receivable_analysis.sql
│
├── Financial_Accounts_Receivable_Analysis.pbix
│
└── README.md
```

## Project Status

**Completed:** Data cleaning, SQL analysis, and Power BI dashboard development.

**Next steps:** Further development of the financial analytics portfolio.

## Author

Data Analytics Portfolio Project