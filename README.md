[readme (1).md](https://github.com/user-attachments/files/35916367/readme.1.md)
# E-Commerce Web Funnel, Channel A/B Testing & Conversion Modeling

An end-to-end experimentation and predictive analytics case study rolling **messy-data clickstream ETL**, **funnel drop-off analysis**, **A/B statistical power & hypothesis testing**, and **leakage-free Logistic Regression** (`ROC-AUC = 0.8695`, `Accuracy = 82.6%`, `Brier = 0.115`) into one pipeline across **51,442 web sessions** (`10%` deterministic sample of `2.43M+` BigQuery events).

## Tech Stack
* **Cloud SQL & ETL:** Google BigQuery (`bigquery-public-data.thelook_ecommerce.events` — `FARM_FINGERPRINT` sampling, `ARRAY_AGG` entry-URI extraction, funnel flags)
* **Messy-Data Cleaning & Experimentation:** Python (`pandas`, `scipy.stats`, `statsmodels`, `seaborn`), Jupyter Notebook
* **Predictive Modeling:** `scikit-learn` Logistic Regression (de-duplicated, leakage-free entry & browsing features)

## Key Findings & Commercial Impact
* **Messy-Data & Target-Leakage Audit:** Flagged **8,777** zero-duration bounce sessions (`17.06%`) and **8,956** repeated cart-ping sessions (`17.41%`), parsed raw `entry_uri` paths into `entry_page_type` and `entry_department`, and caught **100% target leakage** in `is_logged_in` (`user_id` is only populated on completed orders in this schema), excluding it alongside duplicate `hit_home` before modeling.
* **Funnel & Entry-Page Split (+$511K Net Upside):** Overall conversion is **33.34%** (`17,152 / 51,442`) and cart-to-purchase is **49.91%**. Entry page drives a massive split (`chi2 = 24,880.81, p < 0.001`): `home` (`100.0%`) and `department` (`34.09%`) entries convert, whereas direct `product` entries drop off (`0.0%`). A `5%` recovery lift on product entries unlocks **8,486 incremental completed orders (+$511K net realized revenue** at `$60.24` avg completed item revenue).
* **Channel A/B Tests & 63-Day Power Gate:** `Organic` (`34.83%`) edges out `Facebook` (`33.10%`), though differences across traffic sources (`chi2 = 3.12, p = 0.539`) and browsers (`p = 0.883`) are underpowered. At `499` daily site sessions, reaching **15,675 sessions per arm** (`+1.5pp` MDE, `80%` power, `alpha = 0.05`) requires **~63 days (~9 weeks)**—with a **guardrail** holding cancellations `<= 16.46%` while testing **Adwords** (`15,520`) and **Facebook** (`5,214`) department-landing redirects.
* **Predictive Conversion Model & Causality Caveat:** Excluding leaky and collinear features, Logistic Regression predicts purchase conversion with **0.8695 test ROC-AUC**, **82.6% accuracy**, and **0.115 Brier calibration**. Because homepage visitors may carry higher pre-existing intent, the randomized A/B test—not this observational model—serves as the causal decision gate.

## Repository Files
* [thelook\_web\_funnel\_session\_etl.sql](https://www.google.com/search?q=thelook_web_funnel_session_etl.sql) — BigQuery SQL pipeline rolling 2.43M clickstream events into 51,442 session records.
* [ecommerce\_funnel\_ab\_ml.ipynb](https://www.google.com/search?q=ecommerce_funnel_ab_ml.ipynb) — Jupyter Notebook for messy-data cleaning, A/B power & hypothesis tests, and Logistic Regression.
* [thelook\_funnel\_scored.csv](https://www.google.com/search?q=thelook_funnel_scored.csv) — Cleaned, URI-parsed, and model-scored session dataset.
* [ecommerce\_funnel\_ab\_ml\_case\_study.pdf](https://www.google.com/search?q=ecommerce_funnel_ab_ml_case_study.pdf) — 7-slide visual presentation deck.
