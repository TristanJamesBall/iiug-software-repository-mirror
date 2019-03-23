static char rcs_header[] = "$Header: /home/eherber/Source/Esql.Local/Cmp_Row/RCS/cmp_row.ec,v 1.4 2002/01/24 22:55:44 eherber Exp $";
static char revision[] = "$Revision: 1.4 $";

/*
==============================================================================

********************************************************************************
COPYRIGHT NOTICE                                            
********************************************************************************
cmp_row - http://www.herber-consulting.de
Copyright 2002 IT-Consulting Herber  All Rights Reserved.  

cmp_row may be used and modified free of charge by anyone so long as
this copyright notice remain intact.  By using this
code you agree to indemnify IT-Consulting Herber from any liability that
might arise from it's use. 

Selling the code for this program without prior written consent is 
expressly forbidden.  In other words, please ask first before you try and
make money off of my program.

Obtain permission before redistributing this software over the Internet or 
in any other medium.  In all cases copyright and header must remain intact.

********************************************************************************

$Header: /home/eherber/Source/Esql.Local/Cmp_Row/RCS/cmp_row.ec,v 1.4 2002/01/24 22:55:44 eherber Exp $

$Revision: 1.4 $

$Author: eherber $

$Date: 2002/01/24 22:55:44 $

$Log: cmp_row.ec,v $
Revision 1.4  2002/01/24 22:55:44  eherber
1) Copyright added

Revision 1.3  2000/09/06 12:58:10  eherber
1) revision-variable added to show the program-revision in
   function print_usage()

Revision 1.2  2000/09/06 12:32:37  eherber
1) Exit with appropriate returncodes (RET_OK/RET_ERR/RET_DIFF)

Revision 1.1  1998/12/18 16:11:09  eherber
Initial revision



Purpose:  compare rows between different databaseservers/databases/tables
          to check consistency in an ER-environment


==============================================================================
*/

/*
================================================================================
PROGRAM DESCRIPTION
================================================================================

Usage...: cmp_row -s db@db_srv:tab -t db@db_srv:tab 
						[-k|-w #sec] 
						[ -S "SQL-Select-Source" -T "SQL-Select-Target" ] 
                    -s    source table
                    -t    target table
                    -k    lock source/target-table during check (shared lock)
						  -w    max. number of seconds to wait for a lock
                    -S    SQL-Source-Select for restricting the rows/columns 
					           that will be compared 
                    -T    SQL-Target-Select for restricting the columns 
					           that will be compared 

Examples: cmp_row -s stores7@dbsrv_1:state -t stores7@dbsrv_2:state 
          -> compare all rows and all columns from table "state"

          cmp_row -s stores7@dbsrv_1:state -t stores7@dbsrv_2:state \
					   -S "select * from state where code like 'C%'" \
						-T "select * from state"
			 -> compare only the rows from table "state" which meet the where-clause

          cmp_row -s stores7@dbsrv_1:state -t stores7@dbsrv_2:state \
					   -S "select sname from state" \
					   -T "select sname from state"
			 -> compare all rows but only the column "sname" from table "state"

          cmp_row -s stores7@dbsrv_1:state -t my_stores@dbsrv_2:my_state \
					   -S "select sname from state" \
						-T "select my_sname from my_state"
			 -> compare column "sname" from table "state" to column 
				 "my_sname" from table "my_state"

*/

/* -------------------------------------------------------------------------- */

EXEC SQL include "cmp_row.h";

/* -------------------------------------------------------------------------- */
int main( int argc, char **argv )
{
	int c;                        /* for processing getopt */
	int   rc=0;                   /* returncode */
	short s_flag=FALSE;           /* source table */
	short t_flag=FALSE;           /* target table */
	short k_flag=FALSE;           /* lock table flag */
	short S_flag=FALSE;           /* SQL-Select-Statement flag */
	short T_flag=FALSE;           /* SQL-Select-Statement flag */
	short w_flag=FALSE;           /* lock wait flag */
	short opt_flag=FALSE;         /* no options flag */
	short err_flag=FALSE;
	char help_var[100];
	extern int optind, optopt, opterr;
	extern char *optarg;

	/*
		read environment variables
	*/
	read_env();

	/* set size of fetch buffer to 30K */
	FetBufSize = 30720;

	/* setting signal handlers */
	signal(SIGINT, my_sighandler);
	signal(SIGTERM, my_sighandler);

	strcpy(progname, argv[0]);

	/* set function pointer to cleanup function */
	pf = clean_up;

	/* 
		parse the command options 
		Usage: see function "print_usage()"
	*/

	while ((c = getopt(argc, argv, "s:t:S:T:w:k")) != -1)
	{
		switch (c)
		{
			case 's':  /* -s source_table */
				if (optarg[0] != '-')  
				{
					strcpy(help_var, optarg);
					if ((strchr(help_var, '@') == NULL) || (strchr(help_var, ':') == NULL))
						print_usage(progname);
					else
					{
						/* 
							store info in s_mt.tabn_source 
						*/
						store_info(&s_cmp, help_var, 'S');  
						print_debug(3, msg);
					}
					s_flag=TRUE;
				}
				else
					err_flag=TRUE;
				break;
			case 't':  /* -t target_table */
				if (optarg[0] != '-')  
				{
					strcpy(help_var, optarg);
					if ((strchr(help_var, '@') == NULL) || (strchr(help_var, ':') == NULL))
						print_usage(progname);
					else
					{
						/* 
							store info in s_mt.tabn_target 
						*/
						store_info(&s_cmp, help_var, 'T');  
					}
					t_flag=TRUE;
				}
				else
					err_flag=TRUE;
				break;
			case 'k':  /* -k flag */
				s_cmp.lock_table=TRUE;
				k_flag=TRUE;
				break;
			case 'w':  /* -w lock_wait */
				if (optarg[0] != '-')  
				{
					if (!(s_cmp.lock_wait = atoi(optarg)))
						print_usage(progname);
					w_flag=TRUE;
				}
				else
					err_flag=TRUE;
				break;
			case 'S':  /* -S flag */
				if (optarg[0] != '-')
				{
					S_flag=TRUE;
					sprintf(msg, "getopt(): optarg: %s", optarg);
					print_debug(3, msg);
					s_cmp.sel_source = (char *) malloc(strlen(optarg)+1);
					if (s_cmp.sel_source == (char *) NULL)
						exit_program("malloc in main() failed");
					strcpy(s_cmp.sel_source, optarg);
				}
				else
					err_flag=TRUE;
				break;
			case 'T':  /* -T flag */
				if (optarg[0] != '-')
				{
					T_flag=TRUE;
					sprintf(msg, "getopt(): optarg: %s", optarg);
					print_debug(3, msg);
					s_cmp.sel_target = (char *) malloc(strlen(optarg)+1);
					if (s_cmp.sel_target == (char *) NULL)
						exit_program("malloc in main() failed");
					strcpy(s_cmp.sel_target, optarg);
				}
				else
					err_flag=TRUE;
				break;
			default:
				err_flag=TRUE;
				break;
		}
		opt_flag=TRUE;
	}

	/*
		check for errors during "getopt()"
		make sure that "-s" and "-t" flag is given
	*/
	if ((err_flag) || (!s_flag) || (!t_flag) || (!opt_flag))
		print_usage(progname);

	/*	
		if Source-Select is there, Target-Select must
		also be there and the other way
	*/
	if ((S_flag) && (!T_flag))
		print_usage(progname);
	if ((!S_flag) && (T_flag))
		print_usage(progname);

	/*
		select all rows from source-table if no "-S" flag is given
	*/
	if (!S_flag)
	{
		sprintf(sqlstmt, "select * from %s", s_cmp.tabn_source);
		s_cmp.sel_source = (char *) malloc(strlen(sqlstmt)+1);
		if (s_cmp.sel_source == (char *) NULL)
			exit_program("malloc in main() failed");
		strcpy(s_cmp.sel_source, sqlstmt);
	}

	/*
		select all rows from target-table if no "-T" flag is given
	*/
	if (!T_flag)
	{
		sprintf(sqlstmt, "select * from %s", s_cmp.tabn_target);
		s_cmp.sel_target = (char *) malloc(strlen(sqlstmt)+1);
		if (s_cmp.sel_target == (char *) NULL)
			exit_program("malloc in main() failed");
		strcpy(s_cmp.sel_target, sqlstmt);
	}

	/*
		DEBUG info
	*/
	print_debug(1, "");
	sprintf(msg, "s_cmp.db_source...: %s", s_cmp.db_source);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.dbsrv_source: %s", s_cmp.dbsrv_source);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.tabn_source.: %s", s_cmp.tabn_source);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.db_target...: %s", s_cmp.db_target);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.dbsrv_target: %s", s_cmp.dbsrv_target);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.tabn_target.: %s", s_cmp.tabn_target);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.all_rows....: %d", s_cmp.all_rows);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.lock_table..: %d", s_cmp.lock_table);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.lock_wait...: %d", s_cmp.lock_wait);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.sel_source..: %s", s_cmp.sel_source);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.sel_target..: %s", s_cmp.sel_target);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.isol_level..: %s", s_cmp.isol_level);
	print_debug(0, msg);
	sprintf(msg, "s_cmp.explain_on..: %d", s_cmp.explain_on);
	print_debug(0, msg);
	print_debug(2, "");

	/*
		check if tablename named after "-s" and "-t" is equal
		to the tablename in the SQL-Select after "-S" and "-T"
	*/
	check_table_and_sql('S', s_cmp.tabn_source, s_cmp.sel_source);
	check_table_and_sql('T', s_cmp.tabn_target, s_cmp.sel_target);

	/*
		connect to the databaseservers
	*/
	connect_db(s_cmp.dbsrv_target, "conn_target", s_cmp.db_target);
	connect_db(s_cmp.dbsrv_source, "conn_source", s_cmp.db_source);

	/*
		compare rows between these tables
	*/
	rc = compare_rows(&s_cmp);

	print_debug(3, "main(), Before disconnect...");
	EXEC SQL disconnect all;
	dberror("disconnect all");
	print_debug(3, "main(), After disconnect...");

	print_info("disconnect all");

	exit(rc);


}

