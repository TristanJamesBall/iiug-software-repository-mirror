--alter table "informix".order_line drop constraint "informix".ol1 ;
--alter table "informix".order_line drop constraint "informix".ol2 ;
--alter table "informix".order_line drop constraint "informix".ol3;

alter table order_line type (raw) ;
--drop index "informix".iu_order_line_01 ;
create unique cluster index "informix".iu_order_line_01 on "informix".order_line (ol_number,ol_o_id,ol_d_id,ol_w_id) using btree in data01;
alter table order_line type (standard) ;
alter table "informix".order_line add constraint primary key                     (ol_number,ol_o_id,ol_d_id,ol_w_id) constraint "informix".ol1 ;
