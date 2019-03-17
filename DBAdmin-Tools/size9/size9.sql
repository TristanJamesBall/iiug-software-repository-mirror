--NEED TO ADD ABS( for the indexes..... )!!!!!
--  if idx is in desc order then partn is negative!!!

database mydb;
update statistics;

grant dba to "informix";

-- i get the tablenames from that system catalog as well as nrows
-- for the tables and insert them into mysize;
-- as an example i took the stores_demo database.
--  ONE REMARK has to be made i do not count blobs
-- 
--
-- If this is run on a empty database, then fill in the values 
-- for the table mysize  that is n_rowsmax and the table name
-- where n_rowsmax is the expected nr of rows for the table
-- in question.


-- this table is created because i need to know the
-- number of rows that are going to be in each table
-- the column n_rowsmax is used to do all the calculations.
-- insert in this table :
-- number of rows for first calculation
-- number or of rows for initial load
-- number of rows that will be in table
-- number of rows that will added to the table for next extent  size.
-- the table name.
-- 

{ TABLE "informix".mysize row size = 34 number of columns = 5 index size = 0 }
create table "informix".mysize
  (
    n_rowsmax integer,
    n_row_in integer,
    n_row_av integer,
    n_row_add integer,
    tablename char(18)
  );
revoke all on "informix".mysize from "public";

-- this table is created because i need the pagesize to calculate
-- the number of rows that will fit on a page
-- a dirty hack but it works

{ TABLE "informix".pagesize row size = 8 number of columns = 2 index size = 12 }
create table "informix".pagesize
  (
    pagesizebytes integer,
    page_name char(4) not null constraint "informix".q100_1,
    primary key (page_name) constraint "informix".pkpagesize
  );
revoke all on "informix".pagesize from "public";

-- get the pagesize for this system and insert it into the
-- table pagesize

insert into pagesize
select sh_pagesize, "page"
from sysmaster:sysshmvals;


CREATE PROCEDURE "informix".calc_idx_size(collength SMALLINT, coltype INT)

-- this procedure gets the encoded column length and type and converts
-- it to the real length for storage on disk
-- the columns with datatype decimal money datetime interval varchar
-- and nvarchar are the ones that have to be converted because informix
-- stores these values encoded in the system catalog.
-- other datatypes have their length in the system catalog
-- the length in bytes is returned in an integer.

RETURNING INT;
DEFINE ret_idx_size INT;
-- when we have a decimal or money column in an index calculate
-- it's size if the column does not allow nulls the type is the
-- original type plus 256


	IF (coltype = 8 or coltype = (8 + 256) OR
	    coltype = 5 OR coltype = (5 + 256)) THEN
-- corrected by Alan Stanford training manual is wrong
--(1 + (((collength - (MOD(collength , 256))) /256 )/2));
		LET ret_idx_size =
		 (1 
		  +(1+((collength-MOD(collength,256))/256)-MOD(collength,256))/2
		  +(1+(MOD(collength , 256)))/2
	         );

-- the formula to get the number of bytes on disk for
-- decimal or money data types

-- we are dealing with varchar or nvarchar calculate the size

	ELIF (coltype = 13 OR coltype = (13 + 256) OR
	      coltype = 16 OR coltype = (16 + 256)) THEN
		IF (collength < 0) THEN
			LET ret_idx_size =
				(MOD((collength + 65536) , 256));
		ELSE
			LET ret_idx_size =
				(MOD(collength  , 256));
		END IF
-- formula to get the size for nvarchar or varchar


-- now we are dealing with datetime or intervals
	ELIF (coltype = 10 OR coltype = (10 + 256) OR
	      coltype = 14 OR coltype = (14 + 256)) THEN
		LET ret_idx_size =
		(1 + ROUND(((collength - (MOD(collength , 256))) /256 )/2));
-- the formula to calculate their sizes

	ELSE
-- finally if none of the above is true we can take the length from the
-- system catalog so a column without a decoded length
		LET ret_idx_size = collength;
	END IF

