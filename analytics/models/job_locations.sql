select job_location from(
select
    job_location,
    count(*) as postings
from {{ref ('job_postings')}}
where job_location is not null
group by job_location
order by postings desc)