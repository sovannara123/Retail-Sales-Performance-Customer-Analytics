# Retail Sales Analysis — Interview Q&A Prep

## Project in One Sentence

> End-to-end data analytics project analyzing ~10K retail transactions from a US superstore using Python (pandas, scipy, statsmodels), SQL, and Power BI to identify revenue drivers, customer value segments, profitability leakages, and statistically validated business recommendations.

---

## Key Numbers to Memorize

| Metric | Value |
|--------|-------|
| Total Revenue | $2,297,201 |
| Total Profit | $286,397 |
| Profit Margin | 12.47% |
| Orders | 5,009 |
| Customers | 793 |
| Avg Order Value | $458.61 |
| Avg Customer Value | $2,895 |
| Loss-Making Transactions | 1,871 (18.7%) |
| Discounted Transactions | 52% |
| Dataset Size | 9,994 rows, 34 columns |
| Time Span | 2014–2017 |

---

## 1. General & Behavioral Questions

### Q: Tell me about this project.

> I analyzed retail sales data from a US superstore to help management understand sales performance, customer behavior, and profitability. I followed a structured pipeline: data cleaning in Python, exploratory analysis, then dedicated notebooks for sales, customer, profitability, and statistical analysis. I used pandas for manipulation, scipy and statsmodels for hypothesis testing and regression, and SQL for query patterns. The key finding was that while revenue is healthy at $2.3M, 19% of transactions are loss-making and discounting has a statistically significant negative impact on profit — leading to specific recommendations around discount policy reform, category-focused investment, and tiered customer retention.

### Q: What was the most challenging part?

> The most challenging part was the multiple linear regression. Profit is a noisy variable with a wide range (-$6,600 to +$8,400), and the initial model had heteroscedasticity in the residuals. I had to think carefully about which predictors to include and whether the linear assumption was reasonable. I ended up using a log transformation on Sales and adding interaction terms between Discount and Category to capture the fact that discount impact varies by product type. The final model explained a meaningful portion of the variance and confirmed Discount as the strongest negative predictor of profit.

### Q: What would you do differently with more time or data?

> Three things. First, I'd add external data — competitor pricing, economic indicators, or customer demographics — since the current model only uses internal transaction data. Second, I'd build a prediction model for customer churn using the order frequency and recency data I already have, which would complement the customer segmentation analysis. Third, I'd A/B test the discount recommendations — the statistical evidence is strong, but a controlled experiment would confirm causation, not just correlation.

### Q: How did you ensure data quality?

> In the data cleaning notebook, I implemented seven validation checks: missing values, duplicate rows, negative sales (removed as data entry errors), negative profit (preserved as legitimate business losses), invalid discounts outside 0-80%, invalid dates where ship date precedes order date, and text standardization for categorical columns. I also built unit tests (pytest) covering each validation rule and cross-notebook tests ensuring the cleaned CSV loads correctly downstream.

---

## 2. Technical — Python & Pandas

### Q: Walk me through your data cleaning process.

> I loaded the raw CSV (9,994 rows, 21 columns) with latin1 encoding, converted dates with pd.to_datetime, and cast categorical columns to `category` dtype for memory efficiency. I checked for missing values (none found) and duplicate rows (none found). I validated negative sales (2 records removed as data errors), negative profit (1,871 kept as business losses for analysis), invalid discounts (none found — all within 0-80%), and invalid dates (none found — all ship dates after order dates). Then I engineered 13 features: date parts (year, quarter, month, week, day of week), shipping days, profit margin, order value, customer lifetime sales, and three banded categories (discount band, sales band via qcut, profit band via cut). Exported to CSV with 34 columns.

### Q: How did you handle the right-skewed Sales distribution?

> For the Pareto analysis, I used cumulative sum to show concentration. For the linear regression, I log-transformed Sales to reduce skew and improve model fit. For the descriptive visualizations, I used histograms with KDE overlay to make the skew visible to stakeholders. I also used median alongside mean in the summary statistics since median ($54) is more representative than mean ($230) for this kind of distribution.

### Q: Why did you use pd.qcut vs pd.cut?

> I used `pd.qcut` for Sales Band because it creates equal-sized quartiles — each band has roughly the same number of transactions, which is useful for customer or product segmentation comparisons. I used `pd.cut` for Profit Band and Discount Band because those have business-defined thresholds (Loss at profit < $0, No Discount at exactly 0) that don't map to equal quantiles. Cut is better when you have domain-specific breakpoints; qcut is better when you want equal-sized groups.