-- return the found value
RETURN ret_idx_size;
END PROCEDURE;

CREATE PROCEDURE "informix".convertnull( i INT)
-- there are still people who don't create indexes on a table
-- to get their calcutaions correct convert null to null
-- because when there is no index on a table my selects on views
-- etc return null when i add null to the size the data is going
-- to be on disk i get null back so if there is no index return 0
-- else return the value i give it.

RETURNING INT;
DEFINE j INT;
-- test input value if null return 0 else return the original
-- value

IF i IS NULL THEN
   LET j = 0;
ELSE
   LET j = i;
END IF;
RETURN j;
END PROCEDURE;

CREATE PROCEDURE "informix".rows_on_page(tot_row_size INT)

-- this procedure calculates the number of rows what will fit on
-- a page or the number of pages it will take to store a row
-- for blobs there is no solution yet
-- it gets the pagesize from a created table pagesize with only
-- one row and a primary key page_name  a dirty hack but it works
-- a decimal value of 18,8 is returned because of a row can be spread on
-- mutiple pages so the return value can be smaller then 1
-- the tot_row_size is 4 + rowsize from systables from the database in
-- question

RETURNING DECIMAL(18,8);
DEFINE p_page_size INT;
DEFINE ret_rows_on_page DECIMAL(18,8);

-- get the pagesize in bytes for this system

SELECT pagesizebytes  INTO p_page_size FROM pagesize
WHERE page_name = "page";

-- when pagesize is that large the number of rows that fits on one
-- page is smaller then 1 for instance rowsize is twice pagesize
-- the ret_rows_on_page is 0.5

	IF ((p_page_size - 28 ) < tot_row_size) THEN
		LET ret_rows_on_page = ((p_page_size - 28)/tot_row_size);
	ELSE
-- if rowsize is smaller the a page get the number of rows o a page
-- when number of rows is bigger then 255 (slot table one byte so
-- max 255 rows on a page) ret_rows_on_page must be 255

		LET ret_rows_on_page = TRUNC(((p_page_size - 28)/tot_row_size));
		IF (ret_rows_on_page > 255) THEN
			LET ret_rows_on_page = 255;
		END IF;
	END IF;
RETURN ret_rows_on_page;
END PROCEDURE;




grant  execute on "informix".calc_idx_size to "public" as "informix";
grant  execute on "informix".convertnull to "public" as "informix";
grant  execute on "informix".rows_on_page to "public" as "informix";

-- createing sysnonyms for the systables etc from the target
-- database so the views and stuf do not have to be created
-- in the target database ahum V 9 gives error -999 not implemented yet.

create synonym mysystables for systables;
create synonym mysyscolumns for syscolumns;
create synonym mysysindexes for sysindexes;

-- get the tablenames and rows from the target database
-- and insert this into the table i created to store
-- the number of expected rows in
-- in this example i am not interested in next extend sizes etc
-- so i leave these values 0

insert into mysize
select nrows, "0","0","0", tabname
from mysystables
where tabid > 99;

-- this view calcutates the number of datapages eache table
-- will have

