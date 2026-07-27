# Project Assessment: 6.5 / 10

## What's Good (+)

| Area | Score | Notes |
|---|---|---|
| Structure | 8 | Clean numbered notebooks, star schema, separate SQL/tests/visuals |
| Database | 8 | Physical tables with PKs, FKs, indexes, serial keys — proper star schema |
| SQL | 7 | Covers multiple domains, uses window functions and CTEs |
| Tests | 7 | Real unit tests exist for cleaning logic |
| Documentation | 7 | Data dictionary, executive summary, README, interview Q&A |

## What's Not Good (-)

| Area | Score | Why |
|---|---|---|
| Notebooks | 5 | Read from flat CSV, not the database. Star schema is disconnected from the notebook pipeline. |
| Analytics depth | 5 | Basic sums/avgs/rankings only. No forecasting, regression, RFM segmentation, or LTV modeling. |
| Reproducibility | 4 | No Makefile, no single rebuild script, hardcoded CSV path, no Docker. |
| Power BI | 4 | .pbix is gitignored. No documentation of the data model inside it. |
| Version control | 5 | No .gitignore for notebook output, no branching strategy, local hostname in author field. |
| Automation | 3 | No CI, no linting, no automated test runner. |
| Missing | 2 | No API, no live dashboard, no deployment. Local-only with no way to share without a screen share. |

## Bottom Line

Good junior portfolio project — shows understanding of dimensional modeling, SQL, and basic ETL. Needs more for senior analytics or data engineering roles. Priority improvements: deploy the dashboard, automate the build, deepen analysis (RFM, forecasting), connect notebooks to the database.
