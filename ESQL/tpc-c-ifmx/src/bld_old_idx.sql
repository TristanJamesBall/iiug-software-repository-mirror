--ALTER TABLE history DROP CONSTRAINT hist1 ; 
--#                                   ^
--#  623: Unable to find CONSTRAINT (hist1).
--#
--ALTER TABLE history DROP CONSTRAINT hist2; 
--ALTER TABLE order_line DROP CONSTRAINT ol2;
--ALTER TABLE stock DROP CONSTRAINT stock3;
--ALTER TABLE oorder DROP CONSTRAINT oorder_02 ;
--ALTER TABLE customer DROP CONSTRAINT custom1;
--ALTER TABLE customer DROP CONSTRAINT custom2;
--ALTER TABLE district DROP CONSTRAINT dist2;
--ALTER TABLE district DROP CONSTRAINT dist1;
--
--ALTER TABLE item DROP CONSTRAINT item1 ;
--ALTER TABLE new_order DROP CONSTRAINT no2;
--ALTER TABLE new_order DROP CONSTRAINT no1;
--ALTER TABLE oorder DROP CONSTRAINT oorder1;
--ALTER TABLE order_line DROP CONSTRAINT ol3;
--ALTER TABLE order_line DROP CONSTRAINT ol1;
--ALTER TABLE stock DROP CONSTRAINT stock2;
--ALTER TABLE stock DROP CONSTRAINT stock1;
--ALTER TABLE warehouse DROP CONSTRAINT wareh1;
-------
--DROP INDEX iu_customer_01 ;
--CREATE UNIQUE INDEX iu_customer_01 on customer(c_w_id,c_d_id,c_id) in data02 ;
DROP INDEX id_customer_02 ;
CREATE INDEX id_customer_02 on customer(c_w_id,c_d_id,c_last) ;
DROP INDEX iu_district_01 ;
CREATE UNIQUE INDEX iu_district_01 on district(d_w_id,d_id) in data02 ;
DROP INDEX iu_item_01 ;
CREATE UNIQUE INDEX iu_item_01 on item(i_id) in data02 ;
DROP INDEX iu_new_order_01 ;
CREATE UNIQUE INDEX iu_new_order_01 on new_order(no_w_id,no_d_id,no_o_id) in data02 ;
DROP INDEX iu_oorder_01 ;
CREATE UNIQUE INDEX iu_oorder_01 on oorder(o_w_id,o_d_id,o_id) in data02 ;
DROP INDEX iu_order_line_01 ;
CREATE UNIQUE INDEX iu_order_line_01 on order_line(ol_w_id,ol_d_id,ol_o_id,ol_number) in data02 ;
DROP INDEX iu_stock_01 ;
CREATE UNIQUE INDEX iu_stock_01 on stock (s_w_id,s_i_id) in data02 ;
--DROP INDEX iu_warehouse_01 ; --(@)
--CREATE UNIQUE INDEX iu_warehouse_01 on warehouse(w_id) IN data02 ;
--DROP INDEX id_customer_01 ;
--CREATE INDEX id_customer_01 on customer(c_w_id,c_d_id) in data02 ;
--DROP INDEX id_district_01 ;
--CREATE INDEX id_district_01 on district(d_w_id) in data02 ;
--DROP INDEX id_history_01 ;
--CREATE INDEX id_history_01 on history (h_c_w_id,h_c_d_id,h_c_id) in data02 ;
--DROP INDEX id_history_03 ; --(@)
--CREATE INDEX id_history_03 on history (h_w_id,h_d_id) in data02 ;
--DROP INDEX id_new_order_01 ; --(@)
--CREATE INDEX id_new_order_01 on new_order(no_w_id,no_d_id,no_o_id) in data02 ;
--DROP INDEX id_oorder_01 ;
--CREATE INDEX id_oorder_01 on oorder(o_w_id,o_d_id,o_c_id) in data02 ;
--DROP INDEX id_order_line_01 ;
--CREATE INDEX id_order_line_01 on order_line (ol_w_id,ol_d_id,ol_o_id) in data02 ;
--DROP INDEX id_order_line_02 ;
--CREATE INDEX id_order_line_02 on order_line (ol_supply_w_id,ol_i_id) in data02 ;
--DROP INDEX id_stock_01 ; --(@)
--CREATE INDEX id_stock_01 on stock (s_w_id,s_i_id) in data02 ;
--DROP  INDEX id_stock_02 ; --(@)
CREATE INDEX id_stock_02 on stock (s_i_id) in data02 ;
 CREATE INDEX id_lastname on customer(c_last) ;
