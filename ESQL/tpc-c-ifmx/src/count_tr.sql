--delete from transaction_list ;
select max(timestamp)-min(timestamp),max(timestamp)
from transaction_list;
select type,count(*)
from transaction_list
where timestamp > "2012-05-12 13:42:45.00284"
group by 1
