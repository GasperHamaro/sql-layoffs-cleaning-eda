SELECT * FROM worldlayoffs.layoffs;

CREATE TABLE layoffs_stagging
LIKE layoffs;

SELECT * 
FROM worldlayoffs.layoffs_stagging;

INSERT INTO layoffs_stagging
SELECT *
FROM layoffs;


-- 1. Remove Duplcates
-- 2. Standardize data
-- 3. Null values or blank
-- 4. Remove any column



-- REMOVE DUPLICATES
WITH duplicate_cte AS
 (
SELECT *,
ROW_NUMBER() OVER(PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) AS row_num
FROM layoffs_stagging
)
SELECT* 
FROM duplicate_cte
WHERE row_num > 1;





CREATE TABLE `layoffs_stagging2` (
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



INSERT INTO layoffs_stagging2
 (
SELECT *,
ROW_NUMBER() OVER(PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) AS row_num
FROM layoffs_stagging
); 


SET SQL_SAFE_UPDATES =0;

DELETE
FROM layoffs_stagging2
WHERE row_num >1;

SELECT*
FROM layoffs_stagging2
WHERE row_num >1;

SET SQL_SAFE_UPDATES =1;

SELECT*
FROM layoffs_stagging2;




-- STANDARDIZING DATA
  SELECT*
  FROM layoffs_stagging2;
  
SELECT DISTINCT industry
FROM layoffs_stagging2
ORDER BY 1;



SELECT industry
FROM layoffs_stagging2
WHERE industry LIKE '%Crypto%';


##-- ALLOW UPDATION OF THE TABLE NOT USING PRIMARY KEY (REMOVE SAFE UPDATE) --
SET SQL_SAFE_UPDATES = 0;

UPDATE layoffs_stagging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';


SELECT DISTINCT location
FROM layoffs_stagging2
WHERE location LIKE '%.'
ORDER BY 1;


UPDATE layoffs_stagging2
SET company = TRIM(company);


SELECT `date`, 
STR_TO_DATE(`date`,'%m/%d/%Y')
FROM  layoffs_stagging2;


UPDATE layoffs_stagging2
SET `date` = STR_TO_DATE(`date`,'%m/%d/%Y');

SELECT*
FROM layoffs_stagging2;


ALTER TABLE layoffs_stagging2
MODIFY COLUMN `date` DATE;


SELECT DISTINCT country
FROM layoffs_stagging2
ORDER BY 1;

SELECT DISTINCT country
FROM layoffs_stagging2
WHERE country LIKE 'United States%';


SET SQL_SAFE_UPDATES =0;
UPDATE layoffs_stagging2
SET country = TRIM(TRAILING '.' FROM country);


SELECT*
FROM layoffs_stagging2
WHERE (total_laid_off IS NULL OR total_laid_off='' )AND 
(percentage_laid_off IS NULL OR percentage_laid_off= '');

DELETE
FROM layoffs_stagging2
WHERE total_laid_off IS NULL AND 
percentage_laid_off IS NULL;

SELECT *
FROM layoffs_stagging2
WHERE industry is NUll OR 
industry = '';

SELECT *
FROM layoffs_stagging2
WHERE company = "Carvana";




SELECT t1.industry,t2.industry
FROM layoffs_stagging2 t1
JOIN layoffs_stagging2 t2
	ON  t1.company = t2.company
    AND t1.location = t2.location
WHERE (t1.industry IS NULL OR t1.industry = '')
AND (t2.industry IS NOT NULL OR t2.industry != '');


UPDATE layoffs_stagging2
SET industry = null
WHERE industry = '';


UPDATE layoffs_stagging2 t1
JOIN layoffs_stagging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry    
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;



SELECT *
FROM layoffs_stagging2;

ALTER TABLE layoffs_stagging2
DROP COLUMN row_num;