--alter table order_line drop constraint ol1;
--alter table order_line drop constraint ol2;
--alter table order_line drop constraint ol3;
--alter table order_line type (raw) ;
alter fragment on table order_line
init in data02 ;
--alter table order_line type (standard) ;