/* -------------------------------------------------------------------------- */

/*
	check if tablename named after "-s" and "-t" is equal
	to the tablename in the SQL-Select after "-S" and "-T"
*/
static void check_table_and_sql(char src_or_tar, char *tablename, char *sql)
{
	int j=0;
	char *pc;

	/*
		check if tablename is included in sql-statement
	*/
	if (strstr(sql, tablename) == (char *) NULL)
	{
		sprintf(msg, "Tablename [%s] is not present in SQL: [%s]",
						 tablename, sql);
		exit_program(msg);
	}

	/*
		make sure that the select on the target table (-T "...")
		does not contain a where-clause
	*/
	if (src_or_tar == 'T')
	{
		strcpy(sqlstmt, sql);
		rdownshift(sqlstmt);
		if ((pc = strstr(sqlstmt, "where")) != (char *) NULL)
		{
			/* 
				skip behind "where", if the next character is a space
				than this is a real where-clause otherwise it's maybe
				only an columnname like "where_column" an that's ok
			*/
			pc += 5;  
			if (*pc == ' ')
			{
				sprintf(msg, "Where-Clause in Target-Select (-T \"...\") NOT allowed !");
				exit_program(msg);
			}
		}
	}

}

/* -------------------------------------------------------------------------- */

/*
	compare the rows between source- and target-table
*/
static int compare_rows(p_cmp)
	EXEC SQL begin declare section;
		parameter struct cmp_s *p_cmp;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		int my_temp=0;
		int j=0;
	EXEC SQL end declare section;

	int i=0;
	int k=0;
	int prim_src_cols=0;
	int prim_tar_cols=0;
	int v_count=0;
	int v_pack=0;
	int diff_found=FALSE;
	int my_SQLCODE=0;
	int rc=0;

	print_debug(1, "BEGIN: compare_rows()");

	/* 
		get total number of columns in source-table
	*/
	p_cmp->max_col = get_num_of_col(p_cmp->tabn_source);

	/*
		prepare/describe source- and target-select
	*/
	cols_src = prep_descr_source(p_cmp);
	cols_tar = prep_descr_target(p_cmp);

	/*
		check if number of columns in the source- and
		target-select are equal
	*/
	if (cols_src != cols_tar)
	{
		sprintf(msg, "# of columns is not equal -> Source-Select: [%d] | "
						 "Target-Select: [%d]", 
						 cols_src, cols_tar);
		exit_program(msg);
	}

	/*
		get the primary key of the target-/source-table
	*/
	connect_switch("conn_target");
	get_prim_key(p_cmp->tabn_target, s_prim_tar, &prim_tar_cols);
	connect_switch("conn_source");
	get_prim_key(p_cmp->tabn_source, s_prim_src, &prim_src_cols);

	/*
		check if primary key consists of the same datatypes
		in source- and target-table
	*/
	check_prim_key(s_prim_src, s_prim_tar, &prim_src_cols, &prim_tar_cols);

	/*
		check if the described columns in the source-/target-select
		consist of the same datatypes
	*/
	check_datatypes("d_sel_src", "d_sel_tar", &prim_src_cols, &cols_src);

	/*
		declar cursor for source-select
		open cursor 
	*/
	EXEC SQL declare c_sel_src cursor for p_sel_src;
	dberror("declare c_sel_src");
	EXEC SQL open c_sel_src;
	dberror("open c_sel_src");

	/*
		generate target-select for single-row-access
	*/
	gen_tar_sel(p_cmp, s_prim_src, s_prim_tar, &prim_tar_cols);

	/*
		check for blobdata
	*/
	check_for_blob("d_sel_src", arr_col_src, &cols_src);
	check_for_blob("d_sel_tar", arr_col_tar, &cols_src);

	/*
		open TX's and
		lock source-/target-table if "-k" flag was given
	*/
	if (p_cmp->lock_table)
		lock_tables();

	show_header();

	/*
	fprintf(stdout, "%-18s  |  %-25s   |  %-25s\n",
						 "Row:Columnname", "Source-Value", "Target-Value");
	fprintf(stdout, "----------------------------------------"
						 "--------------------------------------\n");
	fflush(stdout);
	*/

	/*
		fetch thru the result set
	*/
	for (v_count=0;;v_count++, v_pack++)
	{

		/*
			get next row from source table
		*/
		EXEC SQL fetch c_sel_src using sql descriptor 'd_sel_src';
		dberror("fetch c_sel");

		if (SQLCODE == SQLNOTFOUND)
			break;

		/*
			determine position of prim-key-cols in select
		*/
		for (j=0; j < prim_src_cols; j++)
		{

			my_temp = s_prim_tar[j].pos_in_select;
			EXEC SQL get descriptor 'd_sel_src' VALUE :my_temp
				:s_prim_tar[j].data = DATA;

			/*
			sprintf(msg, "Column [%-18s][%d], Data [%s] ",
							 s_prim_tar[j].colname, s_prim_tar[j].length,
							 s_prim_tar[j].data);
			print_debug(0, msg);
			*/

			/*
				set descriptor values for accessing the single target row
			*/
			my_temp = j+1;
			EXEC SQL set descriptor 'd_single_row' VALUE :my_temp
				LENGTH = :s_prim_tar[j].length,
				TYPE   = :s_prim_tar[j].type,
				DATA   = :s_prim_tar[j].data;
			dberror("set descriptor 'd_single_row'");


		}

		/*
			get single row from target table
		*/
		connect_switch("conn_target");
		EXEC SQL execute p_single_row into sql descriptor 'd_sel_tar'
			using sql descriptor 'd_single_row';
		dberror("execute p_single_row");
		my_SQLCODE = SQLCODE;
		connect_switch("conn_source");

		/*
			print error if target-row does not exist
		*/
		if (my_SQLCODE == SQLNOTFOUND)
		{
			show_prim_key(&prim_src_cols);
			show_diff_col(-1);
			rc=RET_DIFF;
			continue;
		}

		/*
			get every column value from source/target 
			and compare them
		*/
		for (j=0; j < cols_src; j++)
		{

			my_temp = j+1;
			sprintf(msg, "get descriptor 'd_sel_src' VALUE %d", my_temp);
			EXEC SQL get descriptor 'd_sel_src' VALUE :my_temp
				:arr_col_src[j].data      = DATA,
				:arr_col_src[j].indicator = INDICATOR;
			dberror(msg);

			if (arr_col_src[j].indicator == -1)
				strcpy(arr_col_src[j].data, "NULL");

			sprintf(msg, "get descriptor 'd_sel_tar' VALUE %d", my_temp);
			EXEC SQL get descriptor 'd_sel_tar' VALUE :my_temp
				:arr_col_tar[j].data      = DATA,
				:arr_col_tar[j].indicator = INDICATOR;
			dberror(msg);

			if (arr_col_tar[j].indicator == -1)
				strcpy(arr_col_tar[j].data, "NULL");

			if (debug_on)
			{
				fprintf(stdout, "%04d:%-13.13s  |  %-25.25s   |  %-25.25s\n",
									 (v_count+1),
							       arr_col_src[j].name, 
									 arr_col_src[j].data,
									 arr_col_tar[j].data);
				fflush(stdout);
			}

			/*
				continue with next row if the source/target row is equal
			*/
			/*
			if (memcmp(arr_col_src[j].data, arr_col_tar[j].data, arr_col_src[j].length) == 0)
			*/
			if (strcmp(arr_col_src[j].data, arr_col_tar[j].data) == STRCMP_OK)
				continue;

			/*
				print primary key values of source/target row
			*/
			if (!diff_found)
			{
				show_prim_key(&prim_src_cols);
				diff_found = TRUE;
			}

			/*
				print out differences between source/target row
			*/
			show_diff_col(j);

		}

		/*
			print only a blank line if a difference 
			has been found before
		*/
		if (diff_found)
		{
			fprintf(stdout, "\n");
			diff_found = FALSE;
			rc=RET_DIFF;
		}

		/*
			show the number of rows already checked
		*/
		if (v_pack >= MAX_PACK)
		{
			sprintf(msg, "[%d] rows checked so far...", v_count);
			print_info(msg);
			v_pack=0;
		}

	}

	sprintf(msg, "[%d] rows checked, READY !!", v_count);
	print_info(msg);

	/*
		close an free cursor
	*/
	EXEC SQL close c_sel_src;
	dberror("close c_sel_src");

	EXEC SQL free c_sel_src;
	dberror("free c_sel_src");

	/*
		close open TX's if tables has been locked
	*/
	if (p_cmp->lock_table)
	{
		EXEC SQL commit work;
		dberror("commit work");

		connect_switch("conn_target");
		EXEC SQL commit work;
		dberror("commit work");
		connect_switch("conn_source");
	}

	print_debug(2, "END: compare_rows()");

	return(rc);

}

