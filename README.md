# Data Analyst Job Market Analysis (SQL)

## Introduction

This project looks at the 2023 job market for **remote Data Analyst roles**. I used SQL to answer one main question:

> **Which skills should a Data Analyst learn to get hired and to earn more?**

To answer it, I looked at:

- the highest-paying remote Data Analyst jobs
- the skills those top-paying jobs ask for
- the skills employers ask for most often
- the skills linked to the highest average salaries
- the "optimal" skills, which are both in demand and well paid

All SQL queries are in the [`project_sql`](project_sql/) folder.

## Background

I'm looking for work as a data analyst, so I wanted to use real job posting data to decide which skills to focus on.

The data comes from Luke Barousse's [SQL for Data Analytics](https://www.youtube.com/watch?v=7mz73uXD9DA) course. It has **787,686 job postings** from 2023, with job titles, locations, salaries, companies and the skills each posting asks for. **13,331** of them are remote Data Analyst postings.

The database has four tables in a star schema:

| Table | What it holds |
|---|---|
| `job_postings_fact` | One row per job posting: title, location, schedule, salary, posted date |
| `company_dim` | Company names and links |
| `skills_dim` | Each skill and its type (programming, cloud, analyst tools, and so on) |
| `skills_job_dim` | Links each job to the skills it lists |

### The questions I answered

1. What are the top-paying remote Data Analyst jobs?
2. What skills do those top-paying jobs require?
3. What skills are most in demand for remote Data Analysts?
4. Which skills are linked to the highest salaries?
5. What are the most optimal skills to learn (high demand **and** high pay)?

## Tools I Used

- **SQL:** to query the data and find the answers.
- **PostgreSQL:** the database that stores the job posting data.
- **pgAdmin 4:** to create the database, build the tables and load the CSV files.
- **Visual Studio Code:** to write and run my SQL queries.
- **Git and GitHub:** to track changes and share the project.

### How I set up the database

The setup scripts are in the [`sql_load`](sql_load/) folder:

1. `1_create_database.sql` creates the `sql_course` database.
2. `2_create_tables.sql` creates the four tables with primary keys, foreign keys and indexes.
3. `3_modify_tables.sql` loads the CSV files into the tables with `COPY`.

> **Note:** The CSV files are not in this repo because `job_postings_fact.csv` is larger than GitHub's 100 MB file limit. You can download them from the course materials.

## The Analysis

Each query looks at one part of the remote Data Analyst job market.

### 1. Top-Paying Data Analyst Jobs

I filtered for Data Analyst roles that are remote (`job_location = 'Anywhere'`) and have a listed yearly salary, then sorted them by salary.

```sql
SELECT
    job_id,
    job_title,
    company_dim.name AS company_name,
    job_schedule_type,
    salary_year_avg,
    job_posted_date
FROM
    job_postings_fact
LEFT JOIN company_dim
    ON job_postings_fact.company_id = company_dim.company_id
WHERE
    job_title_short = 'Data Analyst'
    AND job_location = 'Anywhere'
    AND salary_year_avg IS NOT NULL
ORDER BY
    salary_year_avg DESC
LIMIT 10;
```

| Rank | Job Title | Company | Avg Salary |
|---|---|---|---|
| 1 | Data Analyst | Mantys | $650,000 |
| 2 | Director of Analytics | Meta | $336,500 |
| 3 | Associate Director, Data Insights | AT&T | $255,830 |
| 4 | Data Analyst, Marketing | Pinterest | $232,423 |
| 5 | Data Analyst (Hybrid/Remote) | UCLA Health | $217,000 |
| 6 | Principal Data Analyst (Remote) | SmartAsset | $205,000 |
| 7 | Director, Data Analyst (Hybrid) | Inclusively | $189,309 |
| 8 | Principal Data Analyst, AV Performance | Motional | $189,000 |
| 9 | Principal Data Analyst | SmartAsset | $186,000 |
| 10 | ERM Data Analyst | Get It Recruit | $184,000 |

**What I found:**

