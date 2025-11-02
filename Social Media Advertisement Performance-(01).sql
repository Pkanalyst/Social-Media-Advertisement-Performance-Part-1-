create table ad_events(
event_id varchar,
ad_id varchar,
user_id varchar,
timestamps timestamp,
day_of_week varchar(20),
time_of_day varchar(20),
event_type varchar);

copy ad_events
FROM 'E:\Datasets\Social Media Advertisement Performance/ad_events.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

select * from ad_events;



create table users(
user_id varchar,
user_gender varchar,
user_age int,
age_group varchar,
country varchar,
location varchar,
interests varchar);

copy users
FROM 'E:\Datasets\Social Media Advertisement Performance/users.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

select * from users;


create table ads(
ad_id varchar,
campaign_id varchar,
ad_platform varchar,
ad_type varchar,
target_gender varchar,
target_age_group varchar,
target_interests varchar);

copy ads
FROM 'E:\Datasets\Social Media Advertisement Performance/ads.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

select * from ads;

create table campaigns(
campaign_id varchar,
name varchar,
start_date date,
end_date date,
duration_days int,
total_budget decimal);
 
copy campaigns
FROM 'E:\Datasets\Social Media Advertisement Performance/campaigns.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

select * from campaigns;


                   Basic SQL Questions (Focus: Single-Table Queries & Simple Aggregations)
				   
These questions focus on understanding the fundamental shape and makeup of each table.

'1.	Event Volume: How many total ad events are recorded in the ad_event table?'
    select count(*) from ad_events;
	
'2.	Unique Users: How many unique users are in the users table?'
    select count(user_id) as Unique_users from users;
	
'3.	Ad Types: What are the different types of ads (ad_type) available, and how many ads fall into each type?' 
   '(Use the ads table).'
    select ad_type,count(ad_type) from ads 
    group by ad_type;
	
'4.	User Demographics: List the count of users for each unique country and sort them by the highest count.'
    select country,count(country) total_users from users
	group by country
	order by total_users desc;
	
'5.	Campaign Duration: From the campaign table, find the average, minimum, and maximum duration_days for all' 
    'campaigns.'
	 select avg(duration_days),min(duration_days),max(duration_days) from campaigns;

                    
					Basic SQL Questions (Focus: Single-Table Queries & Simple Aggregations)

These focus on initial data checks, counts, and simple distributions.

'1.	Event Volume per Day: Count the total number of ad events that occurred on each unique day of the week.'
    select day_of_week,count(day_of_week) as Total_events from ad_events
	group by day_of_week
	order by day_of_week desc;
	
'2.	User Geography Count: List all the distinct countries where users are located and the number of users in each.'
    select country,count(user_id) Total_users from users
	group by country
	order by Total_users desc;
	
'3.	Specific Event Type Count: How many of the total ad events are of a specific type, for example, 'click'
    (if 'click' is a value in event_type)?'
      select event_type,count(event_type) as Total_events from ad_events
	  group by event_type
	  order by Total_events desc;
	
'4.	Campaign Budget Range: Find the minimum and maximum total_budget across all campaigns.'
    select min(total_budget),max(total_budget) from campaigns;  

'5.	User Interest Uniqueness: How many unique interests are listed across all users? 
(This may require parsing the string, but a simple COUNT(DISTINCT interests) is a good start).'

 select count(distinct(interests)) from users;

________________________________________





                    Intermediate SQL Questions (Focus: Joins, Grouping, and Date/Time Functions)
					
These questions involve combining data from multiple tables and performing more complex aggregations.

'1.	Ad Performance by Type: Calculate the total number of events (ad_event count) for each ad type'
    '(e.g., 'banner', 'video'). (Requires joining ad_event and ads).'
	select AD.ad_type as Ad_type,count(AE.event_id) as ad_event_count from ads as AD inner join ad_events as AE
	on AD.ad_id = AE.ad_id
	group by Ad_type;
	
'2.	Top Performing Campaigns: Identify the Top 5 campaigns (by campaign_id and name) that generated the '
    'highest total number of ad events. (Requires joining ad_event, ads, and campaign).'
    select C.campaign_id,C.name,count(AE.event_id) as campaign_event_count from 
	campaigns as C inner join ads as AD
	on  C.campaign_id = AD.campaign_id inner join ad_events as AE
	on AD.ad_id=AE.ad_id
	group by C.campaign_id,C.name
	order by campaign_event_count desc
	limit 5;
		 
'3.	Hourly Engagement: What is the total number of ad events broken down by hour of the day (time_of_day)?' 
    'Which hour has the highest engagement? (Use ad_event).'
	select time_of_day,count(*) Total_ad_events from ad_events
	group by time_of_day
	order by Total_ad_events desc;
	
'4.	Demographic Performance: Calculate the total number of events for each age group.' 
    '(Requires joining ad_event and users).'
     select U.age_group,count(AE.event_id) as Total_ad_events from users as U inner join ad_events as AE
	 on U.user_id=AE.user_id
	 group by U.age_group
	 order by Total_ad_events desc;
	
'5.	Gender Distribution of Ad Events: Determine the percentage distribution of ad events by user gender.' 
    '(Requires joining ad_event and users).'
	select U.user_gender,(cast(count(AE.event_id) as numeric)/400000)*100 as ad_events_percentage 
	 from users as U inner join ad_events as AE
	 on U.user_id=AE.user_id
	 group by U.user_gender
	 order by ad_events_percentage desc;

	 

                    Low-Intermediate SQL Questions (Focus: Simple Joins & Filtering)
					
These involve combining two tables or applying specific filtering criteria to aggregated results.