/* -------------------------------------------------------------------------- */

static void show_diff_col(int j)
{

	if (j == -1)
	{
		fprintf(stdout, "WARNING: This row does not exist in the target table\n");
		return;
	}

	fprintf(stdout, "S-Row[%-18s]: %s\n", arr_col_src[j].name, arr_col_src[j].data);
	fprintf(stdout, "T-Row[%-18s]: %s\n", arr_col_tar[j].name, arr_col_tar[j].data);

}

/* -------------------------------------------------------------------------- */

static void show_prim_key(int *p_prim_cols)
{
	int k=0;

	fprintf(stdout, "\n");

	for (k=0; k < *p_prim_cols; k++)
	{
		fprintf(stdout, "PK(%1d)[%-18s][%-10s]: %s\n", 
							 k, 
							 s_prim_tar[k].colname, 
							 show_type(s_prim_tar[k].type),
							 s_prim_tar[k].data);
	}

}

/* -------------------------------------------------------------------------- */

/*
	print report header
*/
static void show_header(void)
{


	fprintf(stdout, "\n\n==============================================="
						 "=================================\n");
	fprintf(stdout, "%-20s:  [%s@%s:%s]\n", 
						 "Source Table",
						 s_cmp.db_source, 
						 s_cmp.dbsrv_source, 
						 s_cmp.tabn_source);

	fprintf(stdout, "%-20s:  [%s@%s:%s]\n", 
						 "Target Table",
						 s_cmp.db_target, 
						 s_cmp.dbsrv_target, 
						 s_cmp.tabn_target);

	if (s_cmp.lock_table)
		fprintf(stdout, "%-20s:  [Yes]\n", "Lock Table");
	else
		fprintf(stdout, "%-20s:  [No]\n", "Lock Table");

	fprintf(stdout, "%-20s:  [%d]\n", "Wait for Lock (sec)", s_cmp.lock_wait);

	fprintf(stdout, "%-20s:  [%s]\n", "Isolation Level", s_cmp.isol_level);

	if (s_cmp.explain_on)
		fprintf(stdout, "%-20s:  [Yes]\n", "Explain On");
	else
		fprintf(stdout, "%-20s:  [No]\n", "Explain On");

	fprintf(stdout, "%-20s:  [%s]\n", "Source Select", s_cmp.sel_source);
	fprintf(stdout, "%-20s:  [%s]\n", "Target Select", s_cmp.sel_target);

	fprintf(stdout, "\nPK(#) -> Primary Key Column\n");
	fprintf(stdout, "S-Row -> Source Row\n");
	fprintf(stdout, "T-Row -> Target Row\n");
	fprintf(stdout, "==============================================="
						 "=================================\n\n");

}

