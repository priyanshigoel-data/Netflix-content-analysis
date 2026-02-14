-- netflix data

drop table if exists netflix;
create table netflix (
show_id varchar(10),
type varchar(10),
title varchar(250),
director varchar(250),
casts varchar(1050),
country varchar(550),
date_added varchar(250),
release_year int,
rating varchar(250),
duration varchar(250),
listed_in varchar(250),
description varchar(550)
);


select* from netflix;


--1. Count the Number of Movies vs TV Shows

select type, count(*)
from netflix
group by 1;

--2. Find the Most Common Rating for Movies and TV Shows

select type, rating
from 
(
select type, rating, count(*),
rank() over (partition by type order by count(*) desc) as ranking
from netflix
group by 1,2
) as t1
Where ranking =1;

--List All Movies Released in a Specific Year (e.g., 2020)

select title, release_year
from netflix 
group by 1,2
order by 2 desc;

select title, release_year
from netflix 
Where release_year = 2020
group by 1,2
order by 2 desc;


--4. Find the Top 5 Countries with the Most Content on Netflix

select 
unnest(string_to_array(country,',')) ,count(*)
from netflix
group by 1
order by 2 desc
limit 5;

--5. Identify the Longest Movie

select *
from netflix
Where type='Movie' and 
duration = (select max(duration) from netflix);

--6. Find Content Added in the Last 5 Years

select *
from netflix 
Where date_added is not null
and to_date(date_added, 'month dd,yyyy') >= current_date - interval '5 years';

--7. Find All Movies/TV Shows by Director 'Rajiv Chilaka'

select *
from (select*,
trim(unnest(string_to_array(director,',')))
from netflix) as t
where director='Rajiv Chilaka';

--8. List All TV Shows with More Than 5 Seasons

select *
from netflix 
Where type='TV Show' and
split_part(duration,' ',1)::Int >6;


--9.Count the Number of Content Items in Each Genre

select 
unnest(string_to_array(listed_in,',')) as genre,
count(*)
from netflix
group by 1
order by 2 desc;

--10.Find each year and the average numbers of content release in India on netflix.

SELECT
  release_year,
  COUNT(*) AS total_content,
  AVG(COUNT(*)) OVER () AS avg_content_per_year
FROM (
  SELECT
    release_year,
    TRIM(unnest(string_to_array(country, ','))) AS country_name
  FROM netflix
  WHERE country IS NOT NULL
) t
WHERE country_name = 'India'
GROUP BY release_year
ORDER BY release_year;

--11. List All Movies that are Documentaries

select *
from(select *, trim(unnest(string_to_array(listed_in,','))) from netflix) as t 
WHERE type='Movie' and listed_in ='Documentaries';



--12. Find All Content Without a Director

select *
from netflix 
WHERE director is null;

--13. Find How Many Movies Actor 'Salman Khan' Appeared in the Last 10 Years

select count(*) from(select release_year,type,trim(unnest(string_to_array(casts,',')))as actor from netflix) as t
WHERE type = 'Movie'
and actor='Salman Khan' 
and release_year >= EXTRACT(YEAR FROM CURRENT_DATE) - 10

select *
from(select*, trim(unnest(string_to_array(casts,',')))as actor from netflix) as t
WHERE type = 'Movie'
and actor='Salman Khan' 
and release_year >= EXTRACT(YEAR FROM CURRENT_DATE) - 10

--14. Find the Top 10 Actors Who Have Appeared in the Highest Number of Movies Produced in India

select count(*),
trim(unnest(string_to_array(casts,',')))as actor
from netflix
WHERE country like '%India%'
group by 2
order by 1 desc
limit 10;

select count(*),
trim(unnest(string_to_array(casts,',')))as actor
from (select*, trim(unnest(string_to_array(country,','))) as countryy from netflix) as t
WHERE countryy='India'
group by 2
order by 1 desc
limit 10;

--15. Categorize Content Based on the Presence of 'Kill' and 'Violence' Keywords

SELECT
  title,
  description,
  CASE
    WHEN description ILIKE '%kill%' AND description ILIKE '%violence%' 
      THEN 'Kill & Violence'
    WHEN description ILIKE '%kill%' 
      THEN 'Kill'
    WHEN description ILIKE '%violence%' 
      THEN 'Violence'
    ELSE 'None'
  END AS content_category
FROM netflix;

select * from netflix;




