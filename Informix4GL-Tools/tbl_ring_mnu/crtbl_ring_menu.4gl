create table mnms_tabl
  (
    mnms_mncd char(6) not null,
    mnms_synm char(30) not null,
    mnms_mnnm char(40) not null
  );
create unique cluster index mnms_idx1 on mnms_tabl(mnms_mncd);

create table mndt_tabl
  (
    mndt_mncd char(6) not null,
    mndt_numb smallint not null,
    mndt_type char(1) not null,
    mndt_text char(34) not null,
    mndt_path char(34) not null
  );

create unique cluster index mndt_idx1 on mndt_tabl (mndt_mncd,mndt_numb);