/* -------------------------------------------------------------------------- */

/*
	generate target-select for single-row-access
*/
static void gen_tar_sel(p_cmp, p_prim_src, p_prim_tar, prim_key_cols)
	EXEC SQL begin declare section;
		parameter struct cmp_s *p_cmp;             
		parameter struct prim_key_s *p_prim_src;  
		parameter struct prim_key_s *p_prim_tar; 
		parameter int *prim_key_cols;           
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		int j=0;
		int desc_count=0;
		int my_type=0;
		int my_length=0;
		string my_name[MAX_LEN+1];
	   string prim_key_sel[MAX_STRING];    
	   string h_prim_key_sel[MAX_STRING];    
	EXEC SQL end declare section;
	struct prim_key_s *h_prim_key_src;
	struct prim_key_s *h_prim_key_tar;

	print_debug(1, "BEGIN Function gen_tar_sel()");

	/*
		save pointer locations
	*/
	h_prim_key_src = p_prim_src;
	h_prim_key_tar = p_prim_tar;

	/*
		copy target-select to sqlstmt
		and add where-keyword
		save string
	*/
	strcpy(sqlstmt, p_cmp->sel_target);
	strcat(sqlstmt, " where");
	strcpy(hsqlstmt, sqlstmt);

	/*
		construct sql-stmt fro selecting primary-key columns
		this can be used to determine the datatypes of the primary-key
	*/
	strcpy(prim_key_sel, "select");
	strcpy(h_prim_key_sel, prim_key_sel);

	sprintf(msg, "gen_tar_sel(), *prim_key_cols: %d", *prim_key_cols);
	print_debug(0, msg);


	/*
		enhance where-clause for every column
		of the primary key 
		-> (int *) prim_key_cols holds the number of columns 
					  the primary key is built on
	*/ 
	for (j=0; j < *prim_key_cols; j++, p_prim_src++, p_prim_tar++)
	{

		/*
			and-keyword is only allowed for the second, third... column
		*/
		if (j > 0)
		{
			strcat(sqlstmt, " and");
			strcpy(hsqlstmt, sqlstmt);
			strcat(prim_key_sel, ",");
			strcpy(h_prim_key_sel, prim_key_sel);
		}

		/*
			enhance where-clause of sql-statement for every
			column of the primary-key
		*/
		sprintf(sqlstmt, "%s %s = ?", hsqlstmt, p_prim_tar->colname);
		strcpy(hsqlstmt, sqlstmt);

		/*
			enhance select-list for every column 
			of the primary-key
		*/
		sprintf(prim_key_sel, "%s %s", h_prim_key_sel, p_prim_tar->colname);
		strcpy(h_prim_key_sel, prim_key_sel);

		print_debug(0, sqlstmt);
		print_debug(0, prim_key_sel);

	}

	/*
		add from-clause to primary-key-select
	*/
	sprintf(prim_key_sel, "%s from %s", h_prim_key_sel, p_cmp->tabn_source);
	sprintf(msg, "gen_tar_sel(), prim_key_sel: %s", prim_key_sel);
	print_debug(0, msg);

	/*
		prepare select of primary-key-columns
	*/
	EXEC SQL prepare prep_prim_key from :prim_key_sel;
	dberror(prim_key_sel);

	/*
		allocate descriptor for select of primary-key-columns
	*/
	EXEC SQL allocate descriptor 'd_prim_key' with max :*prim_key_cols;
	dberror("allocate descriptor 'd_prim_key'");

	/*
		describe select of primary-key-columns
	*/
	EXEC SQL describe prep_prim_key using sql descriptor 'd_prim_key';
	dberror("describe prep_prim_key using sql descriptor 'd_prim_key'");

	/*
		prepare target-select for single-row-access
	*/
	sprintf(msg, "gen_tar_sel(), sqlstmt (p_single_row): %s", sqlstmt);
	print_debug(0, msg);
	connect_switch("conn_target");
	EXEC SQL prepare p_single_row from :sqlstmt;
	dberror(sqlstmt);
	connect_switch("conn_source");

	/*
		allocate descriptor for where-clause
	*/
	EXEC SQL allocate descriptor 'd_single_row' with max :*prim_key_cols;
	dberror("allocate descriptor 'd_single_row'");

	/*
		set descriptor count-field
	*/
	sprintf(msg, "set descriptor 'd_single_row' COUNT = %d", *prim_key_cols);
	EXEC SQL set descriptor 'd_single_row' 
		COUNT = :*prim_key_cols;
	dberror(msg);

	/*
		set individual descriptor fields
	*/
	p_prim_tar = h_prim_key_tar;  /* reset pointer to first entry in struct-array */
	/*
	for (j=1; j <= *prim_key_cols; j++, p_prim_tar++)
	{
		EXEC SQL set descriptor 'd_single_row' VALUE :j
			TYPE   = 0,
			LENGTH = :p_prim_tar->length,
			DATA   = :p_prim_tar->data;
		dberror("set descriptor 'd_single_row'");

		sprintf(msg, "gen_tar_sel(), p_prim_tar->type: %d | p_prim_tar->length: %d | "
						 "p_prim_tar->data: %s",
						 p_prim_tar->type, p_prim_tar->length, p_prim_tar->data);
		print_debug(0, msg);


	}
	*/

	print_debug(2, "END Function gen_tar_sel()");

}

/* -------------------------------------------------------------------------- */

