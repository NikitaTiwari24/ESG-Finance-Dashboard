create database esg_project;
use esg_project;
SELECT * FROM esg_project.company_esg_financial_dataset;

-- 1 Companies with negative Profit Margin (loss-making companies) 
select CompanyName,ProfitMargin,Industry from company_esg_financial_dataset
where ProfitMargin < 0;

-- 2 Top 10 companies by Market Cap
select CompanyName, MarketCap from company_esg_financial_dataset
order by MarketCap desc limit 10;

-- 3 Technology industry companies, sorted by ESG score
select CompanyName, Industry,ESG_Overall from company_esg_financial_dataset
where Industry='Technology'
order by ESG_Overall desc;

-- 4 Companies in Europe during 2020
select CompanyName, Region,Year from company_esg_financial_dataset
where Region = 'Europe' and Year = 2020;

-- 5  Companies with ESG_Overall score above 90
select CompanyName, ESG_Overall from company_esg_financial_dataset
where ESG_Overall > 90;

-- 6 Average ESG score by Industry
-- intermediate question 
select Industry , round(avg(ESG_Overall),2) as 'esg_overall' from company_esg_financial_dataset
group by Industry
order by esg_overall desc ;

-- 7 Number of records per Region
select Region,count(CompanyID) from company_esg_financial_dataset
group by Region
order by count(CompanyID) desc;

-- 8 Average Profit Margin by Year
select round(avg(ProfitMargin),2) as 'avg_profit_margin' ,year from company_esg_financial_dataset
group by year ;

-- 9 Industries with average ESG score above 55 
select Industry,avg(ESG_Overall) from company_esg_financial_dataset
group by Industry
having avg(ESG_Overall) > 55;

-- 10 Min and Max Revenue per Industry
select Industry,min(Revenue),max(Revenue) from company_esg_financial_dataset
group by Industry
order by max(Revenue) desc;

-- 11 Average Profit Margin by Industry AND Region
select Industry,Region,avg(ProfitMargin) from company_esg_financial_dataset
group by Industry,Region ;

-- 12 Label each row as Above/Below the overall average ESG score
select CompanyId,ESG_Overall,
case 
when  ESG_Overall > (select avg(ESG_Overall) from company_esg_financial_dataset)
then "Above Average" 
when  ESG_Overall < (select avg(ESG_Overall) from company_esg_financial_dataset) 
then "Below Average"
else "Equal to average" 
end as esg_overall
from esg_project.company_esg_financial_dataset; 

-- 13 Top 3 companies per Industry by Market Cap
select CompanyName, CompanyID, Industry, MarketCap , rnk 
from( 
select CompanyName, CompanyID, Industry, MarketCap ,
row_number() over (partition by Industry order by MarketCap desc) as rnk 
from company_esg_financial_dataset ) ranked 
where rnk <= 3;

-- 14 Companies whose ESG score is above their own Industry's average
select CompanyID, CompanyName, Industry from company_esg_financial_dataset t1
where ESG_Overall > 
(select avg(ESG_Overall) from company_esg_financial_dataset  t2 
where t1.Industry =t2.Industry) ;

-- 15 Year-over-Year Revenue change per company
select CompanyID,CompanyName,year,Revenue,
lag(Revenue) over(partition by CompanyID order by CompanyID) as 'Previous year revenue',
round(Revenue - lag(Revenue) over(order by CompanyID),2) as 'revenue change'
from company_esg_financial_dataset ;

-- 16 Industry with highest avg Environmental score vs lowest avg Profit Margin
select Industry,avg(Esg_Environmental),avg(ProfitMargin)
from company_esg_financial_dataset
group by Industry
order by avg(ESG_Environmental) desc;

-- 17 Top 5 Region-Industry combinations by average Market Cap
select Region , Industry,avg(MarketCap) from company_esg_financial_dataset
group by Region,Industry
order by avg(MarketCap) desc limit 5;

-- 18 Count of negative GrowthRate records, broken down by Industry
select Industry,count(CompanyName) from company_esg_financial_dataset
where GrowthRate < 0
group by Industry;

-- 19 Top 10 highest Carbon Emitting companies with their Environmental score
select CompanyName,round(avg(CarbonEmissions),2),round(avg(ESG_Environmental),2) from company_esg_financial_dataset
group by CompanyName
order by avg(CarbonEmissions) desc limit 10