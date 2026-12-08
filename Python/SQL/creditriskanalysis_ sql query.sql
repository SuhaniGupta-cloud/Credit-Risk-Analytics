use creditriskanalysis_

select top 10 * from dbo.credit_risk_analysis_table

select count(*) as total_count from dbo.credit_risk_analysis_table 

select count(*) as total_columns from INFORMATION_SCHEMA.columns where table_name = 'credit_risk_analysis_table'

select column_name, data_type, is_nullable from INFORMATION_SCHEMA.columns where table_name = 'credit_risk_analysis_table' order by ORDINAL_POSITION

select defaulted , count(*) as total_loans from dbo.credit_risk_analysis_table group by defaulted 

SELECT
    COUNT(*) AS Total_Loans,

    SUM(ead_exposure_at_default_o_s_amount) AS Total_Exposure,

    SUM(CASE
        WHEN defaulted = 1 THEN 1
        ELSE 0
    END) AS Defaulted_Loans,

    SUM(CASE
        WHEN defaulted = 0 THEN 1
        ELSE 0
    END) AS Non_Defaulted_Loans,

    CAST(
        100.0 * SUM(CASE WHEN defaulted = 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(10,2)
    ) AS Default_Rate_Percentage

FROM dbo.credit_risk_analysis_table


SELECT
    sector,

    COUNT(*) AS Total_Loans,

    SUM(CASE
        WHEN defaulted = 1 THEN 1
        ELSE 0
    END) AS Defaulted_Loans,

    CAST(
        100.0 * SUM(CASE WHEN defaulted = 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(10,2)
    ) AS Default_Rate_Percentage,

    SUM(ead_exposure_at_default_o_s_amount) AS Total_Exposure,

    AVG(pd_annual) AS Average_PD

FROM dbo.credit_risk_analysis_table

GROUP BY sector

ORDER BY Default_Rate_Percentage DESC;

SELECT
    initial_rating,

    COUNT(*) AS Total_Loans,

    SUM(CASE
        WHEN defaulted = 1 THEN 1
        ELSE 0
    END) AS Defaulted_Loans,

    CAST(
        100.0 * SUM(CASE WHEN defaulted = 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(10,2)
    ) AS Default_Rate_Percentage,

    AVG(pd_annual) AS Average_PD,

    AVG(lgd) AS Average_LGD,

    SUM(ead_exposure_at_default_o_s_amount) AS Total_Exposure

FROM dbo.credit_risk_analysis_table

GROUP BY initial_rating

ORDER BY Average_PD DESC;








alter table dbo.credit_risk_analysis_table
alter column lgd varchar(50)


select initial_rating, count(*) as total_loans,
sum(case when defaulted = 1 then 1 else 0 end) as defaulted_loans,
cast(100.0 * sum(case when defaulted = 1 then 1 else 0 end) / count(*) as decimal (10,2)) as default_rate_percentage,
avg(pd_annual) as average_pd,
avg(lgd) asaverage_lgd,
sum(ead_exposure_at_default_o_s_amount) AS Total_Exposure
from dbo.credit_risk_analysis_table
group by initial_rating
order by default_rate_percentage desc;

SELECT TOP 20
    lgd
FROM dbo.credit_risk_analysis_table

SELECT DISTINCT lgd
FROM dbo.credit_risk_analysis_table
WHERE TRY_CONVERT(FLOAT, lgd) IS NULL
AND lgd IS NOT NULL;

ALTER TABLE dbo.credit_risk_analysis_table
ALTER COLUMN lgd FLOAT NULL;

select column_name, data_type from INFORMATION_SCHEMA.columns where table_name = 'credit_risk_analysis_table';

SELECT DISTINCT lgd
FROM dbo.credit_risk_analysis_table;


UPDATE dbo.credit_risk_analysis_table
SET lgd = CAST(
    REPLACE(lgd, '%', '') AS FLOAT
) / 100
WHERE lgd IS NOT NULL;

alter table credit_risk_analysis_table
alter column lgd float NULL;

select top 10 * from dbo.credit_risk_analysis_table

select initial_rating, count(*) as total_loans,
sum(case when defaulted = 1 then 1 else 0 end) as defaulted_loans,
cast(100.0 * sum(case when defaulted = 1 then 1 else 0 end) / count(*) as decimal (10,2)) as default_rate_percentage,
avg(pd_annual) as average_pd,
avg(lgd) asaverage_lgd,
sum(ead_exposure_at_default_o_s_amount) AS Total_Exposure
from dbo.credit_risk_analysis_table
group by initial_rating
order by default_rate_percentage desc;





SELECT
    initial_rating AS Credit_Rating,

    SUM(CASE
        WHEN defaulted = 1
        THEN TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)
        ELSE 0
    END) AS Defaulted_EAD,

    SUM(TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount))
    AS Total_EAD,

    ROUND(
        SUM(CASE
            WHEN defaulted = 1
            THEN TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)
            ELSE 0
        END)
        /
        NULLIF(
            SUM(TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)),
            0
        ) * 100,
        2
    ) AS Default_Exposure_Percentage

