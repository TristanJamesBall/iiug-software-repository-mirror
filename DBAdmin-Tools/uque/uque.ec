#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <stdlib.h>
$include sqlca;


/*
**
**	structures defined 
**
*/
typedef	struct user_node *U_PNT;
typedef struct lock_node *L_PNT;
typedef struct wait_node *W_PNT;
typedef struct tbl_node  *T_PNT;
typedef unsigned long ADDRESS;

struct user_node {
	U_PNT next;
	U_PNT prior;
	unsigned short pass_number;
	ADDRESS address;			/* address this user */
	char	flags[14];
	unsigned long	pid;			/* pid of this user */
	char	*user_id;				/* userid of user */
	char	*xqt;					/* execution of current user */
	ADDRESS wait;					/* facility user waiting upon */
	short	tout;					/* timeout value */
	unsigned int locks;				/* number of held locks */
	unsigned int nreads;			/* number of reads this user */
	unsigned int nwrites;			/* number of writes this user */
	short    wait_cnt;				/* number of users waiting on me */
	L_PNT	locks_first;			/* head of lock chain */
	};

struct lock_node {
	L_PNT   next;
	L_PNT   prior;
	L_PNT   o_next;					/* link to next with same owner */
	L_PNT	o_prior;  				
	unsigned short pass_number;
	ADDRESS address;				/* address this lock */
	ADDRESS lklist;					/* address of next in link */
	U_PNT	wtlist;					/* nxt user waiting on lock */
	U_PNT   owner;                  /* owner of this resource */
	W_PNT	wlst;					/* list of users waiting on this lock */
	W_PNT	wlst_end;	
	char	type[20];				/* type of lock on this resource */
	char	lock_type;				/* 'a' - lock 'b' = latch */
	ADDRESS tblsnum;				/* tablespace num this lock */
	ADDRESS rowid;					/* rowid this lock */
	};

struct wait_node {
	W_PNT next;						/* link to next node */
	U_PNT user_waiting;				/* user currently waiting on resource */
	};

struct tbl_node {
	T_PNT next;
	ADDRESS tblsnum;				/* table space number */
	char	tbl_name[19];			/* table name */
	};


/*--------------------------------------------------------------------
**
**	Global variables follow
**
**-------------------------------------------------------------------*/	

L_PNT	g_first_lock = NULL;				/* head of lock chain */
L_PNT	g_last_lock  = NULL;				/* tail of lock chain */
U_PNT	g_first_user = NULL;				/* head of user chain */
U_PNT	g_last_user = NULL;					/* tail of user chain */	
T_PNT	g_first_table = NULL;				/* head of table names */
T_PNT	g_last_table = NULL;
unsigned short g_pass_number = 0;           /* this pass number   */
char	*tbstat_u_filename = "";			/* tbstat -u file     */
char	*tbstat_k_filename = "";
char	*tbstat_s_filename = "";
char	*INFORMIXDIR="/usr/informix";


/*---------------------------------------------------------------------
**
**	Local procedures declared below
**
*/

U_PNT	allocate_user();		/* allocate user node */
L_PNT	allocate_lock();        /* allocate lock node */
void	free_allocations();		/* free user, lock, wait nodes */
void	clear_memory();			/* clear memory routine */
int		load_tbstat_u();		/* process tbstat -u output */
int		load_tbstat_k();		/* process tbstat -k output */
int		load_tbstat_s();		/* process tbstat -s output */
U_PNT	find_user_node(); 		/* return pointer to user node */
L_PNT	find_lock_node();		/* return pointer to lock node */
char*	find_table();           /* return pointer to table */
void	build_table_list();		/* build table space list */
void	print_users();			/* print the user table */
void	link_locks();			/* link lock table items */
void	link_users_to_locks();  /* complete locks to users */
int		find_table_name();		/* get the table name via tbcheck -pt */


