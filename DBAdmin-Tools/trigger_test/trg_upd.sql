--====================================================================--
-- trg_upd.sql
--====================================================================--

--drop database trg_tst;    -- Make this active for re-creation. 
create database trg_tst in ibs with buffered log;

create table b_tst1
      (tst1_cd                  char(2) not null,
       tst1_nm                  char(25) not null
);

create table b_tst3
      (tst3_cd                 char(3) not null,
       tst3_nm                 char(15) not null
);

create table b_tst2
      (srv_area_cd              char(3),
       srv_area_nm              char(20),
       tst1_cd                  char(2),
       tst3_cd                 char(3)
);

---------------------
-- Dummy procedure --
---------------------
create procedure init_vl()
define l_count      integer;
define l_str        char(99);
    set debug file to "spltrace.tst" with append;
    let l_str =  "- init_vl() -"; trace l_str;
    select count(*) into l_count from b_tst1;
end procedure;

-----------------------------------------
-- Check whether country code is valid --
-----------------------------------------
create procedure vl_tst1(a_tst1 like b_tst1.tst1_cd)
define l_count      integer;
define l_str        char(99);
    set debug file to "spltrace.tst" with append;
    let l_count = 0;
    select count(*) into l_count from b_tst1 where tst1_cd = a_tst1;
    let l_str = "- vl_tst1(" || a_tst1 || ") -" || l_count ||"-";
    trace l_str;
    if ( l_count = 0 ) then
        raise exception -746,0 ,"Invalid Country Code";
    end if;
end procedure;

------------------------------------------
-- Check whether currency code is valid --
------------------------------------------
create procedure vl_tst3(a_tst3 like b_tst3.tst3_cd)
define l_count      integer;
define l_str        char(99);

    set debug file to "spltrace.tst" with append;
    let l_count = 0;
    select count(*) into l_count from b_tst3 where tst3_cd = a_tst3;
    let l_str = "- vl_tst3(" || a_tst3 || ") -" || l_count ||"-";
    trace l_str;
    if ( l_count = 0 ) then
        raise exception -746, 0 ,"Invalid Currency Code";
    end if;
end procedure;

-----------------------------------------------------------------------
-- On Update call procedures for validation country and service area --
-----------------------------------------------------------------------
create trigger tu_b_tst2 update on b_tst2
    referencing new as new old as old
    for each row
     (execute procedure init_vl())
    ,(execute procedure vl_tst1(new.tst1_cd))
    ,(execute procedure vl_tst3(new.tst3_cd))
;

---------------------------
-- Insert nintial values --
---------------------------
insert into b_tst1 values ("US","United Stes of America");
insert into b_tst3 values ("USD","US Dollar");
insert into b_tst2 values ("SFO","San Francisco","US","USD");
insert into b_tst2 values ("JFK","New York","US","USD");