/*
	check if primary key consists of the same datatypes
	in source- and target-table
*/
static void check_prim_key
	(
		struct prim_key_s *p_prim_src,   /* pointer to prim-key struct source-table */
		struct prim_key_s *p_prim_tar,   /* pointer to prim-key struct target-table */
		int *prim_key_cols_src,          /* num of columns in prim-key source */
		int *prim_key_cols_tar           /* num of columns in prim-key tar */
	)
{
	int j=0;
	int max_cols=0;

	/*
		determine max number of columns in primary key
	*/
	if (*prim_key_cols_src > *prim_key_cols_tar)
		max_cols = *prim_key_cols_src;
	else
		max_cols = *prim_key_cols_tar;

	/*
		compare the datatypes of the primary key
		of the source-table to the target-table
	*/
	for (j=0; j < max_cols; j++, p_prim_src++, p_prim_tar++)
	{

		if (
				(p_prim_src->coltype != p_prim_tar->coltype) ||
				(p_prim_src->collength != p_prim_tar->collength) 
			)
		{

			if (*prim_key_cols_src < max_cols)
			{
				strcpy(p_prim_src->colname, "MISSING");
				p_prim_src->coltype = -1;
			}

			if (*prim_key_cols_tar < max_cols)
			{
				strcpy(p_prim_tar->colname, "MISSING");
				p_prim_tar->coltype = -1;
			}

			sprintf(msg, "Source -> Table.Column: [%s.%s]  Coltype [%d] Collength [%d]",
							 s_cmp.tabn_source, p_prim_src->colname, p_prim_src->coltype, 
							 p_prim_src->collength);
			print_info(msg);

			sprintf(msg, "Target -> Table.Column: [%s.%s]  Coltype [%d] Collength [%d]",
							 s_cmp.tabn_target, p_prim_tar->colname, p_prim_tar->coltype, 
							 p_prim_tar->collength);
			print_info(msg);
							
			strcpy(msg, "Datatypes in the Primary Key are not equal");
			exit_program(msg);

		}
	}

}

/* -------------------------------------------------------------------------- */

/*
	get the columns that built the primary key
*/
static void get_prim_key(p_tabname, p_prim_key, prim_key_cols)
	EXEC SQL begin declare section;
		parameter char *p_tabname;
		parameter struct prim_key_s *p_prim_key;
	EXEC SQL end declare section;
	int *prim_key_cols;
{
	EXEC SQL begin declare section;
		int j=0;
	EXEC SQL end declare section;

	/*
		construct SQL-statement
	*/
	sprintf(sqlstmt, "select si.* "
						  "from  systables st, sysconstraints sc, sysindexes si "
						  "where st.tabid   = sc.tabid "
						  "and   sc.idxname = si.idxname "
						  "and   sc.constrtype = 'P' "
						  "and   st.tabname = \"%s\"", p_tabname);

	/* 
		prepare SQL-statement
	*/
	EXEC SQL prepare p_prim_key from :sqlstmt;
	dberror(sqlstmt);

	/*
		get primary-key-index
	*/
	EXEC SQL execute p_prim_key 
		into :s_si.idxname, :s_si.owner, :s_si.tabid, :s_si.idxtype, 
			  :s_si.clustered,
			  :s_si.part[0],  :s_si.part[1],  :s_si.part[2],  :s_si.part[3],
			  :s_si.part[4],  :s_si.part[5],  :s_si.part[6],  :s_si.part[7],
			  :s_si.part[8],  :s_si.part[9],  :s_si.part[10], :s_si.part[11],
			  :s_si.part[12], :s_si.part[13], :s_si.part[14], :s_si.part[15],
		     :s_si.levels, :s_si.leaves, :s_si.nunique, :s_si.clust;
	dberror("execute p_prim_key");

	if (SQLCODE == SQLNOTFOUND)
	{
		sprintf(msg, "Table [%s] has no Primary Key", p_tabname);
		exit_program(msg);
	}

	/*
		built and prepare sql-statement for selecting the
		column names the primary-key index is built on
	*/
	sprintf(sqlstmt, "select colname, coltype, collength "
						  "from  syscolumns "
						  "where tabid = %d "
						  "and   colno = ?", s_si.tabid);
	EXEC SQL prepare p_coln from :sqlstmt;
	dberror(sqlstmt);

	print_debug(1, "BEGIN: get_prim_key()");

	/*
		get individual columns of primary-key-index
	*/
	for (j=0; j < 16; j++, p_prim_key++, (*prim_key_cols)++)
	{
		if (s_si.part[j] == 0)
			break;

		EXEC SQL execute p_coln 
			into 	:p_prim_key->colname,
					:p_prim_key->coltype,
					:p_prim_key->collength
			using :s_si.part[j];
		dberror("execute p_coln");

		sprintf(msg, "get_prim_key(), p_prim_key->colname: %s", p_prim_key->colname);
		print_debug(0, msg);

	}

	sprintf(msg, "get_prim_key(), *prim_key_cols: %d", *prim_key_cols);
	print_debug(0, msg);

	print_debug(2, "END: get_prim_key()");

}

/* -------------------------------------------------------------------------- */

