# Egypt Retail Sales Analysis & Interactive Dashboard (2024–2025)

## Project Overview
End-to-end retail sales analysis covering order transactions across Egypt from 2024 to 2025. The project spans automated data cleaning in Power Query (M), dynamic formula-based summary modeling in Excel, interactive dashboard visualization, and commercial recommendations.

## Key Metrics (2024–2025)
* **Total Revenue:** EGP 5,577,065.50
* **Total Profit:** EGP 728,812.37 (13.1% profit margin)
* **Total Orders:** 988 cleaned transactions (from 1,045 raw rows)
* **Average Order Value (AOV):** EGP 5,644.80
* **Active Customers:** 281 across 18 products

## Analytical Workflow & Workbook Structure
* `Original Dataset`: 1,045 raw order records across 19 columns prior to cleaning.
* `Cleaned Dataset`: 988 standardized order records across 20 columns with engineered time and shipping fields (`Order Year`, `Order Quarter`, `Order Month`, `Days to Ship`).
* `PQ Script` (`power_query_script.m`): Power Query M steps for deduplication, text and date standardization, lookup-based imputation for missing customer names, unit prices, and regions, and recalculation of missing sales values.
* `Analysis`: Summary tables built with `SUMIFS`, `COUNTIFS`, and `AVERAGEIFS` across category, region, customer segment, quarterly/monthly trends, and top 10 products and customers.
* `Calc` & `Dashboard`: Filter-driven supporting tables and an interactive dashboard controlled by `Year`, `Region`, `Category`, and `Segment` selectors.
* `Insights`: Key findings and actionable recommendations across seasonality, category margins, discount impact, revenue concentration, and regional delivery times.

## Key Findings & Recommendations
* **Seasonality & Growth:** Sales grew 14.0% from 2024 (EGP 2,605,854) to 2025 (EGP 2,971,212), with November and December contributing 21.2% of total sales. Prioritize Q4 stock and campaigns while running targeted spring/summer promotions.
* **Revenue vs. Margin:** Electronics leads sales at 62.3% (10.8% profit margin), while Office Supplies delivers the highest margin at 25.4%. Pair high-margin items and accessories with core electronics purchases.
* **Discount Impact:** Un-discounted orders achieve a 16.9% profit margin compared to 4.0% for orders with discounts of 15% or higher. Limit routine discounts to 10% and reserve deeper discounts for clearance or peak seasons.
* **Concentration:** Top 10 products generate 87.5% of total revenue and Greater Cairo accounts for 35.9%, while the top 10 customers contribute 14.2%. Expand localized campaigns in Delta and Canal alongside loyalty programs for top products.
* **Delivery Speed:** Average shipping takes 2.0 days in Greater Cairo versus 5.5 days in Upper Egypt. Improve fulfillment speed or regional distribution coverage for Upper Egypt.

## How to Use
1. Open `Sales_Analysis_Dashboard.xlsx` in Microsoft Excel.
2. Refresh connections/calculations if needed, and use the selector dropdowns on the `Dashboard` sheet (`Year`, `Region`, `Category`, `Segment`) to explore filtered views.
3. Inspect `power_query_script.m` or the `PQ Script` tab to review the data transformation pipeline.