int	main(nparms, vparm)
int	nparms;
char *vparm[];
{	int	tnum;
	char tchar;
	char *chpnt;

	chpnt = getenv("INFORMIXDIR");
	if	(chpnt != NULL)
	{	INFORMIXDIR=chpnt;
	}


	for	(tnum = 1; tnum < nparms; tnum++)
	{	if	(!(strcmp(vparm[tnum],"-u")))
		{	tnum++;
			tbstat_u_filename = (char *) malloc(strlen(vparm[tnum]) + 1);
			if	(tbstat_u_filename == NULL)
			{	perror("Can not allocate space for file name");
				exit(1);
			} 
			strcpy(tbstat_u_filename,vparm[tnum]);
		}
		else
		if	(!(strcmp(vparm[tnum],"-k")))
		{	tnum++;
			tbstat_k_filename = (char *) malloc(strlen(vparm[tnum]) + 1);
			if	(tbstat_k_filename == NULL)
			{	perror("Can not allocate space for lock file name");
				exit(1);
			}
			strcpy(tbstat_k_filename,vparm[tnum]);
		}
		else
		if	(!strcmp(vparm[tnum],"-s"))
		{	tnum++;
			tbstat_s_filename = (char*) malloc(strlen(vparm[tnum]) + 1);
			if	(tbstat_s_filename == NULL)
			{	perror("Can not allocate space for latch file name");
				exit(1);
			}
			strcpy(tbstat_s_filename,vparm[tnum]);
		}
	}
	/*memorymap();*/
	while	(!feof(stdin))
	{ 	/* build_table_list(); */
		load_tbstat_u();
		load_tbstat_k();
		/* load_tbstat_s(); */
		link_locks();
		link_users_to_locks();
		print_users();
		tchar = getchar();
		free_allocations();
	}	
	exit(0);

} 

void	free_allocations()
{	U_PNT	user_pnt, next_user_pnt;
	L_PNT	lock_pnt, next_lock_pnt;
	W_PNT	wait_pnt, next_wait_pnt;

	for	(lock_pnt = g_first_lock;
		 lock_pnt != NULL;
		 lock_pnt = next_lock_pnt)
	{	if	(lock_pnt->wlst != NULL)
		{	for	(wait_pnt = lock_pnt->wlst;
				 wait_pnt != NULL;
				 wait_pnt = next_wait_pnt)
			{	next_wait_pnt = wait_pnt->next;
				free(wait_pnt);
			}
		}
		next_lock_pnt = lock_pnt->next;
		free(lock_pnt);
	}
	g_first_lock = g_last_lock = NULL;

	for	(user_pnt = g_first_user;
		 user_pnt != NULL;
		 user_pnt = next_user_pnt)
	{	next_user_pnt = user_pnt->next;
		free(user_pnt);
	}
	g_first_user = g_last_user = NULL;
		
	return;

}

void	clear_memory(chpnt, size)
char	*chpnt;
int		size;
{	char	*epnt;
	epnt = chpnt + size;
	while	(chpnt < epnt)
		*chpnt++ = '\0';
	return;
}

U_PNT	allocate_user()
{	U_PNT	t_user_pnt;

	if	((t_user_pnt = (U_PNT) malloc(sizeof (struct user_node))) == NULL)
	{	perror("Can not allocate user node");
		exit(1);
	}
	clear_memory(t_user_pnt, (int) sizeof(struct user_node));
	t_user_pnt->next = NULL;
	t_user_pnt->prior = NULL;
	t_user_pnt->user_id = NULL;
	t_user_pnt->xqt = NULL; 
	t_user_pnt->locks_first = NULL;
	
	if	(g_first_user == NULL)
	{	g_first_user = t_user_pnt;
	}
	else
	{	g_last_user->next = t_user_pnt;
		t_user_pnt->prior = g_last_user;
	}
	g_last_user = t_user_pnt;
	return(t_user_pnt);
}

L_PNT	allocate_lock()
{	L_PNT  t_lock_pnt;

	if	((t_lock_pnt = (L_PNT) malloc(sizeof(struct lock_node))) == NULL)
	{	perror("Can not allocate lock node");
		exit(1);
	}

	clear_memory(t_lock_pnt, (int) sizeof(struct lock_node));
	t_lock_pnt->next = NULL;
	t_lock_pnt->prior = NULL;
	t_lock_pnt->o_next = NULL;
	t_lock_pnt->wtlist = NULL;
	t_lock_pnt->owner = NULL;

	if	(g_first_lock == NULL)
	{	g_first_lock = t_lock_pnt;
	}
	else
	{	g_last_lock->next = t_lock_pnt;
		t_lock_pnt->prior = g_last_lock;
	}
	g_last_lock = t_lock_pnt;
	return(t_lock_pnt);
}


