# Amazon Sales Analysis Dashboard (Power BI)

End-to-end sales, fulfillment, order-status, and state-level audit dashboard built on the **Amazon Sales Report (March 2022 – June 2022)** using **Google Sheets**, **PostgreSQL**, and **Power BI**.

## Dataset & Reconciliation Summary
- **Scope:** March 2022 – June 2022 (`amazon_sales_clean`)
- **Total Order Lines:** 128,975
- **Cancelled Orders:** 18,332 (14.21%)
- **Net Revenue:** ₹71.67M
- **Units Sold:** 117K
- **B2B Orders:** 871
- **Cross-Verification:** Core KPIs reconciled across Google Sheets, PostgreSQL, and Power BI.

## Dashboard Pages

### 1. Executive Overview
High-level KPIs, monthly net revenue trend, fulfillment vs. status breakdown, order status share, and top revenue categories.

![Executive Overview](images/page1_exceutive_overview.jpeg)

### 2. Orders & Category Deep Dive
Order-level transaction log with status color-coding, size-wise units sold, B2B vs. non-B2B split, and courier status breakdown.

![Orders & Category Deep Dive](images/page2_orders_categories.jpeg)

### 3. States & Audit
Top states by net revenue and cancellations, fulfillment channel comparison, and audit reconciliation notes.

![States & Audit](images/page3_states_audit.jpeg)

## Tools 
- **Data Cleaning & Validation:** Google Sheets, SQL (PostgreSQL)
- **Visualization & DAX:** Power BI Desktop
  
