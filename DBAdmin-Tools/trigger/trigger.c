#include <stdio.h>
#include <unistd.h>
#include <time.h>
 
 
#define PGSIZE 2048
#define PERROR(x) {perror((x)); exit(1);}
typedef struct msg_trigger {
        struct msg_trigger *next;
		time_t last_time;
		int	   count;
        char    *msg;
        } msg_t;

char  	errmsg[200]; 
char    *msgpath=NULL;
char	*command=NULL;

/*
****************************************************************************
*                                                                          *
*   usage()                                                                *
*                                                                          *
****************************************************************************
*/
void
usage()
{
	printf("\nsniffer -f file -c command trigger_string ...\n");
	printf("\tthis program will tail the end of a file\n");
	printf("\tand if a certain message string is added \n");
	printf("\twill trigger the execution of a command\n");
}


/*
*************************************************************************
*                                                                       *
*  int get_next_msg_line(char *linebuffer)                              *
*                                                                       *
*      purpose:      read the next line from the informix message       *
*                    log file into linebuffer                           *
*                                                                       *
*      parms passed: char *linebuffer - buffer to hold next line        *
*                                                                       *
*************************************************************************
*/

int  
get_next_msg_line(char *linebuffer)
{   static FILE *msgfd = NULL;
    static char iobuffer[PGSIZE];
    static int      amt_read;
    static  int     last_byte_read;
    static  char    *chpnt;
    static  char    *endpnt;

/*-------------------------------------------------------------------+
**                                                                   + 
**  First time logic - open the file and prime the buffers           +
**                                                                   +
**-------------------------------------------------------------------+
*/

    if  (msgfd == NULL)
    {   if  ((msgfd = fopen(msgpath,"r")) == NULL)
        {   PERROR(msgpath);
        }
        fseek(msgfd,-PGSIZE,SEEK_END);      /* position at last page of file */ 
        last_byte_read = ftell(msgfd);      /* find where I'm at */

        amt_read = fread(iobuffer,sizeof(char),PGSIZE,msgfd);
        last_byte_read += amt_read;         /* update file position */
        endpnt = iobuffer+amt_read;         /* point to end of data read */
        for (chpnt=iobuffer;                /* find a carriage return */
             *chpnt != '\n' && chpnt < endpnt; chpnt++); } chpnt++;  
    while (*chpnt != '\n')
    {   
        if  (chpnt >= endpnt)               /* time to read more from disk?*/ 
        {   do                              /* yep */
            {   int loc;
    
                fseek(msgfd,                /* position into file */
                      last_byte_read,
                      SEEK_SET);
                loc = ftell(msgfd);         /* save where I'm at */

                amt_read = fread(iobuffer,  /* read page size */
                                 sizeof(char),
                                 PGSIZE,msgfd);
                if  (amt_read)              /* did I ready anything? */
                {   last_byte_read += amt_read;
                    chpnt = iobuffer;
                    endpnt = iobuffer+amt_read;
                }
                else
                {   sleep(1);              /* Nope - time to sleep */
                }
            }   while (amt_read == 0);
        }
        *(linebuffer++) = *(chpnt++);       /* move next character to buffer*/
    }
    *linebuffer = '\0';                     /* and make a string of it */
    return 0;
}
        


                

/*
****************************************************
*                                                  *
*     main()                                       *
*                                                  *
****************************************************
*/      
 
int     
main(int nparm, char *parm[])
{       
        int     tnum;
        FILE    *pin;
        char    buffer[200];
        char    cmd[80];
        msg_t   *msg_head = NULL;
        msg_t   *msg_tail = NULL;
        msg_t   *tmsg;

        if  (nparm == 1)
        {   usage();
            return 0;
        }
 
        for (tnum = 1; tnum < nparm; tnum++)
        {   if  (!strcmp(parm[tnum],"-f"))
            {   msgpath = parm[++tnum];
            }
            else
            if  (!strcmp(parm[tnum],"-"))
            {   usage();
                return 0;
            }
            else
            if  (!strcmp(parm[tnum],"-c"))
            {   command = parm[++tnum];
            }
            else
            {   tmsg = (msg_t*)malloc(sizeof(msg_t));
                if  (tmsg == NULL)
                {   PERROR("can not allocate msg_t buffer");
                }
                tmsg->next = NULL;
				tmsg->last_time = 0;
				tmsg->count = 3;
                tmsg->msg = (char*) malloc(strlen(parm[tnum])+1);
                if  (tmsg->msg == NULL)
                {   PERROR("can not allocate message buffer");
                }
                strcpy(tmsg->msg,parm[tnum]);
                if  (msg_head == NULL)
                    msg_head = tmsg;
                else msg_tail->next = tmsg;
                msg_tail = tmsg;
            }   
        }
	
	if	(!msg_head || !msgpath || !command)
	{	usage();
		return(1);
	}	
 
    
    for (;;)
    {   get_next_msg_line(buffer);
        for (tmsg = msg_head; tmsg != NULL; tmsg = tmsg->next)
        {   if  ((tmsg->count) && strstr(buffer,tmsg->msg))
            {   time_t current_time = time(NULL);
				if	((current_time - tmsg->last_time) > 300)
				{	if	(system(command) < 0)
					{	sprintf(errmsg,"system(%s)",command);
						perror(errmsg);
					}
					tmsg->last_time = current_time;
					tmsg->count--;
					break;
				}
            }
        }
    }
}
