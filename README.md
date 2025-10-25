# EDA-Layoffs

## Project Overview
This project analyzes global tech layoffs between **2020 and 2023** using **MySQL**.  
It includes two main parts:
1. **Data Cleaning** – preparing and standardizing raw data.  
2. **Exploratory Data Analysis (EDA)** – finding patterns and trends in layoffs.

The dataset (`layoffs.csv`) contains information about companies, industries, countries, and the number of employees laid off.

---

## Data Cleaning
Key steps performed in SQL:
- Removed duplicates using `ROW_NUMBER()` and `PARTITION BY`.  
- Trimmed and standardized text fields (`TRIM()`, `RTRIM()`).  
- Cleaned country names (e.g., “United States.” → “United States”).  
- Converted date strings to the `DATE` format.  
- Filled missing `industry` values by matching companies.  
- Deleted rows with empty `total_laid_off` and `percentage_laid_off`.  

The cleaned data was stored in the table **`layoffs_staging2`**.

---

## Exploratory Data Analysis (EDA)
Main analyses:
- Total layoffs by **company**, **industry**, and **country**.  
- Monthly layoff trends and cumulative totals.  
- **Top 5 companies** with the highest layoffs for each year (2020–2023).  
- Rankings created using `DENSE_RANK()` and window functions.

---

## Key Insights
- Largest layoffs occurred in **2022–2023**.  
- Top companies affected: **Amazon, Meta, Google, Microsoft**.  
- Most impacted industries: **Consumer**, **Retail**, **Transportation**.  
- Countries with the highest layoffs: **United States** and **India**.

---

## Tools Used
- **MySQL 8.0**  
- **MySQL Workbench**  
- SQL features: `CTE`, `ROW_NUMBER()`, `DENSE_RANK()`, `CASE`, `TRIM`, `STR_TO_DATE()`

---

## Repository Structure
| File | Description |
|------|--------------|
| `layoffs.csv` | Raw dataset |
| `EDA layoffs.sql` | SQL script for cleaning and analysis |
| `README.md` | Project documentation |