create view pages_calc_data (datapages,tabname) as
  select round((n_rowsmax / rows_on_page((rowsize + 4.
  --select ((n_rowsmax / rows_on_page((rowsize + 4.
    ) )) ) ,tabname from "informix".mysize , mysystables  where
    (tablename = tabname ) ;

CREATE PROCEDURE page_factor()
-- this procedure returns the factor i have to multiply
-- the found number of pages with i need to do it like
-- this because i am not interested in a precision
-- when i divide the pagesize by 1 kilobyte.

RETURNING INT;
DEFINE myfactor INT;

SELECT ROUND(pagesizebytes/1024) INTO myfactor
FROM pagesize
WHERE page_name = "page";
RETURN myfactor;
END PROCEDURE;

--this view converts the found number of pages into kilobytes


create view "informix".convert_dat_kb (datakb,tabname) as
  select (datapages * page_factor() ) ,tabname from pages_calc_data;

-- this view gets the total length for each index in the target database

-- added ABS per newsgroup  JonathanL and RajibS

create view "informix".som_normal_idxl (somidx,tabname, myidxname) as
  select sum("informix".calc_idx_size(x2.collength ,x2.coltype )) ,x1.tabname
    , x0.idxname
    from "informix".mysysindexes x0 ,
         "informix".mysystables x1 ,
         "informix".mysyscolumns x2
  where
    x0.tabid > 99  AND x0.tabid = x1.tabid 
		AND x1.tabid = x2.tabid  AND x0.tabid = x2.tabid  AND
    
		((ABS(x0.part1) = x2.colno ) 
		OR (ABS(x0.part2) = x2.colno ) 
		OR (ABS(x0.part3) = x2.colno ) 
		OR (ABS(x0.part4) = x2.colno ) 
		OR (ABS(x0.part5) = x2.colno ) 
		OR (ABS(x0.part6) = x2.colno ) 
		OR (ABS(x0.part7) = x2.colno )
    OR (ABS(x0.part8) = x2.colno ) 
		OR (ABS(x0.part9) = x2.colno )
	  OR (ABS(x0.part10) = x2.colno ) 
		OR (ABS(x0.part11) = x2.colno ) 
		OR (ABS(x0.part12) = x2.colno ) 
		OR (ABS(x0.part13) = x2.colno ) 
		OR (ABS(x0.part14) = x2.colno ) 
		OR (ABS(x0.part15) = x2.colno ) 
		OR (ABS(x0.part16) = x2.colno ))
    group by x1.tabname ,x0.idxname;
-- this view adds the 9 bytes to each index and sums this to
-- other indices found for a particular table then mutliplies
-- this value with 1.25 for the general overhead see training
-- manual this is also the week spot in this whole calculation
-- the numbers found for index sizes are not accurate it is an
-- estimate which will be more accurate if a table is created
-- with indices and after that filled.

create view "informix".indsizetab (totind,tabname) as
  select (sum((x0.somidx + 9. ) ) * 1.25 ) , x0.tabname
  from "informix".som_normal_idxl x0
  group by x0.tabname ;

-- this view converts the found sizes from indexes into
-- kilobytes.

create view "informix".kbind (kbindexuse,tabname) as
  select ((x1.totind * x0.n_rowsmax ) / 1024. ) ,x1.tabname
from "informix".mysize x0 ,"informix".indsizetab x1
where (x0.tablename = x1.tabname ) ;
-- this view calculates the  total size a table will have


create view "informix".total_size (kbused,tabname) as
  select (x0.datakb + "informix".convertnull(x1.kbindexuse )) ,x0.tabname
    from "informix".convert_dat_kb x0 ,outer("informix".kbind x1 )
where (x0.tabname = x1.tabname ) ;

-- select the inserted stuf
select * from mysize;
-- select number of datapages
select * from pages_calc_data;
-- convert it to kilobytes
select * from convert_dat_kb;
-- get index sizes
select * from som_normal_idxl;
-- get the recalculated index stuf
select * from indsizetab;
-- get the index stuf converted to kilobytes
select * from kbind;
-- get the total space in kilobytes for each table
select * from total_size;

-- if there is a need to calculate first and next
-- sizes run these sql stmts
-- update mysize
-- set n_rowsmax = n_rows_in
-- where 1=1; then the select statements above
-- or just select * from total_size;
-- for the next size
-- update mysize
-- set n_rowsmax = n_rows_add
-- where 1=1; then the select statements above
-- or just select * from total_size;
-- extra note INDEX CALCULATIONS ARE NOT ACCURATE
-- THEY ARE AN ESTIMATE ALSO I DID NOT PAY ATTENTION
-- TO BLOB COLUMS THIS HAS TO BE CALCUTED BY HAND OR..
-- AND ADDED TO THE SPACE THE TABLE USES.
-- ANYAWAY HAVE FUN
