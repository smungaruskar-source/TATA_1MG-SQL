use tata1mg_db;


#Q.5 Count fever-panel test bookings per city per week since Aug 2026. Flag weeks that jumped more than 50% over the previous week.

with weekly as (
select c.city_name,
yearweek(	B.BOOKING_DATETIME , 3 ) AS yr_wk,
count(*) as bookings 
from lab_bookings b 
join lab_tests t  on t.test_id = b.test_id
join phlebotomists ph 
on ph.phlebotomist_id = b.phlebotomist_id
join cities c   on c.city_id = ph.city_id
where t.test_category = "Fever Panel"
and b.booking_datetime >= "2026-08-01"
group by c.city_name, yr_wk 
),

wow as (
select * , lag(bookings) over (
partition by city_name 
order by yr_wk) as prev_week 
from weekly 
)
select city_name , yr_wk,prev_week,bookings,
round(100 * (bookings - prev_week) / prev_week , 1)
as wow_growth_pct 
from wow
where bookings >= 15
and (bookings - prev_week) / prev_week > 0.5
order by yr_wk , city_name ;