FROM dbo.credit_risk_analysis_table

GROUP BY initial_rating

ORDER BY Default_Exposure_Percentage DESC;


How much financial loss does the bank expect from each credit rating category?

SELECT
    initial_rating AS Credit_Rating,

    COUNT(*) AS Total_Loans,

    ROUND(
        SUM(TRY_CONVERT(FLOAT, el)), 2
    ) AS Total_Expected_Loss,

    ROUND(
        AVG(TRY_CONVERT(FLOAT, el)), 2
    ) AS Average_Expected_Loss,

    ROUND(
        SUM(TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)), 2
    ) AS Total_EAD,

    ROUND(
        SUM(TRY_CONVERT(FLOAT, el)) /
        NULLIF(
            SUM(TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)),
            0
        ) * 100, 2
    ) AS ECL_Percentage

FROM dbo.credit_risk_analysis_table

GROUP BY initial_rating

ORDER BY Total_Expected_Loss DESC;

Which industry sectors contribute the highest credit risk to the overall loan portfolio?

select 
 sector,
 count(*) as total_loans,
 sum(case when defaulted = 1 then 1 else 0 end) as defaulted_loans,
 round(sum(case when defaulted = 1 then 1.0 else 0 end) * 100 / count(*),2) as default_rates
from dbo.credit_risk_analysis_table
 group by sector 
 order by default_rates desc;


 Which industry sector has the highest financial exposure to potential credit losses?

 select sector, 
 count(*) as total_loans,
 sum(case when defaulted = 1 then 1 else 0 end) as defaulted_loans,
 round(avg(try_convert(float, ead_exposure_at_default_o_s_amount)),2) as average_ead,
 ROUND(SUM(
            CASE
                WHEN defaulted = 1
                THEN TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)
                ELSE 0
            END
        ), 2
    ) AS Defaulted_EAD
    FROM dbo.credit_risk_analysis_table

GROUP BY sector

ORDER BY Defaulted_EAD DESC;

SELECT
    sector,
    ROUND(
        SUM(
            CASE
                WHEN defaulted = 1
                THEN TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)
                ELSE 0
            END
        ), 2
    ) AS Defaulted_EAD,

    ROUND(
        SUM(TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)), 2
    ) AS Total_EAD,

    ROUND(
        SUM(
            CASE
                WHEN defaulted = 1
                THEN TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)
                ELSE 0
            END
        ) * 100.0 /
        NULLIF(
            SUM(TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)), 0
        ), 2
    ) AS Defaulted_EAD_Percentage

FROM dbo.credit_risk_analysis_table
GROUP BY sector
ORDER BY Defaulted_EAD_Percentage DESC;





SELECT
    sector,
    COUNT(*) AS Total_Loans,

    ROUND(
        SUM(TRY_CONVERT(FLOAT, el)), 2
    ) AS Total_ECL,

    ROUND(
        AVG(TRY_CONVERT(FLOAT, el)), 2
    ) AS Average_ECL,

    ROUND(
        SUM(TRY_CONVERT(FLOAT, el)) * 100.0 /
        NULLIF(
            SUM(TRY_CONVERT(FLOAT, ead_exposure_at_default_o_s_amount)), 0
        ), 2
    ) AS ECL_Percentage

FROM dbo.credit_risk_analysis_table
GROUP BY sector
ORDER BY Total_ECL DESC;



SELECT
    sector,
    COUNT(*) AS total_loans,
    SUM(ead_exposure_at_default_o_s_amount) AS total_ead,
    AVG(pd_annual) AS avg_pd,
    AVG(lgd) AS avg_lgd,
    SUM(pd_annual * lgd * ead_exposure_at_default_o_s_amount)
        AS total_expected_loss

FROM dbo.credit_risk_analysis_table