/*
	check if the described columns in the source- and 
	target-select consist of the same datatypes
*/
static void check_datatypes
	(
		p_descr_src,          /* pointer to sql-descr-area source-select */
		p_descr_tar,          /* pointer to sql-descr_area target-select */
		prim_key_cols,        /* num of columns in prim-key */
		p_cols                /* num of columns in select */
	)
	EXEC SQL begin declare section;
		parameter char *p_descr_src;
		parameter char *p_descr_tar;
	EXEC SQL end declare section;
	int *prim_key_cols;
	short *p_cols;
{
	EXEC SQL begin declare section;
		int j=1;
		int i=0;
		int col_len=0;
	EXEC SQL end declare section;
	int dummy=FALSE;

	print_debug(1, "BEGIN: check_datatypes()");

	/*
		allocate memory for struct-array 'arr_col_src' which
		which describes each column in the source-select
	*/
	arr_col_src = (struct col_s *) malloc((sizeof(struct col_s)) * *p_cols);
	if (arr_col_src == (struct col_s *) NULL)
	{
		sprintf(msg, "Error [%d] during malloc(%d) for struct-array 'arr_col_src'",
						 errno, (sizeof(struct col_s)) * *p_cols);
		perror("");
		exit_program(msg);
	}
	sprintf(msg, "check_datatypes(), malloc(%d) for arr_col_src",
					  (sizeof(struct col_s) * *p_cols));
	print_debug(0, msg);

	/*
		allocate memory for struct-array 'arr_col_tar' which
		which describes each column in the target-select
	*/
	arr_col_tar = (struct col_s *) malloc((sizeof(struct col_s)) * *p_cols);
	if (arr_col_tar == (struct col_s *) NULL)
	{
		sprintf(msg, "Error [%d] during malloc(%d) for struct-array 'arr_col_tar'",
						 errno, (sizeof(struct col_s)) * *p_cols);
		perror("");
		exit_program(msg);
	}

	sprintf(msg, "check_datatypes(), malloc(%d) for arr_col_tar",
					  (sizeof(struct col_s) * *p_cols));
	print_debug(0, msg);

	/*
		scan thru every described column
	*/
	for (j=1 ; j <= *p_cols; j++)
	{
		/*
			get column-type/-name for source select
		*/
		EXEC SQL get descriptor :p_descr_src VALUE :j
			:arr_col_src[j-1].type    = TYPE,
			:arr_col_src[j-1].length  = LENGTH,
			:arr_col_src[j-1].name    = NAME;
		sprintf(msg, "get descriptor %s VALUE %d...", p_descr_src, j);
		dberror(msg);

		/*
			get column-type/-name for target select
		*/
		EXEC SQL get descriptor :p_descr_tar VALUE :j
			:arr_col_tar[j-1].type    = TYPE,
			:arr_col_tar[j-1].length  = LENGTH,
			:arr_col_tar[j-1].name    = NAME;
		sprintf(msg, "get descriptor %s VALUE %d...", p_descr_tar, j);
		dberror(msg);

		/*	
			check if datatypes are equal
		*/
		if (arr_col_src[j-1].type != arr_col_tar[j-1].type) 
		{
			/*
				SQLINT can be compared to SQLSERIAL, so checking
				between these datatypes is allowed
			*/
			if (
				((arr_col_src[j-1].type == SQLINT) && (arr_col_tar[j-1].type == SQLSERIAL)) ||
				((arr_col_src[j-1].type == SQLSERIAL) && (arr_col_tar[j-1].type == SQLINT)) 
				)
				dummy=TRUE;				
			else
			{
				sprintf(msg, "Column # [%d], Datatype-Source [%s], Datatype-Target [%s]",
								 j, 
								 show_type(arr_col_src[j-1].type), 
								 show_type(arr_col_tar[j-1].type));
				exit_program(msg);
			}
		}

		/*	
			check if datatype-length is equal
		*/
		if (arr_col_src[j-1].length != arr_col_tar[j-1].length)
		{
			sprintf(msg, "Column # [%d], "
							 "Datatype-Source [%s][%d], "
							 "Datatype-Target [%s][%d]",
							 j, 
							 show_type(arr_col_src[j-1].type), 
							 arr_col_src[j-1].length, 
							 show_type(arr_col_tar[j-1].type),
							 arr_col_tar[j-1].length);
			exit_program(msg);
		}

		/*
			determine columntype for allocating memory
		*/
		switch(arr_col_src[j-1].type)
		{
			case SQLCHAR:
			case SQLVCHAR:
			case SQLNCHAR:
			case SQLNVCHAR:
				arr_col_src[j-1].length+=1;
				arr_col_tar[j-1].length+=1;
				col_len = arr_col_src[j-1].length;
				break;
			case SQLSMINT:
			case SQLINT:
			case SQLSERIAL:
			case SQLDATE:
			case SQLFLOAT:
			case SQLSMFLOAT:
			case SQLDECIMAL:
			case SQLMONEY:
			case SQLDTIME:
			case SQLINTERVAL:
				col_len = 30;
				break;
			case SQLBYTES:
			case SQLTEXT:
				col_len = 0;
				break;
			default:
				break;
		}

		col_len++;

		/*
			allocate memory for data-part of source-select
		*/
		arr_col_src[j-1].data = (char *) malloc(col_len);
		if (arr_col_src[j-1].data == (char *) NULL)
		{
			sprintf(msg, "Error [%d] during malloc(%d) for 'arr_col_src[%d].data'",
							 errno, col_len, (j-1));
			perror("");
			exit_program(msg);
		}
		EXEC SQL set descriptor :p_descr_src VALUE :j
			TYPE   = 0,
			LENGTH = :col_len,
			DATA   = :arr_col_src[j-1].data;
		dberror("set descriptor :p_descr_src");

		/*
			allocate memory for data-part of target-select
		*/
		arr_col_tar[j-1].data = (char *) malloc(col_len);
		if (arr_col_tar[j-1].data == (char *) NULL)
		{
			sprintf(msg, "Error [%d] during malloc(%d) for 'arr_col_tar[%d].data'",
							 errno, col_len, (j-1));
			perror("");
			exit_program(msg);
		}
		EXEC SQL set descriptor :p_descr_tar VALUE :j
			TYPE   = 0,
			LENGTH = :col_len,
			DATA   = :arr_col_tar[j-1].data;
		dberror("set descriptor :p_descr_tar");

		sprintf(msg, "arr_col_src pos [%d] | type [%d]->[%s] | length [%d] | name [%s]",
						 (j-1), 
						 arr_col_src[j-1].type,
						 show_type(arr_col_src[j-1].type),
						 col_len,
						 arr_col_src[j-1].name);
		print_debug(0,msg);

		/*
			mark this column as seen if it exists in the primary key
		*/
		for (i=0; i < *prim_key_cols; i++)
		{

			if (strcmp(s_prim_src[i].colname, arr_col_src[j-1].name) == STRCMP_OK)
			{
				s_prim_src[i].type = arr_col_src[j-1].type;
				s_prim_src[i].length = arr_col_src[j-1].length;
				s_prim_src[i].is_in_select = TRUE;
				s_prim_src[i].pos_in_select = j;
			}

			if (strcmp(s_prim_tar[i].colname, arr_col_tar[j-1].name) == STRCMP_OK)
			{
				s_prim_tar[i].type = arr_col_tar[j-1].type;
				s_prim_tar[i].length = arr_col_tar[j-1].length;
				s_prim_tar[i].is_in_select = TRUE;
				s_prim_tar[i].pos_in_select = j;
				s_prim_tar[i].data = (char *) malloc(col_len);
				if (s_prim_tar[i].data == (char *) NULL)
				{
					sprintf(msg, "Error [%d] during malloc(%d) for 's_prim_tar[%d].data'",
							       errno, col_len, i);
					perror("");
					exit_program(msg);
				}
			}

		}

	}

	/*
		check if all columns from the primary key are 
		included in the select-statement
	*/
	for (i=0; i < *prim_key_cols; i++)
	{
		if(!s_prim_src[i].is_in_select) 
		{
			sprintf(msg, "Source-Select, Primary-Key-Column [%s] not included",
							 s_prim_src[i].colname);
			exit_program(msg);
		}
		if(!s_prim_tar[i].is_in_select) 
		{
			sprintf(msg, "Target-Select, Primary-Key-Column [%s] not included",
							 s_prim_tar[i].colname);
			exit_program(msg);
		}
		sprintf(msg, "check_datatypes(), prim-key-col [%s] has pos [%d] in select",
						 s_prim_src[i].colname, s_prim_src[i].pos_in_select);
		print_debug(0, msg);
	}

	print_debug(2, "END: check_datatypes()");

}

/* -------------------------------------------------------------------------- */

