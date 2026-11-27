use world_layoffs;

select *
from layoffs;

-- 1. Remove Duplicates
-- 2. Standardize values
-- 3. Null or Blank values
-- 4. Remove columns

create table layoffs_staging
like layoffs;

insert into layoffs_staging
select * 
from layoffs;

select *
from layoffs_staging;

select *,
ROW_NUMBER() 
OVER(PARTITION BY company , location , industry , total_laid_off , percentage_laid_off, `date` , stage , country , funds_raised_millions) as row_num
from layoffs_staging;

WITH duplicate_CTE AS
(
select *,
ROW_NUMBER() 
OVER(PARTITION BY company , location , industry , total_laid_off , percentage_laid_off, `date` , stage , country , funds_raised_millions) as row_num
from layoffs_staging
)
SELECT *
FROM duplicate_CTE
where row_num > 1;





CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


select *
from layoffs_staging2;

INSERT INTO layoffs_staging2
select *,
ROW_NUMBER() 
OVER(PARTITION BY company , location , industry , total_laid_off , percentage_laid_off, `date` , stage , country , funds_raised_millions) as row_num
from layoffs_staging;

SET SQL_SAFE_UPDATES = 0;

DELETE
from layoffs_staging2
where row_num > 1;

SELECT *
from layoffs_staging2;

-- Standardizing the table

select company , TRIM(company)
from layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);

SELECT distinct industry
from layoffs_staging2
order by 1;

select *
from layoffs_staging2
where industry LIKE 'Crypto%';

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

select DISTINCT country
from layoffs_staging2
order by 1;

SELECT DISTINCT country , TRIM(TRAILING '.' FROM country)
FROM layoffs_staging2
ORDER BY 1;

UPDATE layoffs_staging2
SET country =  TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';

SELECT `date`
-- STR_TO_DATE(`date` , '%m/%d/%Y')
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date` , '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;


UPDATE layoffs_staging2
SET industry = NULL
where industry = '';

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL OR
industry = '';

select *
from layoffs_staging2
where company = 'Airbnb';


select t1.company ,t1.industry , t2.industry
from layoffs_staging2 t1
join layoffs_staging2 t2
on t1.company = t2.company
where t1.industry IS NULL AND t2.industry IS NOT NULL;

UPDATE layoffs_staging2 t1
join layoffs_staging2 t2
on t1.company = t2.company
SET t1.industry = t2.industry
where t1.industry IS NULL AND t2.industry IS NOT NULL;

UPDATE layoffs_staging2
SET industry = NULL
WHERE TRIM(industry) IN ('', 'NULL', 'null');

select * 
from layoffs_staging2;

DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

ALTER TABLE layoffs_staging2
DROP column row_num;












