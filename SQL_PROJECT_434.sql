CREATE DATABASE ENERGYDB2;
USE ENERGYDB2;

-- 1. country table
CREATE TABLE country (
    CID VARCHAR(10) PRIMARY KEY,
    Country VARCHAR(100) UNIQUE
);

SELECT * FROM COUNTRY;

-- 2. emission_3 table
CREATE TABLE emission_3 (
    country VARCHAR(100),
    energy_type VARCHAR(50),
    year INT,
    emission INT,
    per_capita_emission DOUBLE,
    FOREIGN KEY (country) REFERENCES country(Country)
);

SELECT * FROM EMISSION_3;

-- 3. population table
CREATE TABLE population (
    countries VARCHAR(100),
    year INT,
    Value DOUBLE,
    FOREIGN KEY (countries) REFERENCES country(Country)
);

SELECT * FROM POPULATION;

-- 4. production table
CREATE TABLE production (
    country VARCHAR(100),
    energy VARCHAR(50),
    year INT,
    production INT,
    FOREIGN KEY (country) REFERENCES country(Country)
);

SELECT * FROM PRODUCTION;

-- 5. gdp_3 table
CREATE TABLE gdp_3 (
    Country VARCHAR(100),
    year INT,
    Value DOUBLE,
    FOREIGN KEY (Country) REFERENCES country(Country)
);

SELECT * FROM GDP_3;

-- 6. consumption table
CREATE TABLE consumption (
    country VARCHAR(100),
    energy VARCHAR(50),
    year INT,
    consumption INT,
    FOREIGN KEY (country) REFERENCES country(Country)
);

SELECT * FROM CONSUMPTION;

select * from country;
select * from gdp_3;
select * from consumption;
select * from production;
select * from population;
select * from emission_3;



-- data analysis questions

               -- General & Comparative Analysis 

-- 1. What is the total emission per country for the most recent year available?
select country,year,sum(emission) as total_emission
from emission_3
where year = (select  max(year) from emission_3)
group by country ,year
order by total_emission desc;

-- 2. What are the top 5 countries by GDP in the most recent year?
select country,year,value as gdp 
from gdp_3
where year = (select max(year) from gdp_3)
order by gdp desc
limit 5; 

-- 3. Compare energy production and consumption by country and year.
select p.country,p.year,p.energy,p.production,c.consumption 
from production p
join consumption c
on p.country = c.country 
and p.year = c.year
and p.energy = c.energy ;

-- 4. Which energy types contribute most to emissions across all countries?
select energy_type,sum(emission) as total_emission
from emission_3
group by energy_type
order by total_emission desc;

                 -- Trend Analysis Over Time 

-- 5. How have global emissions changed year over year?
select year,sum(emission) as global_emission
from emission_3
group by year
order by year;

-- 6. What is the trend in GDP for each country over the given years?
select country ,year ,value as gdp
from gdp_3
order by country ,year;

-- 7. How has population growth affected total emissions in each country?
select p.countries as country,p.year,p.value as population,sum(e.emission) as total_emission
from population p
join emission_3 e
on p.countries = e.country and p.year = e.year
group by p.countries ,p.year,p.value;

-- 8. Has energy consumption increased or decreased over the years for major economies?
select country,year,sum(consumption) as total_consumption
from consumption
group by country,year
order by country ,year;

-- 9. What is the average yearly change in emissions per capita for each country?
select e1.country,
       avg(e2.per_capita_emission - e1.per_capita_emission) as avg_yearly_change
from emission_3 e1
join emission_3 e2
on e1.country = e2.country
and e2.year = e1.year + 1
group by e1.country;

                --  Ratio & Per Capita Analysis 

-- 10. What is the emission-to-GDP ratio for each country by year?
select e.country,e.year,
	   sum(e.emission) /max( g.value )as emission_to_gdp_ratio
from emission_3 e
join gdp_3 g
on e.country = g.country and e.year = g.year 
group by e.country ,e.year
order by e.country,e.year;

-- 11. What is the energy consumption per capita for each country over the last decade?
select c.country,c.year,
	   sum(c.consumption) /max( p.value) as consumption_per_capita
from consumption c
join population p
on c.country = p.countries and c.year = p.year 
where c.year >= (select max(year) - 9 from consumption)
group by c.country ,c.year;

-- 12. How does energy production per capita vary across countries?
select p.country,p.year,
       sum(p.production) / max(pop.value) as production_per_capita
from production p
join population pop
on p.country = pop.countries and p.year = pop.year
group by p.country ,p.year;
-- 13. Which countries have the highest energy consumption relative to GDP?
select c.country ,c.year,
       sum(c.consumption) / max(g.value) as consumption_gdp_ratio
from consumption c
join gdp_3 g
on c.country = g.country and c.year = g.year
group by c.country,c.year 
order by consumption_gdp_ratio desc;
-- 14. What is the correlation between GDP growth and energy production growth?
select g.country ,g.year,max(g.value) as gdp,
       sum(p.production) as total_production
from gdp_3 g
join production p
on g.country = p.country and g.year = p.year
group by g.country ,g.year;

               --  Global Comparisons -

-- 15. What are the top 10 countries by population and how do their emissions compare?
select p.countries as country,
       p.year,
       max(p.Value) AS population,
       coalesce(SUM(e.emission), 0) AS total_emission
from population p
left join emission_3 e
on p.countries = e.country 
and p.year = e.year
where p.year = (select max(year) from population)
group by p.countries, p.year
ORDER BY population desc
limit 10;

-- 16. Which countries have improved (reduced) their per capita emissions the most over the last decade?
select country,min(per_capita_emission) - max(per_capita_emission) as reduction
from emission_3
where year >= (select max(year) -10 from emission_3)
group by country 
order by reduction asc;

-- 17. What is the global share (%) of emissions by country?
select country,sum(emission) * 100/ 
               (select sum(emission) from emission_3) as global_share_percent
from emission_3
group by country 
order by global_share_percent desc;

-- 18. What is the global average GDP, emission, and population by year?
select g.year ,
       avg(g.value) as avg_gdp,
       avg(e.emission) avg_emission ,
       avg(p.value) as avg_population
from gdp_3 g
join emission_3 e on g.country = e.country and g.year = e.year
join population p on g.country = p.countries and g.year = p.year 
group by g.year 
order by g.year ;

