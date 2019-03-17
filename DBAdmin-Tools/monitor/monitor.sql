grant dba to "informix";
grant connect to "public";

{ TABLE "informix".dbshist row size = 183 number of columns = 9 index size = 81 }
create table "informix".dbshist 
  (
    rec_no serial not null ,
    log_date date not null ,
    log_time datetime hour to minute,
    server_name char(18) not null ,
    dbs_name char(18) not null ,
    chunk_num smallint,
    chunk_name char(126),
    pg_used integer,
    pg_alloc integer
  ) extent size 1000 next size 100 lock mode page;
revoke all on "informix".dbshist from "public";

create unique index "informix".dbshist_ix0 on "informix".dbshist 
    (rec_no);
create unique index "informix".dbshist_ix1 on "informix".dbshist 
    (log_date,server_name,dbs_name,chunk_num);
alter table "informix".dbshist add constraint primary key (rec_no) 
    constraint "informix".dbshist_pk  ;

{ TABLE "informix".svrhist row size = 69 number of columns = 14 index size = 55 }
create table "informix".svrhist 
  (
    rec_no serial not null ,
    log_date date not null ,
    log_time datetime hour to minute,
    server_name char(18) not null ,
    over_locks integer,
    fg_writes integer,
    lru_writes integer,
    chunk_writes integer,
    buff_waits integer,
    seq_scans integer,
    ix_ra integer,
    ixda_ra integer,
    da_ra integer,
    rapg_used integer
  ) extent size 32 next size 32 lock mode page;
revoke all on "informix".svrhist from "public";

create unique index "informix".svrhist_ix0 on "informix".svrhist 
    (rec_no);
create unique index "informix".svrhist_ix1 on "informix".svrhist 
    (server_name,log_date,log_time);
alter table "informix".svrhist add constraint primary key (rec_no) 
    constraint "informix".svrhist_pk  ;

{ TABLE "informix".tabhist row size = 117 number of columns = 14 index size = 72 
              }
create table "informix".tabhist 
  (
    rec_no serial not null ,
    log_date date not null ,
    log_time datetime hour to minute,
    server_name char(18) not null ,
    db_name char(18) not null ,
    dbspace_name char(18),
    table_name char(18) not null ,
    index_name char(18),
    type char(1),
    frag char(1),
    entries integer,
    extents smallint,
    pg_used integer,
    pg_alloc integer
  ) extent size 2000 next size 200 lock mode page;
revoke all on "informix".tabhist from "public";

create unique index "informix".tabhist_ix0 on "informix".tabhist 
    (rec_no);
create index "informix".tabhist_ix1 on "informix".tabhist (table_name,
    index_name);
alter table "informix".tabhist add constraint primary key (rec_no) 
    constraint "informix".tabhist_pk  ;

{ TABLE "informix".tabsumm row size = 109 number of columns = 11 index size = 132 
              }
create table "informix".tabsumm 
  (
    rec_no serial not null ,
    summary_period datetime year to month,
    server_name char(18),
    db_name char(18),
    table_name char(18),
    index_name char(18),
    summary_records smallint,
    avg_entries decimal(13,2),
    avg_extents decimal(7,2),
    avg_pg_used decimal(11,2),
    avg_pg_alloc decimal(11,2)
  ) extent size 32 next size 32 lock mode page;
revoke all on "informix".tabsumm from "public";

create unique index "informix".tabsumm_ix0 on "informix".tabsumm 
    (rec_no);
create unique index "informix".tabsumm_ix1 on "informix".tabsumm 
    (summary_period,server_name,db_name,table_name,index_name);
    
alter table "informix".tabsumm add constraint primary key (rec_no) 
    constraint "informix".tabsumm_pk  ;

{ TABLE "informix".syshist row size = 53 number of columns = 11 index size = 48 }
create table "informix".syshist 
  (
    rec_no serial not null ,
    log_date date not null ,
    log_time datetime hour to minute,
    host_name char(16) not null ,
    usr_cpu decimal(4,1),
    sys_cpu decimal(4,1),
    idle_cpu decimal(4,1),
    wait_cpu decimal(4,1),
    active_virtual_mem integer,
    free_phys_mem integer,
    runq smallint
  ) extent size 200 next size 200 lock mode page;
revoke all on "informix".syshist from "public";

create unique index "informix".syshist_ix0 on "informix".syshist 
    (rec_no);
create index "informix".syshist_ix1 on "informix".syshist (log_date,
    host_name);
alter table "informix".syshist add constraint primary key (rec_no) 
    constraint "informix".syshist_pk  ;

{ TABLE "informix".profhist row size = 131 number of columns = 19 index size = 12 
              }
create table "informix".profhist 
  (
    rec_no serial not null constraint "informix".n106_28,
    log_date date not null constraint "informix".n106_29,
    log_time datetime hour to minute,
    server_name char(18) not null constraint "informix".n106_30,
    db_name char(18) not null constraint "informix".n106_31,
    dbspace_name char(18) not null constraint "informix".n106_32,
    table_name char(18) not null constraint "informix".n106_33,
    lock_requests integer,
    lock_waits integer,
    lock_timeouts integer,
    isam_reads integer,
    isam_writes integer,
    isam_rewrites integer,
    isam_deletes integer,
    buffer_reads integer,
    buffer_writes integer,
    page_reads integer,
    page_writes integer,
    seq_scans integer
  ) extent size 200 next size 200 lock mode page;
revoke all on "informix".profhist from "public";

create unique index "informix".profhist_ix0 on "informix".profhist 
    (rec_no);
alter table "informix".profhist add constraint primary key (rec_no) 
    constraint "informix".profhist_pk  ;

grant select on "informix".dbshist to "public" as "informix";
grant select on "informix".svrhist to "public" as "informix";
grant select on "informix".tabhist to "public" as "informix";
grant select on "informix".tabsumm to "public" as "informix";
grant select on "informix".syshist to "public" as "informix";
grant select on "informix".profhist to "public" as "informix";