GROUP BY sector

ORDER BY total_expected_loss DESC;

select initial_rating,
count(*) as total_loans,
avg(pd_annual) as avg_pd,
avg(lgd) as avg_lgd,
SUM(ead_exposure_at_default_o_s_amount) AS total_ead,
 SUM(
        pd_annual * lgd * ead_exposure_at_default_o_s_amount
    ) AS total_expected_loss
from dbo.credit_risk_analysis_table
group by initial_rating
order by avg_pd desc;




select 
  initial_rating,
  sum(case when defaulted = 1 then 1 else 0 end) as defaulted_loans,
  cast(sum(case when defaulted = 1 then 1.0 else 0 end) * 100 / count(*) as decimal(10,2)) as actual_default_rate,
  cast(avg(pd_annual) * 100 as decimal(10,2)) as predicted_default_rate
  from dbo.credit_risk_analysis_table
  group by initial_rating
  order by actual_default_rate desc;


  SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'credit_ratings';

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

select column_name, data_type
from INFORMATION_SCHEMA.columns
where table_name = 'credit_risk_analysis_table'
order by ORDINAL_POSITION;



select collateral,
count(*) as total_loans,
sum(case when defaulted = 1 then 1 else 0 end) as defaulted_loans, 
cast(sum(case when defaulted = 1 then 1 else 0 end ) * 100 / count(*) as decimal(10,2)) as actual_defaulted_rate,
avg(pd_annual) * 100 as avg_pd,
sum(ead_exposure_at_default_o_s_amount) as total_ead,
sum(pd_annual * lgd * ead_exposure_at_default_o_s_amount) as total_expected_loss
from dbo.credit_risk_analysis_table
group by collateral
order by total_expected_loss desc;