int	load_tbstat_u()
{	FILE	*tbstat_u_fp;
	char	input_buffer[400];
	unsigned long	t_address;
	char	t_flags[20];
	char	t_pid[20];
	char	t_user[20];
	unsigned long	t_wait;
	char	t_tout[20];
	char	t_locks[20];
	char	t_nreads[20];
	char	t_nwrites[20];
	int		num_users = 0;
	U_PNT	this_user;
	char	chpnt;
	char	tbuff[80];

	if	(strcmp(tbstat_u_filename,""))
	{	if	((tbstat_u_fp = fopen(tbstat_u_filename, "r")) == NULL)
		{	perror("Can not open tbstat -u file");
			exit(1);
		}	
	}
	else
	{	strcpy(tbuff,INFORMIXDIR);
		strcat(tbuff,"/bin/onstat -u");
		tbstat_u_fp = popen(tbuff,"r");
	}

	strcpy(input_buffer,"");
	
	if	(!(feof(tbstat_u_fp)))
	{	while	((memcmp(input_buffer,"address",sizeof("address")-1)) &&
				 (!(feof(tbstat_u_fp))))
		{	fgets(input_buffer,sizeof(input_buffer),tbstat_u_fp);
		}
		while	(!(feof(tbstat_u_fp)))
		{	char end_field[80];
			if	(fgets(input_buffer,sizeof(input_buffer),tbstat_u_fp) == NULL)
			{	break;
			}
			if	((int)strlen(input_buffer) < (int)40)
			{	break;
			}
			sscanf(input_buffer,"%*s %s",end_field);
			if	(strstr(input_buffer,"total")) break;
			num_users++;	
			this_user = allocate_user();
			sscanf(input_buffer,"%x %s %s %s",
					&t_address, t_flags,t_pid, t_user);
			strcpy(this_user->flags,t_flags);
			sscanf(input_buffer+43,"%x %s %s %s %s",
					&t_wait, t_tout, t_locks, t_nreads, t_nwrites);
			this_user->address = t_address;
			this_user->pid = atol(t_pid);
			if	((this_user->user_id = (char *) malloc(strlen(t_user) + 1)) == 
					NULL)
			{	perror("Can not allocate space for user id");
				exit(1);
			}
			strcpy(this_user->user_id, t_user);
			this_user->wait = t_wait;
			this_user->tout = atoi(t_tout);
			this_user->locks = atoi(t_locks);
			this_user->nreads = atoi(t_nreads);
			this_user->nwrites = atoi(t_nwrites);
		}
	}
	if	(strcmp(tbstat_u_filename,""))
		fclose(tbstat_u_fp);
	else
		pclose(tbstat_u_fp);
	return(num_users);
}

int load_tbstat_s()
{	FILE 	*tbstat_s_fp;
	int 	tnum;
	char	input_buffer[400];
	ADDRESS	t_owner;
	ADDRESS	t_address;
	U_PNT	t_upnt;
	L_PNT	this_lock;
	char	tbuff[80];

	if	(strcmp(tbstat_s_filename,""))
	{	if	((tbstat_s_fp = fopen(tbstat_s_filename,"r")) == NULL)
		{	perror("Can not open tbstat -s file");
			exit(1);
		}
	}
	else
	{	strcpy(tbuff,INFORMIXDIR);
		strcat(tbuff,"/bin/onstat -s");
		tbstat_s_fp = popen(tbuff,"r");
	}

	if	(!(feof(tbstat_s_fp)))
	{	input_buffer[0] = '\0';
		while((memcmp(input_buffer,"name",sizeof("name")-1)) &
			(!(feof(tbstat_s_fp))))
		{	fgets(input_buffer,sizeof(input_buffer),tbstat_s_fp);
		}

		while	(!(feof(tbstat_s_fp)))
		{	if	(fgets(input_buffer,sizeof(input_buffer),tbstat_s_fp) == NULL)
			{	break;
			}
			this_lock = allocate_lock();
			this_lock->lock_type = '2';
			sscanf(input_buffer,"%s %x %*s %*s %x",
				&(this_lock->type),
				&(this_lock->address),
				&t_owner);
			this_lock->owner = find_user_node(t_owner);
			this_lock->tblsnum = this_lock->rowid = 0;
		}
	}
	if	(strcmp(tbstat_s_filename,"")) fclose (tbstat_s_fp);
	else pclose(tbstat_s_fp);
	return 0;
}
int	load_tbstat_k()
{	FILE	*tbstat_k_fp;
	int		tnum;
	char	input_buffer[400];
	unsigned long t_owner;
	unsigned long t_address;
	U_PNT   t_upnt;
	L_PNT	this_lock;
	char	tbuff[80];

	if	(strcmp(tbstat_k_filename,""))
	{	if	((tbstat_k_fp = fopen(tbstat_k_filename,"r")) == NULL)
		{	perror("Can not open tbstat -k file");
			exit(1);
		}
	}
	else
	{	strcpy(tbuff,INFORMIXDIR);
		strcat(tbuff,"/bin/onstat -k");
		tbstat_k_fp = popen(tbuff,"r");
	}

	if	(!(feof(tbstat_k_fp)))
	{	input_buffer[0] = '\0';
		while	((memcmp(input_buffer,"address",sizeof("address")-1)) &&
				 (!(feof(tbstat_k_fp))))
		{	fgets(input_buffer,sizeof(input_buffer),tbstat_k_fp);
		}
		
		while	(!(feof(tbstat_k_fp)))
		{	if	(fgets(input_buffer,sizeof(input_buffer),tbstat_k_fp) == NULL)
			{	break;
			}
			if	(strstr(input_buffer,"active") != NULL)
			{	break;
			}
			this_lock = allocate_lock();
			this_lock->lock_type = '1';
			sscanf(input_buffer,"%x %x %x %x %s %x %x",
					&(this_lock->address),
					&(this_lock->wtlist),
					&t_owner,
					&(this_lock->lklist),
					&(this_lock->type),
					&(this_lock->tblsnum),
					&(this_lock->rowid));		
			this_lock->owner = find_user_node(t_owner);
		}
	}
	if	(strcmp(tbstat_k_filename,""))
		fclose(tbstat_k_fp);
	else
		pclose(tbstat_k_fp);
	return;
}	


