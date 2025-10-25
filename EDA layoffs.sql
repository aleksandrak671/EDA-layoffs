# EDA - Exploratory Data Analysis Layoffs in Companies

# Tabela z jaką będziemy pracować, cleaned w poprzednim projekcie
SELECT *
FROM layoffs_staging2;

# Sprawdzenie MAX: total_laid_off i percentage_laid_off
SELECT MAX(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging2;
# W danej firmie zwolnili 12000 osob, 
# i 100% osob było także w danej firmie zwolnionych

# Firmy w których zwolniono 100% pracowników
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC, funds_raised_millions DESC;
# Najwięcej = (1)Katerra, (2)Butler Hospitality, (3)Deliv

# Firmy które zwolniły najwięcej pracowników
SELECT company, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY SUM(total_laid_off) DESC;
# Najwięcej = Amazon, Google, Meta

# Okres czasu od kiedy do kiedy zaczęto zwalniać pracowników 
SELECT MIN(`date`), MAX(`date`)
FROM layoffs_staging2;
# Od około covidu do końca covidu

# Branże które zwolniły najwięcej pracowników
SELECT industry, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY industry
ORDER BY SUM(total_laid_off) DESC;
# Najwięcej = Consumer, Retail

# Kraje w których zwolniono najwięcej pracowników
SELECT country, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY SUM(total_laid_off) DESC;
# Najwięcej = US, India, Netherlands, Sweden

# W którym roku zwolniono najwięcej pracowników
SELECT YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY SUM(total_laid_off) DESC;
# Najwięcej = (1)2022, (2)2023, (3)2020, (4)2021

# Etap firmy roku zwolniono najwięcej pracowników
SELECT stage, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY SUM(total_laid_off) DESC;
# Najwięcej = Post-IPO

# Postęp zwolnień miesiąc po miesiącu (analiza trendu)

# Wyciągam miesiąc (YYYY-MM) z kolumny "date" 
# i sumuję, ile osób zostało zwolnionych w każdym miesiącu
SELECT 
    SUBSTRING(`date`, 1, 7) AS `MONTH`,   # biorę pierwsze 7 znaków z daty, np. 2020-03-15 → 2020-03
    SUM(total_laid_off)                   # sumuję wszystkie zwolnienia w danym miesiącu
FROM layoffs_staging2                     # z tabeli layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL # pomijam puste wartości daty
GROUP BY `MONTH`                          # grupuję dane po miesiącu
ORDER BY `MONTH` ASC;                     # sortuję od najstarszego do najnowszego miesiąca


# Tworzę CTE (tymczasową tabelę) o nazwie Rolling_Total
# w której zapisuję sumę zwolnień dla każdego miesiąca
WITH Rolling_Total AS (
  SELECT 
      SUBSTRING(`date`, 1, 7) AS `MONTH`,       # wyciągam rok i miesiąc
      SUM(total_laid_off) AS total_off
  FROM layoffs_staging2
  WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL     # pomijam puste daty
  GROUP BY `MONTH`                 
)

# W tym SELECT tworzę końcowy wynik:
SELECT 
  MONTH,                                        
  total_off,                                    
  SUM(total_off) OVER(ORDER BY MONTH) AS rolling_total  # dodaję sumę narastającą (czyli łączną liczbę zwolnień do danego miesiąca)
FROM Rolling_Total
ORDER BY `MONTH`;                              
# Suma zwolnień = 766318

# Tworzymy pomocniczą tabelę Company_Year,
# która pokazuje, ile osób zwolniono w każdej firmie w każdym roku
WITH Company_Year AS (
    SELECT 
        company,                  # nazwa firmy
        YEAR(`date`) AS years,    # wyciągamy rok z kolumny 'date'
        SUM(total_laid_off) AS total_laid_off  # suma zwolnień w danym roku
    FROM layoffs_staging2
    GROUP BY company, YEAR(`date`)             # grupujemy po firmie i roku
),

# Tworzymy drugą tabelę (CTE) Company_Year_Rank,
# która przypisuje ranking firmom w ramach każdego roku
Company_Year_Rank AS (
    SELECT 
        company,
        years,
        total_laid_off,
        # DENSE_RANK() przypisuje pozycję firmie (1 = największe zwolnienia)
        DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
    FROM Company_Year
    WHERE years IS NOT NULL
      AND total_laid_off IS NOT NULL           # usuwamy brakujące wartości
)

# Właściwe zapytanie, które pokazuje wyniki w układzie poziomym:
# każda kolumna to osobny rok (2020–2023)
SELECT 
    # Rok 2020 – pokazujemy ranking, nazwę firmy i sumę zwolnień
    r2020.Ranking AS rank_2020,         
    r2020.company AS company_2020,      
    r2020.total_laid_off AS total_2020, 

    # Rok 2021
    r2021.Ranking AS rank_2021,
    r2021.company AS company_2021,
    r2021.total_laid_off AS total_2021,

    # Rok 2022
    r2022.Ranking AS rank_2022,
    r2022.company AS company_2022,
    r2022.total_laid_off AS total_2022,

    # Rok 2023
    r2023.Ranking AS rank_2023,
    r2023.company AS company_2023,
    r2023.total_laid_off AS total_2023

FROM
    # Tworzymy osobną mini-tabelę dla każdego roku (TOP 5 firm)
    (SELECT * 
     FROM Company_Year_Rank 
     WHERE years = 2020 AND Ranking <= 5) AS r2020

    # Łączymy pozycje z 2021 rokiem według numeru rankingu
    LEFT JOIN (SELECT * 
               FROM Company_Year_Rank 
               WHERE years = 2021 AND Ranking <= 5) AS r2021
        ON r2020.Ranking = r2021.Ranking

    # Łączymy pozycje z 2022 rokiem według numeru rankingu
    LEFT JOIN (SELECT * 
               FROM Company_Year_Rank 
               WHERE years = 2022 AND Ranking <= 5) AS r2022
        ON r2020.Ranking = r2022.Ranking

    # Łączymy pozycje z 2023 rokiem według numeru rankingu
    LEFT JOIN (SELECT * 
               FROM Company_Year_Rank 
               WHERE years = 2023 AND Ranking <= 5) AS r2023
        ON r2020.Ranking = r2023.Ranking

# Na koniec sortujemy po rankingu (1 = najwyższy)
ORDER BY r2020.Ranking;