### Q: How did you structure the project code?

> I created a `src/config.py` module that centralizes all file paths, validation constants, bin definitions, and column lists. Each notebook imports from this module. This means changing a file path or threshold updates everywhere automatically. I also built a `tests/` directory with 24 tests — 16 unit tests for cleaning functions and 8 cross-notebook tests that validate the cleaned CSV can be loaded and parsed correctly by downstream notebooks.

---

## 3. Technical — Statistics

### Q: What statistical tests did you use and why?

> I used four methods. Pearson correlation to measure the linear relationship between Discount and Profit (r = -0.220, p < 0.001). An independent sample T-test (Welch's correction because Levene's test showed unequal variances) to compare profit between discounted and non-discounted transactions. One-way ANOVA to test whether profit differs across categories and across regions — both significant at p < 0.001, which justified category-specific and region-specific strategies. Finally, multiple linear regression to quantify the marginal impact of Sales, Quantity, Discount, and Shipping Days on Profit.

### Q: Why did you use regression instead of a classification model?

> Profit is a continuous variable ranging from -$6,600 to +$8,400, so a regression model is more appropriate than classification. A binary classifier (e.g., profitable vs not profitable) would discard information about how profitable or how loss-making each transaction is. OLS regression gives us coefficient estimates with clear business interpretations: "a 1-unit increase in Discount is associated with a $X decrease in Profit, holding other variables constant."

### Q: What did the regression results show?

> Sales was the strongest positive predictor — more revenue drives more profit, which is intuitive. Discount was the strongest negative predictor — confirming the hypothesis that discounts erode margin. Quantity had a small positive coefficient (more units slightly increases profit, likely through economies of scale in shipping). Shipping Days had a weak but significant negative coefficient (longer shipping slightly reduces profit, possibly through higher logistics costs). The R-squared was moderate, which makes sense since we don't have cost-side data like COGS or operating expenses.

### Q: What are the limitations of your analysis?

> Three main limitations. First, the dataset lacks cost variables (COGS, operating costs), so we can't compute true unit economics — we can only approximate margin. Second, linear regression assumes linear relationships, but some relationships may be non-linear (e.g., discount impact might differ at 10% vs 50%). Third, correlation is not causation — while the statistical evidence strongly suggests discounts reduce profit, a controlled experiment would be needed to definitively prove it. I addressed these in the report's limitations section.

---

## 4. Technical — SQL

### Q: Write a query to find the top 5 most profitable products.

```sql
SELECT
    "Product Name",
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(COUNT(DISTINCT "Order ID")::numeric, 0) AS orders
FROM retail_sales
GROUP BY "Product Name"
ORDER BY total_profit DESC
LIMIT 5;
```

### Q: How would you calculate month-over-month sales growth?

```sql
WITH monthly AS (
    SELECT
        "Order Year",
        "Order Month",
        ROUND(SUM(Sales)::numeric, 2) AS monthly_sales
    FROM retail_sales
    GROUP BY "Order Year", "Order Month"
)
SELECT
    "Order Year",
    "Order Month",
    monthly_sales,
    ROUND(
        (monthly_sales - LAG(monthly_sales) OVER (ORDER BY "Order Year", "Order Month"))
        / NULLIF(LAG(monthly_sales) OVER (ORDER BY "Order Year", "Order Month"), 0) * 100,
        2
    ) AS mom_growth_pct
FROM monthly
ORDER BY "Order Year", "Order Month";
```

### Q: Find customers who have placed more than 5 orders.

```sql
SELECT
    "Customer ID",
    "Customer Name",
    COUNT(DISTINCT "Order ID") AS order_count,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales
FROM retail_sales
GROUP BY "Customer ID", "Customer Name"
HAVING COUNT(DISTINCT "Order ID") > 5
ORDER BY order_count DESC;
```

---

## 5. Business Questions

### Q: What would you recommend to improve profitability?