/*
	prepare and describe source-select
*/
static short prep_descr_source(p_cmp)
	EXEC SQL begin declare section;
		parameter struct cmp_s *p_cmp;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		int num_of_col=0;
		int my_temp=0;
	EXEC SQL end declare section;

	/*
		prepare sql-select on source-table
		declare cursor
	*/
	EXEC SQL prepare p_sel_src from :p_cmp->sel_source;
	dberror(p_cmp->sel_source);

	/*
		allocate descriptor for source-select
	*/
	my_temp = p_cmp->max_col;
	EXEC SQL allocate descriptor 'd_sel_src' with max :my_temp;
	dberror("allocate descriptor 'del_scr'");

	/*
		describe sql-statement
	*/
	EXEC SQL describe p_sel_src using sql descriptor 'd_sel_src';
	if (SQLCODE != 0)
	{
		sprintf(msg, "SQLCODE [%d]", SQLCODE);
		print_info(msg);
		exit_program("SQL-Source-Statement is not a SELECT");
	}

	/*
		get number of described columns
	*/
	EXEC SQL get descriptor 'd_sel_src'
		:num_of_col = COUNT;
	dberror("get descriptor 'd_sel_src'");

	return(num_of_col);

}

/* -------------------------------------------------------------------------- */

/*
	prepare and describe target-select
*/
static short prep_descr_target(p_cmp)
	EXEC SQL begin declare section;
		parameter struct cmp_s *p_cmp;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		int num_of_col=0;
		int my_temp=0;
	EXEC SQL end declare section;

	connect_switch("conn_target");

	/*
		prepare sql-select on target-table
	*/
	EXEC SQL prepare p_sel_tar from :p_cmp->sel_target;
	dberror(p_cmp->sel_target);

	/*
		allocate descriptor for target-select
	*/
	my_temp = p_cmp->max_col;
	EXEC SQL allocate descriptor 'd_sel_tar' with max :my_temp;
	dberror("allocate descriptor 'd_sel_tar'");

	/*
		describe sql-statement
	*/
	EXEC SQL describe p_sel_tar using sql descriptor 'd_sel_tar';
	if (SQLCODE != 0)
	{
		sprintf(msg, "SQLCODE [%d]", SQLCODE);
		print_info(msg);
		exit_program("SQL-Target-Statement is not a SELECT");
	}

	/*
		get number of described columns 
	*/
	EXEC SQL get descriptor 'd_sel_tar'
		:num_of_col = COUNT;
	dberror("get descriport 'd_sel_tar'");

	connect_switch("conn_source");

	return(num_of_col);

}

/* -------------------------------------------------------------------------- */

/*
	check for blobdata
*/
static void check_for_blob(p_descr, p_arr_col, p_cols)
	EXEC SQL begin declare section;
		parameter char *p_descr;
		parameter struct col_s *p_arr_col;
	EXEC SQL end declare section;
	short *p_cols;
{
	int i=0;

	print_debug(1, "BEGIN: check_for_blob()");

	/*
		scan thru every described column
	*/
	for (i=0; i < *p_cols; i++, p_arr_col++)
	{
		/*	
			set variables for allocating space 
			for the blob in memory
		*/
		if ((p_arr_col->type == SQLTEXT) || (p_arr_col->type == SQLBYTES))
		{
			/*
 			p_arr_col->loc_loctype = LOCMEMORY;
		   p_arr_col->loc_bufsize = -1;
			p_arr_col->loc_mflags  =  0;
			p_arr_col->loc_oflags  =  0;
			*/
			sprintf(msg, "colname [%s] is a blob, that's NOT supported by \"%s\"", 
							 p_arr_col->name, progname);
			exit_program(msg);
		}

	}

	print_debug(2, "END: check_for_blob()");

}

/* -------------------------------------------------------------------------- */

static char *show_type(int sql_type)
{

	switch (sql_type)
	{
		case SQLCHAR:
			return("Character");
		case SQLSMINT:
			return("Smallint");
		case SQLINT:
			return("Integer");
		case SQLFLOAT:
			return("Float");
		case SQLSMFLOAT:
			return("Smallfloat");
		case SQLDECIMAL:
			return("Decimal");
		case SQLSERIAL:
			return("Serial");
		case SQLDATE:
			return("Date");
		case SQLMONEY:
			return("Money");
		case SQLDTIME:
			return("Datetime");
		case SQLBYTES:
			return("Byte");
		case SQLTEXT:
			return("Text");
		case SQLVCHAR:
			return("Varchar");
		case SQLINTERVAL:
			return("Interval");
		case SQLNCHAR:
			return("Nchar");
		case SQLNVCHAR:
			return("NVarchar");
		default:
			return("Unknown");
	}

}

/* -------------------------------------------------------------------------- */

/*
	open transaction and
	lock source-/target-table if "-k" flag was given
*/
static void lock_tables(void)
{

	/*
		prepare SQL statements
	*/
	sprintf(sqlstmt, "lock table %s in share mode", s_cmp.tabn_source);
	EXEC SQL prepare p_lock_src from :sqlstmt;
	dberror(sqlstmt);

	connect_switch("conn_target");
	sprintf(sqlstmt, "lock table %s in share mode", s_cmp.tabn_target);
	EXEC SQL prepare p_lock_tar from :sqlstmt;
	dberror(sqlstmt);
	connect_switch("conn_source");

	/*
		lock source-table
	*/
	EXEC SQL begin work;
	dberror("begin work");

	EXEC SQL execute p_lock_src;
	dberror("execute p_lock_src");
	print_info(msg);

	/*
		lock target-table
	*/
	connect_switch("conn_target");
	EXEC SQL begin work;
	dberror("begin work");

	EXEC SQL execute p_lock_tar;
	dberror("execute p_lock_tar");
	print_info(msg);

	connect_switch("conn_source");

}

/* -------------------------------------------------------------------------- */

/*
	get total number of columns in a table
*/
static int get_num_of_col(p_tabname)
	EXEC SQL begin declare section;
		parameter char *p_tabname;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		int	total_col=0;
	EXEC SQL end declare section;

	EXEC SQL select count(*)
		into  :total_col
		from  systables st, syscolumns sc
		where st.tabname = :p_tabname
		and   st.tabid   = sc.tabid;
	dberror("select count(*) from systables/syscolumns...");

	return (total_col);

}

/* -------------------------------------------------------------------------- */