-
ALTER TABLE customer ADD CONSTRAINT PRIMARY KEY (c_w_id,c_d_id,c_id) CONSTRAINT custom1;
ALTER TABLE district ADD CONSTRAINT PRIMARY KEY (d_w_id,d_id) CONSTRAINT uist1;
ALTER TABLE item ADD CONSTRAINT PRIMARY KEY (i_id) CONSTRAINT item1;
ALTER TABLE new_order ADD CONSTRAINT PRIMARY KEY (no_w_id,no_d_id,no_o_id) CONSTRAINT no1;
ALTER TABLE oorder ADD CONSTRAINT PRIMARY KEY (o_w_id,o_d_id,o_id) CONSTRAINT oorder1;
ALTER TABLE order_line ADD CONSTRAINT PRIMARY KEY (ol_w_id,ol_d_id,ol_o_id,ol_number) CONSTRAINT ol1;
ALTER TABLE stock ADD CONSTRAINT PRIMARY KEY (s_w_id,s_i_id) CONSTRAINT stock1;
ALTER TABLE warehouse ADD CONSTRAINT PRIMARY KEY (w_id) CONSTRAINT wareh1;
ALTER TABLE customer ADD CONSTRAINT FOREIGN KEY (c_w_id,c_d_id) REFERENCES district (d_w_id,d_id) CONSTRAINT custom2;
ALTER TABLE district ADD CONSTRAINT FOREIGN KEY (d_w_id) REFERENCES warehouse (w_id) CONSTRAINT dist2;
ALTER TABLE history ADD CONSTRAINT FOREIGN KEY (h_c_w_id,h_c_d_id,h_c_id) REFERENCES customer (c_w_id,c_d_id,c_id) /* DEFERRABLE */ CONSTRAINT hist1;
ALTER TABLE history ADD CONSTRAINT FOREIGN KEY (h_w_id,h_d_id) REFERENCES district (d_w_id,d_id) CONSTRAINT hist2;
ALTER TABLE new_order ADD CONSTRAINT FOREIGN KEY (no_w_id,no_d_id,no_o_id) REFERENCES oorder (o_w_id,o_d_id,o_id) CONSTRAINT no2;
ALTER TABLE oorder ADD CONSTRAINT FOREIGN KEY (o_w_id,o_d_id,o_c_id) REFERENCES customer (c_w_id,c_d_id,c_id) CONSTRAINT oorder_02;
ALTER TABLE order_line ADD CONSTRAINT FOREIGN KEY (ol_supply_w_id,ol_i_id) REFERENCES stock (s_w_id,s_i_id) CONSTRAINT ol3;
ALTER TABLE order_line ADD CONSTRAINT FOREIGN KEY (ol_w_id,ol_d_id,ol_o_id) REFERENCES oorder (o_w_id,o_d_id,o_id) CONSTRAINT ol2;
ALTER TABLE stock ADD CONSTRAINT FOREIGN KEY (s_i_id) REFERENCES item (i_id) CONSTRAINT stock3;
ALTER TABLE stock ADD CONSTRAINT FOREIGN KEY (s_w_id) REFERENCES warehouse (w_id) CONSTRAINT stock2;