U_PNT find_user_node(u_address)
ADDRESS u_address;
{	U_PNT		t_pnt;
	
	for	(t_pnt = g_first_user;	t_pnt != NULL;
		 t_pnt = t_pnt->next)
	{	if	(t_pnt->address == u_address)
		return(t_pnt);
	}
	return((U_PNT) NULL);
}

L_PNT	find_lock_node(l_address)
ADDRESS l_address;
{	L_PNT	t_pnt;

	for	(t_pnt = g_first_lock; t_pnt != NULL; t_pnt = t_pnt->next)
		if	(t_pnt->address == l_address) return (t_pnt);

	return ((L_PNT) NULL);
}

char *find_table(partnum)
ADDRESS partnum;
{	
	$char   db_tblname[19];
	$long   db_partnum;
	static int first_time = 1;

	T_PNT	t_pnt = g_first_table;

	while (t_pnt)
	{	if	(partnum == t_pnt->tblsnum)
			return t_pnt->tbl_name;
		t_pnt = t_pnt->next;
	}

	if	(first_time)
	{	first_time = 0;
		$database sysmaster;
	}
	
	db_partnum = partnum;

	$select tabname into :db_tblname 
       	from systabnames
		where partnum = :db_partnum;

	t_pnt = (T_PNT) malloc (sizeof (struct tbl_node));
	if	(t_pnt == NULL)
	{	perror("Can not allocate space for table node");
		exit(1);
	}
	t_pnt->tblsnum = partnum;

    if  (db_tblname[0] <= ' ' )
        sprintf(t_pnt->tbl_name,"0x%x", partnum);
    else strcpy(t_pnt->tbl_name,db_tblname);

	t_pnt->next = NULL;

	if	(g_first_table == NULL)
		g_first_table = t_pnt;
	else g_last_table->next = t_pnt;
	g_last_table = t_pnt;
	return t_pnt->tbl_name;
}

	

void	link_locks()
{	L_PNT	lock_pnt;
	L_PNT	t_lock_pnt;
	U_PNT	user_pnt;
	L_PNT	null_pnt;

	null_pnt = (L_PNT) NULL;

	for	(lock_pnt = g_first_lock; 
		 lock_pnt != NULL;
		 lock_pnt = lock_pnt->next)
	{	if	(lock_pnt->lklist != 0)
		{	t_lock_pnt = find_lock_node(lock_pnt->lklist);
			if	(t_lock_pnt !=   null_pnt)
			{	t_lock_pnt->o_prior = lock_pnt;
				lock_pnt->o_next = t_lock_pnt;
			}
		}
	}

	for	(lock_pnt = g_first_lock;
		 lock_pnt != NULL;
		 lock_pnt = lock_pnt->next)
	{	if	(lock_pnt->o_prior == NULL)
		{	if	(lock_pnt->owner != NULL)
			{	lock_pnt->owner->locks_first = lock_pnt;
			}
		}	
	}
	return;
}

