{
	@(#)spig.4gl	7.1 90/08/23
	@(#)Built by: FGLBLD Version 6.08 (01/12/1989)
	@(#)Global definitions for SPI on Spi
}

DATABASE FGLBLD

GLOBALS

	DEFINE
		wr_spi	RECORD LIKE Spi.*, { Working record }
		nr_spi	RECORD LIKE Spi.*, { Null record }
		cp_spi	RECORD LIKE Spi.*, { Previous record }
		pr_spi	RECORD LIKE Spi.*, { Previous contents of fields }
		dr_spi	RECORD LIKE Spi.*, { Default values for table }
		fc_spi	RECORD	{ Field control information }
					curr_field	INTEGER,	{ Current field number  }
					prev_field	INTEGER,	{ Previous field number }
					min_field	INTEGER,	{ Minimum field number  }
					max_field	INTEGER		{ Maximum field number  }
				END RECORD,
		ct_spi	RECORD
					op_mode		CHAR(1),	{ 'I' => input/update, else 'D' }
					n_ioforms	INTEGER,	{ Number of forms used in input }
					list_number	INTEGER,	{ List number }
					active_set	INTEGER,	{ Number of rows in active set }
					active_row	INTEGER,	{ Current row in active set }
					direction	INTEGER,	{ Moving forwards/backwards }
					query_done	SMALLINT	{ General query constructed? }
				END RECORD,
		io_spi	RECORD
					io_nforms	INTEGER,
					io_currform	INTEGER,
					io_nextform	INTEGER,
					io_inbound	SMALLINT,
					io_jumpto	SMALLINT,
					io_init		SMALLINT,
					io_fldnumlo	ARRAY[3] OF INTEGER,
					io_fldnumhi	ARRAY[3] OF INTEGER
				END RECORD

	DEFINE	{ I/O records }
		i1_spi	RECORD
					Tabname		LIKE Spi.Tabname,
					Pkcol		LIKE Spi.Pkcol,
					Menuname	LIKE Spi.Menuname,
					Basename	LIKE Spi.Basename
				END RECORD,
		i2_spi	RECORD
					Opt_ins		LIKE Spi.Opt_ins,
					Afterfield	LIKE Spi.Afterfield,
					Beforefield	LIKE Spi.Beforefield,
					Controlb	LIKE Spi.Controlb,
					Controlp	LIKE Spi.Controlp
				END RECORD,
		i3_spi	RECORD
					Opt_del		LIKE Spi.Opt_del,
					Opt_upd		LIKE Spi.Opt_upd,
					Opt_rep		LIKE Spi.Opt_rep,
					Opt_sh		LIKE Spi.Opt_sh
				END RECORD

END GLOBALS
