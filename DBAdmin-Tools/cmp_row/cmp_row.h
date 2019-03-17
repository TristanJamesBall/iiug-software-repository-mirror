/* -------------------------------------------------------------------------- */

EXEC SQL include dblib.h;

/* -------------------------------------------------------------------------- */

#define LOG_DIR "/home/informix71/dba/log/movetab"
#define MAX_PACK 1000
#define RET_OK 0
#define RET_ERR 1
#define RET_DIFF 2

/* -------------------------------------------------------------------------- */

EXEC SQL begin declare section;

	/*
		This structure stores the program parameters 
	*/
	static struct cmp_s
	{
		string db_source[MAX_LEN+1];
		string dbsrv_source[MAX_LEN+1];
		string tabn_source[MAX_LEN+1];
		string db_target[MAX_LEN+1];
		string dbsrv_target[MAX_LEN+1];
		string tabn_target[MAX_LEN+1];
		short  all_rows;
		short  lock_table;
		short  lock_wait;
		char   *sel_source;
		char   *sel_target;
		char   *isol_level;
		int    max_col;
		short  explain_on;
	} s_cmp = 
				{
				CNULL,CNULL,CNULL,CNULL,CNULL,CNULL,TRUE,FALSE,0,CNULL,CNULL,CNULL,0,FALSE
				};

	/*
		This structure stores information about each column in
		the select-list of the source-/target-table
	*/
	static struct col_s
	{
		char       *data;	
		short		  type;
		short      length;	
		short		  pos_in_select;
		string     name[MAX_LEN+1];
		short	     indicator;
	} *arr_col_src, *arr_col_tar;


	/*
		This structure stores informations about the columns
		the primary key is built on for source-/target-table
	*/
	static struct prim_key_s
	{
		string	  colname[MAX_LEN+1];
		short 	  coltype;
		short      collength;
		char       *data;
		short      type;
		short      length;
		short		  is_in_select;
		short      pos_in_select;
	} s_prim_src[16], s_prim_tar[16];

	short cols_src=0;
	short cols_tar=0;

EXEC SQL end declare section;

/* -------------------------------------------------------------------------- */

static int i=0;
char progname[100];           /* holds progname (argv[0]) */

/* -------------------------------------------------------------------------- */

static void connect_db(char *, char *, char *);
static void connect_switch(char *);
static void check_table_and_sql(char, char *, char *);
static int compare_rows(struct cmp_s *);
static void show_diff_col(int);
static void show_prim_key(int *);
static void show_header(void);
static void gen_tar_sel(struct cmp_s *, struct prim_key_s *, struct prim_key_s *, int *);
static void check_prim_key(struct prim_key_s *, struct prim_key_s *, int * , int *);
static void get_prim_key(char *, struct prim_key_s *, int *);
static void check_datatypes(char *, char *, int *, short *);
static short prep_descr_source(struct cmp_s *);
static short prep_descr_target(struct cmp_s *);
static void check_for_blob(char *, struct col_s *, short *);
static char *show_type(int);
static void lock_tables();
static int  get_num_of_col(char *);
static void read_env(void);
static void store_info(struct cmp_s *, char *, char);
static void clean_up(void);
static void exit_program(char *);
static void print_usage(char *);

/* -------------------------------------------------------------------------- */