void	link_users_to_locks()
{	U_PNT user_pnt;
	L_PNT lock_pnt;
	W_PNT wait_pnt;

	for	(user_pnt = g_first_user;
		 user_pnt != NULL;
		 user_pnt = user_pnt->next)
	{	if	(user_pnt->wait != NULL)
		{	if	((lock_pnt = find_lock_node(user_pnt->wait)) != NULL)
			{	wait_pnt = (W_PNT) malloc ( sizeof(struct wait_node));
				wait_pnt->next = NULL;
				if	(wait_pnt == NULL)
				{	perror("Could not allocate wait node");
					exit(1);
				}
				if	(lock_pnt->wlst == NULL)
				{	lock_pnt->wlst = wait_pnt;
				}
				else
				{	lock_pnt->wlst_end->next = wait_pnt;
				}
				lock_pnt->wlst_end = wait_pnt;
				wait_pnt->user_waiting = user_pnt;
				lock_pnt->owner->wait_cnt++;
			}
		}
	}
	return;
}
				
int	find_table_name(tblsnum, rtn_buffer)
ADDRESS tblsnum;
char	*rtn_buffer;
{	FILE	*tfile;
	char	tbuff[100];
	char	parm1[40];
	int		rtn_code=0;

	sprintf(tbuff,"%s/bin/oncheck -pt  0x0%x",INFORMIXDIR,tblsnum);

	if	((tfile = popen(tbuff, "r")) != NULL)
	{	while (!feof(tfile))
		{	if	(fgets(tbuff,sizeof(tbuff),tfile) == NULL)
			{	rtn_code = 0;
				break;
			}
			sscanf(tbuff,"%s %*s %*s %s", parm1, rtn_buffer);
			if	(!strncmp(parm1,"Error",5) || 
				 !strncmp(parm1,"ERROR",5))
			{	rtn_code = 0;
				break;
			}
			if	(!strcmp(parm1,"TBLSpace"))
			{	rtn_code = 1;
				break;
			}
		}
	}
	fclose(tfile);
	return (rtn_code);
}
	

	

void	print_users()
{	U_PNT	this_user;
	L_PNT	this_lock;
	T_PNT	this_tbl;
	W_PNT	t_wt;
	int		first_line = 1;
	int		first_wait;

	for	(this_user = g_first_user; this_user != NULL;
		 this_user = this_user->next)
	{	if	((this_user->locks_first != NULL) &&
			 (this_user->wait_cnt > 0))
		{	if	(first_line)
			{	printf("\nProcesses are being locked\n");
				first_line = 0;
			}
			printf("\nuserid (%s) session(%d) flags(%s) nreads(%d) nwrites(%d)\n",
				this_user->user_id,
				this_user->pid,
				this_user->flags,
				this_user->nreads,
				this_user->nwrites);
			printf("%-40s%-40s\n","resources held by user","waiting processes");
			printf("%-18s %-12s %-12s\n","table","rowid","type");
			for	(this_lock = this_user->locks_first;
				 this_lock != NULL;
				 this_lock = this_lock->o_next)
			{	char tbuff[80];
				char tblname[80];
				first_wait = 1;
				if	(this_lock->lock_type == '2')
				{	sprintf(tbuff,"%-25s %s",
						" ***LATCH LOCK***",this_lock->type);
				}
				else
				{ 	sprintf(tbuff,"%-18s %-12x %s",
						find_table(this_lock->tblsnum),
					 	this_lock->rowid,
						this_lock->type);
					printf("%-40s",tbuff);
				}
				
				if	(this_lock->wlst != NULL)
				{	for	(t_wt = this_lock->wlst;
						 t_wt != NULL;
						 t_wt = t_wt->next)
					{	if	(!first_wait) printf("%40s","");
						else  
						first_wait = 0;	
						printf("waiting:%s session(%d)\n", 
							t_wt->user_waiting->user_id,
							t_wt->user_waiting->pid);
					}
				}
				printf("\n");
			}
		}
	}
	if	(first_line) printf("No processes being locked\n");
			
	return;
}
		