- **The salary range is wide.** The top 10 pay between **$184,000 and $650,000** a year.
- **Many different employers.** The list includes big tech (Meta, Pinterest), telecom (AT&T), healthcare (UCLA Health) and finance (SmartAsset).
- **Seniority matters.** Most of the top roles are Director, Principal or Associate Director positions.
- The $650,000 Mantys posting is much higher than the rest and may be an outlier or a data entry error.

### 2. Skills for Top-Paying Jobs

Next, I joined the top 10 jobs with the skills tables to see which skills those jobs ask for.

```sql
WITH top_paying_jobs AS (
    SELECT
        job_id,
        job_title,
        company_dim.name AS company_name,
        salary_year_avg
    FROM
        job_postings_fact
    LEFT JOIN company_dim
        ON job_postings_fact.company_id = company_dim.company_id
    WHERE
        job_title_short = 'Data Analyst'
        AND job_location = 'Anywhere'
        AND salary_year_avg IS NOT NULL
    ORDER BY
        salary_year_avg DESC
    LIMIT 10
)

SELECT
    top_paying_jobs.*,
    skills
FROM top_paying_jobs
INNER JOIN skills_job_dim ON top_paying_jobs.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
ORDER BY salary_year_avg DESC;
```

The 8 top-paying jobs that list skills ask for these most often:

| Skill | Jobs that list it (out of 8) |
|---|---|
| SQL | 8 |
| Python | 7 |
| Tableau | 6 |
| R | 4 |
| Snowflake, Excel, Pandas | 3 each |

**What I found:**

- **SQL is in every single one** of the top-paying jobs that list skills.
- **Python** is close behind at 7, and **Tableau** at 6.
- Cloud tools (Snowflake, Azure, AWS) and collaboration tools (Jira, Confluence, GitLab) also show up, especially in senior roles.

### 3. Most In-Demand Skills

This query counts how many remote Data Analyst postings ask for each skill.

```sql
SELECT
    skills,
    COUNT(skills_job_dim.job_id) AS demand_count
FROM job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_postings_fact.job_title_short = 'Data Analyst'
    AND job_work_from_home = True
GROUP BY
    skills
ORDER BY
    demand_count DESC
LIMIT 5;
```

| Skill | Demand Count |
|---|---|
| SQL | 7,291 |
| Excel | 4,611 |
| Python | 4,330 |
| Tableau | 3,745 |
| Power BI | 2,609 |

**What I found:**

- **SQL and Excel are the foundation.** SQL is asked for far more than any other skill, and Excel is still a core tool.
- **Python, Tableau and Power BI** round out the top 5, which shows how much employers value programming and data visualization.

### 4. Top-Paying Skills

This query finds the average salary of remote Data Analyst jobs for each skill.

```sql
SELECT
    skills,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary
FROM job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
    AND job_work_from_home = True
GROUP BY
    skills
ORDER BY
    avg_salary DESC
LIMIT 25;
```

Top 10 results:

| Skill | Avg Salary |
|---|---|
| PySpark | $208,172 |
| Bitbucket | $189,155 |
| Couchbase | $160,515 |
| Watson | $160,515 |
| DataRobot | $155,486 |
| GitLab | $154,500 |
| Swift | $153,750 |
| Jupyter | $152,777 |
| Pandas | $151,821 |
| Golang | $145,000 |

**What I found:**

- **Big data and machine learning skills pay the most.** PySpark, Databricks, DataRobot and Watson are linked to the highest salaries.
- **Python libraries pay well.** Pandas, NumPy, Jupyter and scikit-learn are all in the top 25.
- **Engineering tools add value.** Bitbucket, GitLab, Kubernetes, Jenkins and Airflow show that analysts who can work with data pipelines earn more.
- Many of these skills appear in only a few postings, so their averages are based on small samples.

### 5. Most Optimal Skills to Learn

This query combines demand and salary. It keeps only skills that appear in more than 10 postings, so the results aren't driven by rare skills.

