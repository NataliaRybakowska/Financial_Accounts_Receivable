
/*
PROJECT: Financial Accounts Receivable Analysis
DATABASE: Financial_Analytics
TOOLS: SQL Server 2022, SSMS

PURPOSE:
Analysis of invoices, payments, outstanding balances
and data quality issues.
*/

USE Financial_Analytics;
GO


/* =====================================================
   1. DATA VALIDATION
   ===================================================== */

-- Number of records in both tables

SELECT
    (SELECT COUNT(*) FROM dbo.invoices) AS total_invoices,
    (SELECT COUNT(*) FROM dbo.payments) AS total_payments;
GO

-- Invoice status distribution

SELECT
    status,
    COUNT(*) AS invoice_count,
    SUM(amount) AS total_invoice_amount
FROM dbo.invoices
GROUP BY status
ORDER BY status;
GO

-- Duplicate invoice IDs

SELECT
    id,
    COUNT(*) AS occurrences
FROM dbo.invoices
GROUP BY id
HAVING COUNT(*) > 1;
GO

-- Duplicate payment IDs

SELECT
    id,
    COUNT(*) AS occurrences
FROM dbo.payments
GROUP BY id
HAVING COUNT(*) > 1;
GO

-- Payments referencing non-existing invoices

SELECT
    COUNT(*) AS invalid_invoice_references
FROM dbo.payments p
LEFT JOIN dbo.invoices i
    ON p.invoice_id = i.id
WHERE i.id IS NULL;
GO

-- Invoice payment_id reference quality

SELECT
    payment_id_check,
    COUNT(*) AS invoice_count
FROM dbo.invoices
GROUP BY payment_id_check;
GO


/* =====================================================
   2. INVOICE PAYMENT DISTRIBUTION
   ===================================================== */

SELECT
    payment_count,
    COUNT(*) AS invoice_count
FROM dbo.invoices
GROUP BY payment_count
ORDER BY payment_count;
GO


/* =====================================================
   3. PAYMENT ANALYSIS
   ===================================================== */

-- Total payments and total payment value

SELECT
    COUNT(*) AS payment_count,
    SUM(amount) AS total_payments
FROM dbo.payments;
GO

-- Payments by payment method

SELECT
    payment_method,
    COUNT(*) AS payment_count,
    SUM(amount) AS total_amount
FROM dbo.payments
GROUP BY payment_method
ORDER BY total_amount DESC;
GO

-- Payments by month

SELECT
    YEAR(payment_date) AS payment_year,
    MONTH(payment_date) AS payment_month,
    COUNT(*) AS payment_count,
    SUM(amount) AS total_amount
FROM dbo.payments
GROUP BY
    YEAR(payment_date),
    MONTH(payment_date)
ORDER BY
    payment_year,
    payment_month;
GO


/* =====================================================
   4. INVOICE BALANCE ANALYSIS
   ===================================================== */

-- Payment balance for each invoice

SELECT
    i.id AS invoice_id,
    i.amount AS invoice_amount,
    COALESCE(SUM(p.amount), 0) AS total_paid,
    i.amount - COALESCE(SUM(p.amount), 0) AS difference
FROM dbo.invoices i
LEFT JOIN dbo.payments p
    ON i.id = p.invoice_id
GROUP BY
    i.id,
    i.amount
ORDER BY difference DESC;
GO

-- Classification of invoices:
-- Underpayment, exact settlement or overpayment

WITH InvoiceBalances AS (
    SELECT
        i.id,
        i.amount - COALESCE(SUM(p.amount), 0) AS difference
    FROM dbo.invoices i
    LEFT JOIN dbo.payments p
        ON i.id = p.invoice_id
    GROUP BY
        i.id,
        i.amount
)
SELECT
    CASE
        WHEN difference > 0 THEN 'Underpayment'
        WHEN difference = 0 THEN 'Settled'
        ELSE 'Overpayment'
    END AS payment_status,
    COUNT(*) AS invoice_count,
    SUM(difference) AS total_difference,
    AVG(ABS(difference)) AS average_difference
FROM InvoiceBalances
GROUP BY
    CASE
        WHEN difference > 0 THEN 'Underpayment'
        WHEN difference = 0 THEN 'Settled'
        ELSE 'Overpayment'
    END
ORDER BY payment_status;
GO


/* =====================================================
   5. INVOICE STATUS VS ACTUAL PAYMENTS
   ===================================================== */

-- Comparison of invoice status and payment coverage

SELECT
    i.status,
    COUNT(*) AS invoice_count,
    SUM(i.amount) AS invoice_value,

    SUM(CASE
        WHEN COALESCE(p.total_paid, 0) = 0
        THEN 1 ELSE 0
    END) AS unpaid_invoices,

    SUM(CASE
        WHEN COALESCE(p.total_paid, 0) > 0
         AND COALESCE(p.total_paid, 0) < i.amount
        THEN 1 ELSE 0
    END) AS partially_paid_invoices,

    SUM(CASE
        WHEN COALESCE(p.total_paid, 0) >= i.amount
        THEN 1 ELSE 0
    END) AS fully_covered_invoices

FROM dbo.invoices i

LEFT JOIN (
    SELECT
        invoice_id,
        SUM(amount) AS total_paid
    FROM dbo.payments
    GROUP BY invoice_id
) p
    ON i.id = p.invoice_id

GROUP BY i.status
ORDER BY i.status;
GO


/* =====================================================
   6. IDENTIFICATION OF STATUS INCONSISTENCIES
   ===================================================== */

SELECT
    i.id AS invoice_id,
    i.status,
    i.amount AS invoice_amount,
    COALESCE(p.total_paid, 0) AS total_paid,

    i.amount - COALESCE(p.total_paid, 0) AS difference,

    CASE
        WHEN i.status = 'paid'
         AND COALESCE(p.total_paid, 0) < i.amount
            THEN 'Paid - insufficient coverage'

        WHEN i.status = 'overdue'
         AND COALESCE(p.total_paid, 0) >= i.amount
            THEN 'Overdue - fully covered'

        WHEN i.status = 'pending'
         AND COALESCE(p.total_paid, 0) >= i.amount
            THEN 'Pending - fully covered'
    END AS identified_issue

FROM dbo.invoices i

LEFT JOIN (
    SELECT
        invoice_id,
        SUM(amount) AS total_paid
    FROM dbo.payments
    GROUP BY invoice_id
) p
    ON i.id = p.invoice_id

WHERE
    (i.status = 'paid'
     AND COALESCE(p.total_paid, 0) < i.amount)

    OR

    (i.status IN ('overdue', 'pending')
     AND COALESCE(p.total_paid, 0) >= i.amount)

ORDER BY
    i.status,
    i.id;
GO


/* =====================================================
   END OF ANALYSIS
   ===================================================== */
