#include <stdio.h>
#include <unistd.h>
#include <string.h>
#include <stdlib.h>

#define PERROR(x) {perror((x)); exit(1);}

typedef struct ps_node {
	struct ps_node *next;
	struct ps_node *next_sib;
	struct ps_node *head_child;
	struct ps_node *end_child;
	int pid;
	int	ppid;
	char	*command;
	}	ps_t;

typedef struct shm_node {
	struct shm_node *next;
	pid_t	cpid;
	char    key[40];
	} shm_t;

shm_t *shmhead = NULL;
shm_t *shmtail = NULL;
ps_t *pshead = NULL;
ps_t *pstail = NULL;
ps_t *first_ps = NULL;
ps_t *orphan_head = NULL;
int	spaceing = 0;
ps_t *orphan_tail = NULL;

ps_t*
allocate_ps_node()
{	ps_t *tps = (ps_t *)calloc(sizeof(char),sizeof(ps_t));

	if	(!tps)
	{	PERROR("allocate_ps_node() malloc");
	}
	return tps;
}

shm_t*
init_shm_node(pid_t cpid, char *key)
{	shm_t *tps = (shm_t *) calloc(sizeof(char), sizeof(shm_t));
	if	(!tps)
	{	PERROR("allocate_shm_node() calloc");
	}
	tps->cpid = cpid;
	strcpy(tps->key, key);
 	if	(!shmhead)
		shmhead = tps;
	else shmtail->next = tps;
	shmtail = tps;
}	

shm_t*
find_shm_node(pid_t cpid)
{	shm_t *tps;

	for	(tps = shmhead; tps; tps = tps->next)
	{	if	(tps->cpid == cpid) return tps;
	}
	return NULL;
}

void
insert_ps_node(ps_t *tps)
{	ps_t *tmpps=pshead; 
	
	if	(!pshead)
	{	pshead = tps;
		pstail = tps;
	}
	else
	{	while ((tmpps->next) && (tmpps->next->pid < tps->pid)) 
		{	tmpps = tmpps->next;
		}
		if	(tmpps->next)
		{	tps->next = tmpps->next;
			tmpps->next = tps;
		}
		else
		{	tmpps->next = tps;
		}
	}
}

ps_t*
find_ps_node (int pid)
{	ps_t *tps;

	for	(tps = pshead; tps; tps=tps->next)
	{	if	(tps->pid == pid) break;
	}
	return tps;
}


void     
link_to_parent(ps_t *tps)
{	ps_t *tpps = find_ps_node(tps->ppid);

	if	(tpps)
	{	if	(tpps->head_child)
 		{	tpps->end_child->next_sib = tps;
		}
		else tpps->head_child = tps;
		tpps->end_child = tps;
	}
	else
	{	if	(orphan_head) orphan_tail->next_sib = tps;
		else orphan_head = tps;
		orphan_tail = tps;
	}
}

int
max_depth(ps_t *tps)
{	int max_below_me = 0;
	int	tnum;
	while (tps)
	{	if	(tps->head_child)
		{	tnum = max_depth(tps->head_child);
			if	(tnum > max_below_me) max_below_me = tnum;
		}
		tps=tps->next_sib;
	}
	return (max_below_me + 1);
}	

void
print_heading()
{	int tspace = spaceing;
	while(tspace-- > 0) printf("  ");
	printf("LEVEL PPID   PID COMMAND        SHM KEY  SERVERNUM/SEG\n");
}
		

void
print_this_node(int level, ps_t *tps)
{	int tspace = spaceing - level;
	int	tlev = level;
	shm_t *tpnt;
	int	first_line = 1;
	unsigned long tkey=0;

	while (tlev--) printf("| ");
	while (tspace-- > 0) printf(". ");
	printf("%2d %6d %6d %-12s",level, tps->ppid, tps->pid, tps->command);
	for	(tpnt = shmhead; tpnt; tpnt=tpnt->next)
	{	if	(tpnt->cpid == tps->pid)
		{	if	(!first_line)
			{	tspace = spaceing - level;
				tlev = level;
				while (tlev--) printf("| ");
				while (tspace-- > 0) printf(". ");
				printf("%2s %6s %6s %12s","","","","");
			}
			first_line = 0;
			printf(" %s", tpnt->key);
			if	(!strcmp(tps->command,"oninit"))
			{	char *keypnt = tpnt->key;
				if	(*keypnt == '0') keypnt++;
				if	(toupper(*keypnt) == 'X') keypnt++;
				sscanf(keypnt," %x ",&tkey);
				if	((tkey & 0xff00ff00) == 0x52004800)
				{	int servernum = (((tkey >> 16) & 0xff) - 0x56);
					int segmentnum = tkey & 0xff;
					printf(" %d/%d", servernum, segmentnum);
				}
			}
			printf("\n");
		}
	}
	if (first_line) printf("\n");
}				


void
print_node(ps_t *tps)
{	static int level = -1;

	level++;
	while (tps)
	{	print_this_node(level, tps);
		print_node(tps->head_child);
		tps=tps->next_sib;
	}
	level--;
}

		
void
main()
{	ps_t *tps=NULL;
	int	tint;
	char 	buffer[200];
	char	*tpnt;
	FILE	*ps_fd;
	FILE    *ipcs_fd;

	if	((ps_fd = popen("ps -el","r")) == NULL)
	{	perror("can not start ps -el\n");
		exit(1);
	}
	

	fgets(buffer, sizeof(buffer),ps_fd);
	while (!feof(ps_fd))
	{	if	(fgets(buffer, sizeof(buffer), ps_fd))
		{	if	((int)strlen(buffer) > 30)
			{	tps = allocate_ps_node();
			 	sscanf(buffer,"%*s %*s %*s %i %i", &(tps->pid), &(tps->ppid));
				tpnt = buffer;
				while (*tpnt) tpnt++;
				if	(*(--tpnt) == '\n') *(tpnt--) = '\0';
				while ((*tpnt <= ' ') && (tpnt-- > buffer));
				while ((*tpnt > ' ') && (tpnt-- > buffer));
				tpnt++;
				if	(!(tps->command = (char*)malloc(strlen(tpnt)+1)))
				{	PERROR("malloc of command");
				}
				strcpy(tps->command,tpnt);
				insert_ps_node(tps);
			}
		}
	}

	pclose(ps_fd);

	if	((ipcs_fd = popen("ipcs -pm","r")) == NULL)
	{	perror("Can not issue \"ipcs -pm\"");
		exit(1);
	}

	fgets(buffer,sizeof(buffer),ipcs_fd);
	while (!feof(ipcs_fd))
	{	char  fld1[40];
		char  fld2[40];
		char  fld3[40];

		if	(fgets(buffer,sizeof(buffer),ipcs_fd))
		{	if	((int)strlen(buffer) > 30)
			{	sscanf(buffer,"%s %*s %s %*s %*s %*s %s",fld1, fld2, fld3);
				if	(!strcmp(fld1,"m"))
				{	init_shm_node((pid_t)atol(fld3),fld2);
				}
			}
		}
	}
	pclose(ipcs_fd);

	


	for	(tps = pshead; tps; tps=tps->next)
	{	if	(tps->pid) link_to_parent(tps);
		else first_ps = tps;
	}

	spaceing= max_depth(first_ps);

	printf("List of processes\n");
	print_heading();
		
	print_node(first_ps);

	if	(orphan_head)
	{	spaceing = max_depth(orphan_head);
		printf("Orphans\n");
		print_heading();
		print_node(orphan_head);
	}

}	

