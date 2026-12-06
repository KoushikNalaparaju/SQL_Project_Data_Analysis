--practice problems:

SELECT job_schedule_type, AVG(salary_year_avg) AS avg_salary_year_avg, AVG(salary_hour_avg) AS avg_salary_hour_avg FROM public.job_postings_fact
WHERE job_posted_date > '2023-06-01'
GROUP BY job_schedule_type;

SELECT COUNT(job_id) AS total_job_postings,EXTRACT(MONTH FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EST') AS month FROM job_postings_fact
WHERE EXTRACT(YEAR FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EST') = 2023
GROUP BY month;

SELECT company_dim.name, COUNT(job_postings_fact.job_id) AS total_job_postings FROM job_postings_fact
JOIN company_dim ON job_postings_fact.company_id = company_dim.company_id
WHERE EXTRACT(MONTH FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EST') >= 5 AND EXTRACT(MONTH FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EST') <=8 AND job_health_insurance = TRUE
GROUP BY company_dim.name;


CREATE TABLE january_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 1;

CREATE TABLE february_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 2;

CREATE TABLE march_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 3;


/*CREATE TABLE april_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 4;

CREATE TABLE may_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 5;

CREATE TABLE june_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 6;

CREATE TABLE july_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 7;

CREATE TABLE august_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 8;

CREATE TABLE september_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 9;

CREATE TABLE october_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 10;

CREATE TABLE november_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 11;

CREATE TABLE december_jobs AS
  SELECT *
  FROM job_postings_fact
  WHERE EXTRACT(month FROM job_posted_date) = 12;*/

SELECT job_posted_date
FROM march_jobs;

SELECT job_title_short,
      job_location,
      CASE
          WHEN job_location = 'Anywhere' THEN 'Remote'
          WHEN job_location = 'New York, NY' THEN 'Local'
          ELSE 'Onsite'
      END AS location_category
FROM job_postings_fact;

SELECT count(job_id) AS number_of_jobs,
      CASE
          WHEN job_location = 'Anywhere' THEN 'Remote'
          WHEN job_location = 'New York, NY' THEN 'Local'
          ELSE 'Onsite'
      END AS location_category
FROM job_postings_fact
WHERE job_title_short LIKE 'Data Analyst'
GROUP BY location_category;


SELECT job_title_short,
      salary_year_avg,
      CASE
          WHEN salary_year_avg >=100000 THEN 'High'
          WHEN salary_year_avg BETWEEN 80000 AND 100000 THEN 'Standard'
          ELSE 'Low'
      END AS salary_category
FROM job_postings_fact
WHERE job_title_short LIKE 'Data Analyst'
AND salary_year_avg IS NOT NULL
ORDER BY salary_category DESC;

--SubQuery example:
SELECT * FROM (
  SELECT * FROM job_postings_fact
  WHERE EXTRACT(MONTH FROM job_posted_date) = 1
) AS january_jobs;

--cte example:
WITH january_jobs As (
  SELECT * FROM job_postings_fact
  WHERE EXTRACT(MONTH FROM job_posted_date) = 1
)
SELECT * FROM january_jobs;

SELECT company_id,name AS company_name FROM company_dim
WHERE company_id IN (
  SELECT company_id FROM job_postings_fact
  WHERE job_no_degree_mention  = TRUE
  ORDER BY company_id
)

SELECT company_id,COUNT(*) FROM job_postings_fact
GROUP BY company_id;


WITH company_job_count As (
  SELECT company_id,COUNT(*) FROM job_postings_fact
  GROUP BY company_id
)

SELECT * FROM company_job_count;

WITH company_job_count AS (SELEct company_id,COUNT(*) AS total_jobs FROM job_postings_fact GROUP BY company_id)

SELECT name AS company_name,
company_job_count.total_jobs
FROM company_dim LEFT JOIN company_job_count ON company_dim.company_id = company_job_count.company_id
ORDER BY total_jobs DESC;

WITH remote_job_skills AS(
SELECT 
    skill_id,
  COUNT(*) AS skill_count
FROM
skills_job_dim AS skills_to_job
INNER JOIN job_postings_fact AS job_postings ON skills_to_job.job_id = job_postings.job_id
WHERE job_postings.job_work_from_home = TRUE and job_postings.job_title_short LIKE 'Data Analyst'
GROUP BY skill_id
)
SELECT skills.skill_id,
skills AS skill_name,remote_job_skills.skill_count
FROM remote_job_skills 
INNER JOIN skills_dim AS skills ON remote_job_skills.skill_id = skills.skill_id
ORDER BY skill_count DESC
LIMIT 5;

SELECT *
FROM january_jobs;

SELECT
    job_title_short,
    company_id,
    job_location
FROM
    january_jobs
    
UNION

SELECT
    job_title_short,
    company_id,
    job_location
FROM
    february_jobs
    
UNION

SELECT
    job_title_short,
    company_id,
    job_location
FROM
    march_jobs;

--Practice problems:
SELECT * 
FROM job_postings_fact

SELECT * FROM
skills_job_dim

SELECT * FROM
skills_dim

SELECT *
FROM january_jobs;

SELECT january_jobs.job_id,skills_dim.skill_id,skills_dim.skills,skills_dim.type
FROM january_jobs
LEFT JOIN skills_job_dim ON january_jobs.job_id = skills_job_dim.job_id
LEFT JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE january_jobs.salary_year_avg > 70000

UNION ALL

SELECT february_jobs.job_id,skills_dim.skill_id,skills_dim.skills,skills_dim.type
FROM february_jobs
LEFT JOIN skills_job_dim ON february_jobs.job_id = skills_job_dim.job_id
LEFT JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE february_jobs.salary_year_avg > 70000

UNION ALL

SELECT march_jobs.job_id,skills_dim.skill_id,skills_dim.skills,skills_dim.type
FROM march_jobs
LEFT JOIN skills_job_dim ON march_jobs.job_id = skills_job_dim.job_id
LEFT JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE march_jobs.salary_year_avg > 70000;

SELECT quarterly_job_postings.job_id, skills_dim.skill_id, skills_dim.skills, skills_dim.type
FROM (
    SELECT *
    FROM january_jobs
    UNION ALL
    SELECT *
    FROM february_jobs
    UNION ALL
    SELECT *
    FROM march_jobs
) AS quarterly_job_postings
LEFT JOIN skills_job_dim ON quarterly_job_postings.job_id = skills_job_dim.job_id
LEFT JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE quarterly_job_postings.salary_year_avg > 70000;