'1.	Events by Platform: Determine the total number of ad events (ad_event count) broken down by the ad platform 
    (ad_platform). (Requires joining ad_event and ads).'
	select AD.ad_platform,count(AE.event_id) from ads as AD inner join ad_events as AE
	on AD.ad_id=AE.ad_id
	group by AD.ad_platform;
	
'2.	Campaign Events by Age Group: For a specific campaign (e.g., campaign_id = '1,2,3'), calculate the total number'
    'of events generated by each age group. (Requires joining ad_event, users, and filtering).'
	 select U.age_group,count(AE.event_id) as Total_ad_events from users as U inner join ad_events as AE
	 on U.user_id=AE.user_id inner join ads as AD
	 on AE.ad_id=AD.ad_id inner join campaigns as C
	 on AD.campaign_id=C.campaign_id
	 where C.campaign_id in ('1','2','3')
	 group by U.age_group
	 order by Total_ad_events desc;
	 
'3.	Users with No Events: (Left/Right Join Practice) Identify all the users from the users table who have not' 
    'recorded any event in the ad_event table. (Requires a Left/Right Join and filtering for NULLs).'
	select U.user_id ,count(AE.event_id) as Total_events from users as U left join ad_events as AE
	on U.user_id=AE.user_id
	group by U.user_id
	having count(AE.event_id)=0 ;
	
'4.	Targeted vs. General Ads: Compare the total event volume between ads that have a specific target_gender' 
    'defined (e.g., 'Male' or 'Female') and ads where the target_gender is NULL or 'All'.' 
    '(Requires a subquery or a CASE statement on the ads table).'
	select
    case
        when A.target_gender in ('Male', 'Female') then 'specifically targeted'
        else 'general/untargeted'
    end as ad_target_category,
    count(AE.event_id) as total_event_volume from ad_events as AE inner join ads as A
    on AE.ad_id = A.ad_id
    group by ad_target_category
    order by total_event_volume desc;
    
	
'5.	Recent Campaign Performance: Identify all campaigns that started within the last 30 days' 
   '(assuming you can derive the current date) and count the total number of events they have generated.' 
   '(Requires joining ad_event and campaign and using date functions).'
   select C.campaign_id,C.name,count(AE.event_id) from campaigns as C inner join ads as AD 
   on C.campaign_id=AD.campaign_id inner join ad_events as AE
   on AD.ad_id=AE.ad_id
   where C.start_date between '01-07-2025' and '31-07-2025'
   group by C.campaign_id,C.name;

   
________________________________________


                 Mid-Intermediate SQL Questions (Focus: Multi-Table Joins & Basic KPI Calculation)
				 
These require joining three or more tables and calculating key performance indicators (KPIs).

'1.	Top User by Events: Identify the user_id, user_gender, and country of the single user who generated the' 
   'highest total number of ad events. (Requires joining ad_event and users).'
   select U.user_id,U.user_gender,U.country,count(AE.event_id) as Total_events from users as U inner join ad_events AE
   on U.user_id=AE.user_id
   group by U.user_id,U.user_gender,U.country
   order by Total_events desc
   limit 1;
'2.	Average Budget per Ad Type: Calculate the average total_budget of the campaign associated with each unique ad' 
   'type. (Requires joining ads and campaign).'
   select AD.ad_type,avg(C.total_budget) as Average_budget from ads as AD inner join campaigns as C
   on AD.campaign_id=C.campaign_id
   group by AD.ad_type;
   
'3.	Event Distribution by Location and Time: For the top 3 countries by user count, analyze the distribution of '
   'ad events by time of the day (time_of_day). Which country shows the strongest late-night engagement?' 
   '(Requires subqueries or CTEs for filtering and multi-column grouping).'
   
   with To_3_countries as (select country,count(user_id) as Total_users from users
                           group by country
                           order by Total_users desc 
						   limit 3),
						   
    late_night_engagement as (select U.country,AE.time_of_day,count(AE.event_id) as Total_events
                              from users as U inner join ad_events as AE
							  on U.user_id = AE.user_id
							  where time_of_day='Night'
							  group by U.country,AE.time_of_day)
							  
    select T3.country,LNE.time_of_day,LNE.Total_events 
	from To_3_countries as T3 inner join late_night_engagement as LNE
	on T3.country=LNE.country
	order by Total_events desc;

	
                 Mid-Intermediate SQL Questions (New Focus on Sub-queries for Filtering)
				 
These questions use sub-queries in the WHERE or FROM clause for simple filtering or calculation.

'1.	Above-Average Budget Ads: Identify all the ads (ad_id and ad_platform) that belong to a campaign whose' 
    'total_budget is greater than the average budget of all campaigns.'
'o	SQL Technique: Sub-query to calculate AVG(total_budget) and use it in the outer query's WHERE clause.''
     select AD.ad_id,Ad.ad_platform,sum(C.total_budget) as Total_Budget from ads as AD inner join campaigns as C
	 on AD.campaign_id=C.campaign_id
	 where Total_Budget >(select avg(total_budget) from campaigns)
	 group by AD.ad_id,Ad.ad_platform;
	 
'2. Highly Engaged Users: Find the user_id and country of all users who have generated a total number of ad events'
   'that is greater than the overall average number of events per user.'
'o	SQL Technique: Sub-query to calculate AVG(COUNT(*)) grouped by user_id, then filter the main query's results.''

    select U.user_id,U.country,count(AE.event_id) as Total_events from users as U inner join ad_events as AE
	on U.user_id = AE.user_id
	group by U.user_id,U,country
	having count(AE.event_id)>(select count(event_id)/count(distinct(user_id)) from ad_events);
