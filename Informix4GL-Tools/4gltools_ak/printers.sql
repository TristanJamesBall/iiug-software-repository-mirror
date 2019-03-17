create table printers (
	pr_id serial,
	pr_name char(30),
	pr_desc char(30)
);
create unique index i_printers on printers( pr_id );
create index i2_printers on printers( pr_name );
