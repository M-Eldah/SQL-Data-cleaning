-- Cleaning the data 
SELECT *
FROM layoffs_staging
where company="Casper";

-- checking for dupicates
WITH duplicate_cte AS
(
select *,
ROW_NUMBER() OVER(PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) as row_num
FROM layoffs_staging
)
select *
from duplicate_cte
where row_num >1;

-- creating new table to apply changes to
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
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- copying the data into the table
insert into layoffs_staging2
select *,
ROW_NUMBER() OVER(PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) as row_num
FROM layoffs_staging;

-- checking for the duplicate one last time
select * 
from layoffs_staging2
where company="Casper";
-- deleting the duplicate 
delete 
from layoffs_staging2
where row_num>1;

-- standardizing the data 

update layoffs_staging2
set company=trim(company);

update layoffs_staging2
set country=trim(trailing '.' from country);

update layoffs_staging2
set industry ='Crypto'
where industry like 'Crypto%';

update layoffs_staging2
set `date`=str_to_date(`date`,'%m/%d/%Y');

alter table layoffs_staging2 
modify column `date` date;

-- handling Nulls and blanks


select *
from layoffs_staging2
where industry is null
or industry='';

select * from layoffs_staging2 st1
JOIN  layoffs_staging2 st2
	on st1.company = st2.company
where (st1.industry is null or st1.industry='' )
and st2.industry is not null;

UPDATE layoffs_staging2 SET industry = NULL WHERE industry = '';

update layoffs_staging2 st1
JOIN  layoffs_staging2 st2
	on st1.company = st2.company
set st1.industry=st2.industry
where st1.industry is null
and st2.industry is not null;

select *
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

delete from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

alter table layoffs_staging2
drop column row_num;