```sql
WITH skills_demand AS (
    SELECT
        skills_dim.skill_id,
        skills_dim.skills,
        COUNT(skills_job_dim.job_id) AS demand_count
    FROM job_postings_fact
    INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE
        job_title_short = 'Data Analyst'
        AND salary_year_avg IS NOT NULL
        AND job_work_from_home = True
    GROUP BY
        skills_dim.skill_id
),
average_salary AS (
    SELECT
        skills_job_dim.skill_id,
        ROUND(AVG(salary_year_avg), 0) AS avg_salary
    FROM job_postings_fact
    INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    WHERE
        job_title_short = 'Data Analyst'
        AND salary_year_avg IS NOT NULL
        AND job_work_from_home = True
    GROUP BY
        skills_job_dim.skill_id
)

SELECT
    skills_demand.skill_id,
    skills_demand.skills,
    demand_count,
    avg_salary
FROM skills_demand
INNER JOIN average_salary ON skills_demand.skill_id = average_salary.skill_id
WHERE
    demand_count > 10
ORDER BY
    avg_salary DESC,
    demand_count DESC
LIMIT 25;
```

Top 12 results:

| Skill | Demand Count | Avg Salary |
|---|---|---|
| Go | 27 | $115,320 |
| Confluence | 11 | $114,210 |
| Hadoop | 22 | $113,193 |
| Snowflake | 37 | $112,948 |
| Azure | 34 | $111,225 |
| BigQuery | 13 | $109,654 |
| AWS | 32 | $108,317 |
| Java | 17 | $106,906 |
| SSIS | 12 | $106,683 |
| Jira | 20 | $104,918 |
| Oracle | 37 | $104,534 |
| Looker | 49 | $103,795 |

**What I found:**

- **Cloud and data warehouse tools stand out.** Snowflake, Azure, AWS and BigQuery all combine good demand with salaries above $108,000.
- **Python and R are the safest bets.** Python (236 postings, $101,397) and R (148 postings, $100,499) have much higher demand than anything above them and still pay over $100,000.
- **BI tools are valuable.** Looker, Tableau and Qlik all average close to $100,000.

## What I Learned

- **Building a database from scratch.** I created a database, designed tables with primary and foreign keys, and loaded large CSV files with `COPY` in pgAdmin 4.
- **Joining tables.** I used `INNER JOIN` and `LEFT JOIN` to connect job postings, companies and skills, and learned when each one changes the result.
- **Writing CTEs.** I used `WITH` clauses to break bigger questions into smaller steps that are easier to read.
- **Aggregating data.** I used `COUNT()`, `AVG()`, `ROUND()` and `GROUP BY` to turn thousands of rows into clear summaries.
- **Filtering and sorting.** I used `WHERE`, `IS NOT NULL`, `ORDER BY` and `LIMIT` to focus on the data that mattered.
- **Using Git and GitHub.** I learned to stage, commit and push my work, use a `.gitignore` to keep large data files out of the repo, and fix common Git issues along the way.

## Conclusion

### Key insights

1. **Top-paying remote Data Analyst jobs** pay between $184,000 and $650,000 a year, and most are senior roles.
2. **SQL is the most important skill.** It appears in every top-paying job that lists skills and is the most in-demand skill overall.
3. **Excel, Python, Tableau and Power BI** are the other skills employers ask for most.
4. **Specialized skills pay the most.** Big data and ML tools like PySpark and Databricks have the highest average salaries.
5. **The best skills to learn** combine demand and pay: Python, R, Tableau, and cloud tools like Snowflake, Azure and AWS.

### Final thoughts

This project improved my SQL skills and gave me a clear, data-backed plan for my own learning. For anyone starting out as a Data Analyst, the data says to master **SQL first**, then add **Python** and a **visualization tool**, and then learn **cloud platforms** to stand out and earn more.

### Limitations

- The data covers only 2023 job postings, so trends may have changed since then.
- Many postings don't list a salary, so salary results are based on a smaller set of jobs.
- Some skills appear more than once in `skills_dim` (for example, SAS has two IDs), which can split their counts.