SELECT
    loan_type,

    COUNT(*) AS total_loans,

    SUM(CASE
        WHEN defaulted = 1 THEN 1
        ELSE 0
    END) AS defaulted_loans,

    CAST(
        SUM(CASE
            WHEN defaulted = 1 THEN 1.0
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS actual_default_rate,

    AVG(pd_annual) * 100 AS avg_pd,

    AVG(lgd) * 100 AS avg_lgd,

    SUM(ead_exposure_at_default_o_s_amount) AS total_ead,

    SUM(
        pd_annual * lgd *
        ead_exposure_at_default_o_s_amount
    ) AS total_expected_loss

FROM dbo.credit_risk_analysis_table

GROUP BY loan_type

ORDER BY total_expected_loss DESC;



select
min(credit_score) as min_score,
max(credit_score) as max_score,
avg(credit_score) as avg_score,
count(distinct credit_score) as distinct_score 
from dbo.credit_risk_analysis_table


select 
case when credit_score < 580 then 'poor'
when credit_score > 670 then 'fair'
when credit_Score > 740 then 'good'
when credit_score > 800 then 'very good'
else 'excellent'
end as credit_score_category,
count(*) as total_loans,
sum(case when defaulted = 1 then 1 else 0 end) as defaulted_loans,
cast(sum(case when defaulted = 1.0 then 1 else 0 end) * 100 / count(*) as decimal(10,2)) as actual_defaulted_rate,
avg(pd_annual)* 100 as avg_pd,
avg(lgd) * 100 as avg_lgd,
sum(ead_exposure_at_default_o_s_amount) as total_ead,
sum(lgd * pd_annual * ead_exposure_at_default_o_s_amount) as total_expected_loss
from dbo.credit_risk_analysis_table
group by 
case when credit_score < 580 then 'poor'
when credit_score > 670 then 'fair'
when credit_Score > 740 then 'good'
when credit_score > 800 then 'very good'
else 'excellent'
end
order by min(credit_score) desc;

SELECT
    CASE
        WHEN credit_score < 580 THEN 'Poor'
        WHEN credit_score < 670 THEN 'Fair'
        WHEN credit_score < 740 THEN 'Good'
        WHEN credit_score < 800 THEN 'Very Good'
        ELSE 'Excellent'
    END AS credit_score_category,

    COUNT(*) AS total_loans,

    MIN(credit_score) AS minimum_score,

    MAX(credit_score) AS maximum_score,

    AVG(credit_score) AS average_score,

    SUM(CAST(defaulted AS INT)) AS defaulted_loans,

    ROUND(
        SUM(CAST(defaulted AS FLOAT)) * 100.0 / COUNT(*),
        2
    ) AS actual_default_rate

FROM dbo.credit_risk_analysis_table

GROUP BY
    CASE
        WHEN credit_score < 580 THEN 'Poor'
        WHEN credit_score < 670 THEN 'Fair'
        WHEN credit_score < 740 THEN 'Good'
        WHEN credit_score < 800 THEN 'Very Good'
        ELSE 'Excellent'
    END

ORDER BY MIN(credit_score);

select sector,
count(*) as total_loans,
sum(cast(defaulted as int)) as defaulted_loans,
round(sum(cast(defaulted as float)) * 100 / count(*),2) as default_rate,
round(avg(pd_annual)*100,2) as avg_pd_percentage,

    ROUND(AVG(lgd) * 100, 2) AS avg_lgd_percentage,

    SUM(ead_exposure_at_default_o_s_amount) AS total_ead,

    SUM(el) AS total_expected_loss

FROM dbo.credit_risk_analysis_table

GROUP BY sector

ORDER BY default_rate DESC;


select sector, 
sum(ead_exposure_at_default_o_s_amount) as total_ead,
round(sum(ead_exposure_at_default_o_s_amount) * 100 / sum(sum(ead_exposure_at_default_o_s_amount)) over(),2) as exposure_contribution_percentage,
sum(el) as expected_loss,
round(sum(el)*100 / sum(sum(el)) over(),2) as expexted_loss_contribution_percentage
from dbo.credit_risk_analysis_table
group by sector
order by exposure_contribution_percentage desc;





select year(origination_date) as loan_year,
count(*) as total_loans,
sum(cast(defaulted as int)) as defaulted_loans,
round(sum(cast(defaulted as float)) * 100/count(*),2) as actual_defaulted_rate,
round(avg(pd_annual),2) as avg_pd,
round(avg(lgd)*100,2) as avg_lgd_percentage,
sum(ead_exposure_at_default_o_s_amount) as total_ead,
sum(el) as total_expected_loss
from dbo.credit_risk_analysis_table
group by year(origination_date)
order by loan_year,total_loans;




SELECT
    MIN(pd_annual) AS minimum_pd,
    MAX(pd_annual) AS maximum_pd,
    AVG(pd_annual) AS average_pd,
    AVG(pd_annual) * 100 AS average_pd_percentage
FROM dbo.credit_risk_analysis_table;

WITH DefaultAnalysis AS
(
    SELECT
        YEAR(default_date) AS default_year,
        ead_exposure_at_default_o_s_amount,
        lgd,
        loss_given_default_actual_default_lgd_ead

    FROM dbo.credit_risk_analysis_table

    WHERE defaulted = 1
      AND default_date IS NOT NULL
)

SELECT
    default_year,

    COUNT(*) AS total_defaults,

    SUM(ead_exposure_at_default_o_s_amount)
        AS total_defaulted_exposure,

    ROUND(
        AVG(lgd) * 100,
        2
    ) AS avg_lgd_percentage,

    SUM(loss_given_default_actual_default_lgd_ead)
        AS total_actual_loss

FROM DefaultAnalysis

GROUP BY default_year

ORDER BY default_year;

select year(default_date),
count(*) as total_loans
from dbo.credit_risk_analysis_table
group by year(default_date)
order by year(default_date);

select 
count(*) as total_loans,
count(leverage_debt_ebitda) as non_null_records,
min(leverage_debt_ebitda) as minimun_leverage,
max(leverage_debt_ebitda) as maximum_leverage,
round(avg(leverage_debt_ebitda),2) as avg_leverage,
round(stdev(leverage_debt_ebitda),2) as standard_deviation
from dbo.credit_risk_analysis_table;


select 
case
when leverage_debt_ebitda < 3 then 'low leverage'
when leverage_Debt_ebitda < 5 then 'moderate leverage'
when leverage_debt_ebitda < 8 then 'high leverage'
else 'very high leverage'
end as leverage_category,
count(*) as total_loans,
sum(case when defaulted = 1 then 1 else 0 end) as defaulted_loans,
round(sum( case when defaulted = 1 then 1.0 else 0 end) * 100 / count(*) ,2) as defaulted_loans_rate,
round(avg(pd_annual) * 100 ,2) as avg_pd_percentage,
round(avg(lgd) * 100 , 2) as avg_lgd_percentage,
sum(ead_exposure_at_default_o_s_amount) as total_ead,
sum(pd_annual * ead_exposure_at_default_o_s_amount * lgd) as total_expected_loss
from dbo.credit_risk_analysis_table
group by case
when leverage_debt_ebitda < 3 then 'low leverage'
when leverage_Debt_ebitda < 5 then 'moderate leverage'
when leverage_debt_ebitda < 8 then 'high leverage'
else 'very high leverage'
end 

select 
count(*) as total_loans,
count(debt_to_equity_d_e) as non_null_records,
min(debt_to_equity_d_e) as minimun_debt_to_equity,
max(debt_to_equity_d_e) as maximum_debt_to_equity,
 ROUND(AVG(debt_to_equity_d_e), 2) AS average_debt_equity,
    ROUND(STDEV(debt_to_equity_d_e), 2) AS standard_deviation
FROM dbo.credit_risk_analysis_table;



select 
case 
when debt_to_equity_d_e < 1 then 'low d/e'
when debt_to_equity_d_e  < 2 then 'moderate d/e'
when debt_to_equity_d_e < 4 then 'high d/e'
else 'very high d/e'
end as debt_equity_category,
count(*) as total_loans,
sum(case when defaulted = 1 then 1.0 else 0 end) as defaulted_loans,
 ROUND(
        SUM(CASE WHEN defaulted = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS actual_default_rate,
round(avg(pd_annual) * 100,2) as avg_pd_percentage,
round(avg(lgd) * 100 , 2 ) as avg_lgd_percentage,
sum(ead_exposure_at_default_o_s_amount) as total_ead,
sum(pd_annual * lgd * ead_exposure_at_default_o_s_amount) as total_expected_loss
from dbo.credit_risk_analysis_table
group by 
case 
when debt_to_equity_d_e < 1 then 'low d/e'
when debt_to_equity_d_e  < 2 then 'moderate d/e'
when debt_to_equity_d_e < 4 then 'high d/e'
else 'very high d/e'
end;



select 
count(*) as total_loans,
count(interest_coverage_ebit_interest_expense) as non_null_records,
min(interest_coverage_ebit_interest_expense) as minimum_icr,
max(interest_coverage_ebit_interest_expense) as maximum_icr,
avg(interest_coverage_ebit_interest_expense) as average_icr,
round(stdev(interest_coverage_ebit_interest_expense),2) as standrad_deviation
from dbo.credit_risk_analysis_table;







SELECT
    CASE
        WHEN interest_coverage_ebit_interest_expense < 1
            THEN 'Very Weak'
        WHEN interest_coverage_ebit_interest_expense < 2
            THEN 'Weak'
        WHEN interest_coverage_ebit_interest_expense < 4
            THEN 'Moderate'
        ELSE 'Strong'
    END AS icr_category,

    COUNT(*) AS total_loans,

    SUM(CASE
        WHEN defaulted = 1 THEN 1.0
        ELSE 0
    END) AS defaulted_loans,

    ROUND(
        SUM(CASE WHEN defaulted = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS actual_default_rate,

    ROUND(AVG(pd_annual) * 100, 2) AS avg_pd_percent,

    ROUND(AVG(lgd) * 100, 2) AS avg_lgd_percent,

    SUM(ead_exposure_at_default_o_s_amount) AS total_ead,

    SUM(
        pd_annual * lgd *
        ead_exposure_at_default_o_s_amount
    ) AS total_expected_loss

FROM dbo.credit_risk_analysis_table

GROUP BY
    CASE
        WHEN interest_coverage_ebit_interest_expense < 1
            THEN 'Very Weak'
        WHEN interest_coverage_ebit_interest_expense < 2
            THEN 'Weak'
        WHEN interest_coverage_ebit_interest_expense < 4
            THEN 'Moderate'
        ELSE 'Strong'
    END


select 
count(*) as total_loans,
count(coupon_rate_loan_interest_rate) as non_null_records,
min(coupon_rate_loan_interest_rate) as minimum_coupon_rate,
max(coupon_rate_loan_interest_rate) as maximum_coupon_rate,
round(avg(coupon_rate_loan_interest_rate),2) as avg_coupon_rate,
round(stdev(coupon_rate_loan_interest_rate),2) as standard_deviation
from dbo.credit_risk_analysis_table;




select case 
when coupon_rate_loan_interest_rate < 2 then 'low interest rate'
when coupon_rate_loan_interest_rate < 3 then 'moderate interest rate'
when coupon_rate_loan_interest_rate < 4.5 then 'high interest rate'
else 'very high interest rate' 
end as interest_coverage_category,
count(*) as total_loans,
sum(case when defaulted = 1 then 1 else 0 end) as defaulted_loans,
round(sum(case when defaulted = 1 then 1 else 0 end) * 100 / count(*),2) as actual_default_rate,
round(avg(pd_annual)*100,2) as avg_pd,
round(avg(lgd)*100,2) as avg_lgd,
sum(ead_exposure_at_default_o_s_amount) as total_ead,
sum(pd_annual * lgd * ead_exposure_at_default_o_s_amount) as total_expected_loss
from dbo.credit_risk_analysis_table
group by 
case 
when coupon_rate_loan_interest_rate < 2 then 'low interest rate'
when coupon_rate_loan_interest_rate < 3 then 'moderate interest rate'
when coupon_rate_loan_interest_rate < 4.5 then 'high interest rate'
else 'very high interest rate' 
end;




select top 10 * from dbo.credit_risk_analysis_table

select count(*) as total_loans,
count(maturity_months) as non_null_records,
min(maturity_months) as minimum_maturity,
max(maturity_months) as maximum_maturity,
round(avg(maturity_months) , 2) as avg_maturity,
round(stdev(maturity_months),2) as standard_maturity
from dbo.credit_risk_analysis_table;




select case when maturity_months <= 24 then 'short term'
when maturity_months < = 48 then 'medium term'
when maturity_months < = 84 then 'long term'
else 'very long term'
end as maturity_categoty,
count(*) as total_loans,
sum(case when defaulted = 1 then 1 else 0 end ) as defaulted_loan,
round(sum(case when defaulted = 1 then 1 else 0 end) * 100 / count(*), 2) as actual_defaulted_rate,
round(avg(pd_annual)*100 , 2) as avg_pd_percentage,
round(avg(lgd) * 100 , 2) as avg_lgd_percentage,
sum(ead_exposure_at_default_o_s_amount) as total_ead,
sum(pd_Annual * lgd * ead_exposure_at_default_o_s_amount) as expected_loss
from dbo.credit_risk_analysis_table
group by 
case when maturity_months <= 24 then 'short term'
when maturity_months < = 48 then 'medium term'
when maturity_months < = 84 then 'long term'
else 'very long term'
end;


select 
count(*) as total_loans,
count(el) as non_null_el,
count(calculated_el) as non_null_calculated_el,
count(el_difference) as non_null_el_difference,
 ROUND(SUM(el), 2) AS total_original_EL,

    ROUND(SUM(calculated_el), 2) AS total_calculated_EL,

    ROUND(SUM(EL_difference), 2) AS total_EL_difference,

    ROUND(AVG(ABS(EL_difference)), 2) AS avg_absolute_EL_difference,

    ROUND(MAX(ABS(EL_difference)), 2) AS maximum_absolute_EL_difference

FROM dbo.credit_risk_analysis_table; 



select min(pd_annual) * 100 as minimum_pd,
max(pd_annual) * 100 as maximum_pd,
avg(pd_annual) * 100 as avg_pg,
stdev(pd_annual) * 100 as stdev_pd
from dbo.credit_risk_analysis_table;



SELECT
    CASE
        WHEN pd_annual <= 0.01 THEN 'Very Low'
        WHEN pd_annual <= 0.03 THEN 'Low'
        WHEN pd_annual <= 0.05 THEN 'Moderate'
        WHEN pd_annual <= 0.10 THEN 'High'
        ELSE 'Very High'
    END AS PD_risk_category,

    COUNT(*) AS total_loans,

    SUM(CASE
        WHEN defaulted = 1 THEN 1.0
        ELSE 0
    END) AS defaulted_loans,

    ROUND(
        SUM(CASE WHEN defaulted = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS actual_default_rate,

    ROUND(AVG(pd_annual) * 100, 2) AS avg_pd_percent,

    ROUND(AVG(lgd) * 100, 2) AS avg_lgd_percent,

    SUM(ead_exposure_at_default_o_s_amount) AS total_ead,

    SUM(el) AS total_expected_loss

FROM dbo.credit_risk_analysis_table

GROUP BY
    CASE
        WHEN pd_annual <= 0.01 THEN 'Very Low'
        WHEN pd_annual <= 0.03 THEN 'Low'
        WHEN pd_annual <= 0.05 THEN 'Moderate'
        WHEN pd_annual <= 0.10 THEN 'High'
        ELSE 'Very High'
    END