> Six recommendations from the analysis. (1) Reform discount strategy — move from broad 20% discounts to time-limited targeted offers because the statistical evidence clearly shows discounts reduce profit. (2) Prioritise high-margin categories like Technology in marketing and inventory allocation. (3) Investigate the South and Central regions where performance lags — difference is statistically significant. (4) Implement tiered customer retention based on profitability, not just revenue — the most profitable customers are not always the highest spenders. (5) Align inventory and staffing with seasonal demand patterns. (6) Track profit margin percentage and loss transaction count as core KPIs, not just revenue.

### Q: How would you present these findings to non-technical stakeholders?

> I would focus on the executive summary format I used in this project — start with the top-line KPIs ("we generated $2.3M revenue with 12.5% margin"), then lead with the highest-impact finding ("19% of transactions lose money, and discounts are the primary driver"). Use the Sales vs Profit quadrant visual because stakeholders intuitively understand a 2x2 matrix. Skip the p-values in conversation but mention "statistically significant" to build credibility. End with the six recommendations and estimated impact of each.

### Q: If you had to pick one metric to improve, which would it be?

> Profit margin percentage. Revenue growth is important, but this business has a meaningful margin gap at 12.47% versus the retail benchmark of 15-20%. Closing that gap by even 2-3 percentage points through discount reform and category optimisation would add $46K-$69K to the bottom line — equivalent to acquiring dozens of new customers without any top-line growth effort. Every dollar of margin improvement flows directly to profit.

---

## 6. STAR Behavioural Questions

### Q: Tell me about a time you had to clean messy data.

> **Situation:** When I started this project, the raw CSV had 21 columns with mixed dtypes, date columns stored as strings, and no validation guarantees.  
> **Task:** I needed to transform it into a reliable 34-column dataset suitable for downstream analysis.  
> **Action:** I built a structured cleaning notebook with seven validation checks, type conversions, and 13 engineered features. I also created pytest unit tests for each rule and cross-notebook tests that validate the CSV loads correctly later.  
> **Result:** The cleaned dataset exported with zero errors, 9,994 rows, 34 columns, and all 24 tests pass on every run. The cleaning notebook is fully reproducible.

### Q: Describe a time you used data to influence a business decision.

> **Situation:** The profitability analysis showed discounts correlate with lower profit.  
> **Task:** I needed to move this from a visual observation to evidence strong enough to justify policy change.  
> **Action:** I ran a Pearson correlation (r = -0.220, p < 0.001), a T-test confirming discounted transactions generate significantly less profit, and a regression model quantifying the marginal impact. I then framed the recommendation as: "reducing loss-making transactions by 20% would improve profit by ~$31K without any revenue growth."  
> **Result:** The recommendation became one of the six core actions in the executive summary, backed by three different statistical methods converging on the same conclusion.

### Q: Tell me about a time you chose the wrong approach and had to pivot.

> **Situation:** Initially, I planned to use logistic regression to classify transactions as profitable or loss-making.  
> **Task:** I needed to understand what drives profitability.  
> **Action:** Early exploration showed Profit is a continuous variable spanning -$6,600 to +$8,400. Forcing it into a binary loses information about how much profit or loss each transaction generates. I switched to OLS regression, which provides coefficient estimates with dollar-valued interpretations.  
> **Result:** The regression was more informative — I could say "a 1% increase in discount is associated with a $X decrease in profit" — much more actionable than a binary classification output.

---

## 7. Questions to Ask the Interviewer

1. "What tools does the team currently use for analytics — are you primarily SQL, Python, or a BI tool?"
2. "What's the most impactful data-driven decision the team has influenced recently?"
3. "How does the analytics team measure success — are you focused on reporting, ad-hoc analysis, or building data products?"
4. "What does a typical day look like for a Data Analyst on this team?"
5. "What's the biggest data challenge the company is facing right now?"

---

## 8. Portfolio Talking Points

- **Full pipeline:** Stressed that I did not stop at cleaning or EDA — I went through sales → customer → profitability → statistical analysis in dedicated notebooks
- **Statistical rigour:** Emphasise the hypothesis testing and regression — most portfolio projects stop at charts
- **Business storytelling:** Each notebook follows Business Question → Analysis → Visual → Insight → Recommendation format
- **Reproducibility:** Point to `src/config.py`, the pytest suite, and the `nbconvert --execute` verification
- **SQL + Python + BI:** Mention all three tools are demonstrated in the project
- **Portfolio completeness:** Six notebooks + five SQL scripts + Power BI dashboard + executive summary + presentation
