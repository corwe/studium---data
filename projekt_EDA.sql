SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1;

SELECT company, SUM(total_laid_off)
from layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

SELECT MAX(`date`), MIN(`date`)
FROM layoffs_staging2;

SELECT industry, SUM(total_laid_off)
from layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

SELECT country, SUM(total_laid_off)
from layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

SELECT `date`, SUM(total_laid_off)
from layoffs_staging2
GROUP BY `date`
ORDER BY 1 DESC;

SELECT year(`date`), SUM(total_laid_off)
from layoffs_staging2
GROUP BY 1
ORDER BY 1 DESC;

SELECT company, AVG(percentage_laid_off)
from layoffs_staging2
GROUP BY 1
ORDER BY 2 DESC;

SELECT substring(`date`,1,7) AS `MONTH`, SUM(total_laid_off)
FROM layoffs_staging2
WHERE substring(`date`,1,7) IS NOT NULL
GROUP BY 1
ORDER BY 1 ASC;

WITH rolling_total AS (SELECT substring(`date`,1,7) AS `MONTH`, SUM(total_laid_off) AS total_off
FROM layoffs_staging2
WHERE substring(`date`,1,7) IS NOT NULL
GROUP BY 1
ORDER BY 1 ASC)

SELECT `MONTH`, total_off, SUM(total_off) OVER(ORDER BY `MONTH`) as rolling_total
FROM rolling_total;

SELECT company,YEAR(`date`), SUM(total_laid_off)
from layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;

WITH company_year (company,years,total_laid_off) AS (SELECT company,YEAR(`date`), SUM(total_laid_off)
from layoffs_staging2
GROUP BY company, YEAR(`date`))
, company_year_rank AS(
SELECT * , DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS ranking
FROM company_year
WHERE years IS NOT NULL)
SELECT * 
FROM company_year_rank
WHERE ranking <= 5;


CREATE TABLE EDA ( company TEXT, years INT, total_laid_off INT,ranking INT);
INSERT EDA
WITH company_year (company,years,total_laid_off) AS (SELECT company,YEAR(`date`), SUM(total_laid_off)
from layoffs_staging2
GROUP BY company, YEAR(`date`))
, company_year_rank AS(
SELECT * , DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS ranking
FROM company_year
WHERE years IS NOT NULL)
SELECT * 
FROM company_year_rank
WHERE ranking <= 5;

SELECT * FROM EDA;