/*
	switch current connection
*/
static void connect_switch(conn_name)
	EXEC SQL begin declare section;
		parameter char *conn_name;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		char curr_conn_name[MAX_LEN+1];
	EXEC SQL end declare section;

	/*
		get current connection name
	*/
	EXEC SQL get diagnostics exception 1
		:curr_conn_name = CONNECTION_NAME;

	/*
		if current connection name and requested connection name
		are the same, no connection-switch is necessary
	*/
	if (strcmp(conn_name, curr_conn_name) == STRCMP_OK)
	{
		sprintf(msg, "conn_name: [%s] | curr_conn_name: [%s] "
						 "-> no connection-switch necessary...", 
						 conn_name, curr_conn_name);
		print_info(msg);
		return;
	}

	/*
		switch connection
	*/
	sprintf(msg, "set connection \"%s\"", conn_name);
	EXEC SQL set connection :conn_name;
	dberror(msg);


}

/* -------------------------------------------------------------------------- */

/*
	establish connection to databaseserver
*/
static void connect_db(conn_dbsrv, conn_name, conn_db)
	EXEC SQL begin declare section;
		parameter char *conn_dbsrv;
		parameter char *conn_name;
		parameter char *conn_db;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		char conn_string[50];
	EXEC SQL end declare section;

	sprintf(msg, "connect to %s@%s as \"%s\" with concurrent transaction", 
					 conn_db, conn_dbsrv, conn_name);

	/*
		create connection-string
	*/
	sprintf(conn_string, "%s@%s", conn_db, conn_dbsrv);

	/*
		connect to database@informixserver
	*/
	EXEC SQL connect to :conn_string as :conn_name
		with concurrent transaction;
	dberror(msg);
	print_info(msg);

	/*
		set isolation level for this connection
	*/
	sprintf(sqlstmt, "set isolation to %s", s_cmp.isol_level);
	EXEC SQL execute immediate :sqlstmt;
	dberror(sqlstmt);
	print_info(sqlstmt);

	/*
		set explain on for this connection
	*/
	if (s_cmp.explain_on)
	{
		strcpy(sqlstmt, "set explain on");
		EXEC SQL execute immediate :sqlstmt;
		dberror(sqlstmt);
		print_info(sqlstmt);
	}

}

/* -------------------------------------------------------------------------- */

static void read_env(void)
{
	char *env_var;

	if (getenv("DEBUG_CMP_ROW") != (char *) NULL)
	{
		debug_on=TRUE;
		sprintf(msg, "read_env(): debug_on=TRUE");
		print_debug(3, msg);
	}

	if (getenv("EXPLAIN_ON") != (char *) NULL)
		s_cmp.explain_on = TRUE;

	s_cmp.isol_level = getenv("ISOLATION_LEVEL");
	if (s_cmp.isol_level == (char *) NULL)
		s_cmp.isol_level = "committed read";

}

/* -------------------------------------------------------------------------- */

static void clean_up(void)
{

	/* EMPTY */

}

/* -------------------------------------------------------------------------- */

/* store information in struct s_mt */
static void store_info(struct cmp_s *p_cmp, char *argstr, char store_flag)
{
	char db[MAX_LEN+1];
	char dbsrv[MAX_LEN+1];
	char tabn[MAX_LEN+1];
	char *pc;
	int j=0;

	/* set char pointer to beginning of string */
	pc = argstr;

	/* get part "db" from string "db@db_srv:tabname" */
	j=0;
	while (*pc != '@')
	{
		db[j] = *pc;
		pc++;
		j++;
	}
	db[j] = '\0';  
	pc++; /* skip '@' character */

	/* get part "db_srv" from string "db@db_srv:tabname" */
	j=0;
	while (*pc != ':')
	{
		dbsrv[j] = *pc;
		pc++;
		j++;
	}
	dbsrv[j] = '\0';  
	pc++; /* skip ':' character */

	/* get part "tabname" from string "db@db_srv:tabname" */
	j=0;
	while (*pc)
	{
		tabn[j] = *pc;
		pc++;
		j++;
	}
	tabn[j] = '\0';

	/* store information in struct s_cmp */
	if (store_flag == 'S')
	{
		strcpy(p_cmp->db_source, db);
		strcpy(p_cmp->dbsrv_source, dbsrv);
		strcpy(p_cmp->tabn_source, tabn);
	}
	else
	{
		strcpy(p_cmp->db_target, db);
		strcpy(p_cmp->dbsrv_target, dbsrv);
		strcpy(p_cmp->tabn_target, tabn);
	}

}

/* -------------------------------------------------------------------------- */

/*
	print error message and exit program
*/
static void exit_program(char *msg_txt)
{

	EXEC SQL disconnect all;

	fprintf(stderr, "\nERROR: %s\n", msg_txt);
	finish_info();

	exit(RET_ERR);

}

/* -------------------------------------------------------------------------- */

/* print correct program usage */
static void print_usage(progname)
	char *progname;
{

	fprintf(stderr, "\n(%s)\n\n", revision);
	fprintf(stderr, "Usage\n-----\n");

	fprintf(stderr, "%s -s db@db_srv:tab -t db@db_srv:tab [-k|-w #sec] "
						 "[-S \"SQL-Select-Source\" -T \"SQL-Select-Target\"]\n", 
						 progname);
	fprintf(stderr, "	-s  source table\n"
	                "	-t  target table\n "
                 	 "	-k  lock source/target-table during check (shared lock)\n"
                 	 "	-w  max. number of seconds to wait for a lock\n"
                	 "	-S  SQL-Select-Source for restricting the rows/columns\n"
                	 "	    that will be compared\n"
                	 "	-T  SQL-Select-Target for restricting the columns\n"
                	 "	    that will be compared\n");

	fprintf(stderr, "\nExamples\n--------\n");

 	fprintf(stderr, "%s -s stores7@dbsrv_1:state -t stores7@dbsrv_1:state -k\n", progname);
	fprintf(stderr, "-> compare all rows and all columns from table \"state\"\n"
						 "   with shared lock on both tables\n\n");

 	fprintf(stderr, "%s -s stores7@dbsrv_1:state -t stores7@dbsrv_1:state \\ \n"
						 "        "
						 "-S \"select * from state where code matches 'C*'\" \\ \n"
						 "        "
						 "-T \"select * from state\"\n", progname); 
	fprintf(stderr, "-> compare only the rows from table \"state\" which meet the where-clause\n\n");

	fprintf(stderr, "%s -s stores7@dbsrv_1:state -t stores7@dbsrv_1:state \\ \n"
						 "        "
						 "-S \"select sname from state\" \\ \n"
						 "        "
						 "-T \"select sname from state\"\n", progname); 
	fprintf(stderr, "-> compare all rows from table \"state\" but only for column \"sname\"\n\n");

	fprintf(stderr, "%s -s stores7@dbsrv_1:state -t my_stores@dbsrv_1:my_state \\ \n"
						 "        "
						 "-S \"select sname from state\" \\ \n"
						 "        "
						 "-T \"select my_sname from my_state\"\n", progname);
	fprintf(stderr, "-> compare column \"sname\" from table \"state\" to column "
						 "\"my_sname\" from table \"my_state\"\n\n");

	exit(RET_ERR);

}

/* -------------------------------------------------------------------------- */
