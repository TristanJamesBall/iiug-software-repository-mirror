#include <stdio.h>
#include "dbweb.h"

int sqlstate_err(void);

EXEC SQL include sqltypes.h;
EXEC SQL include sqlhdr.h;
EXEC SQL include datetime.h;
EXEC SQL include sqlca.h;


EXEC SQL define SUCCESS 0;
EXEC SQL define WARNING 1;
EXEC SQL define NODATA 100;
EXEC SQL define RTERROR -1;

static const char   VER_DBERR_EC_[] ="@(#)ESQL-Code dberr.ec 1.3@(#)";

void disp_err(char *sqlstmt, short errflag)
{
	int j;
	char errstr[256];

	EXEC SQL BEGIN DECLARE SECTION;
    	int exception_count;
    	char overflow[2];
    	char class_id[255];
    	char subclass_id[255];
    	char message[255];
    	int messlen;
    	char sqlstate_code[6];
    	int i;
	EXEC SQL END DECLARE SECTION;

	if(errflag==RTERROR)
	{
		html_start_page("SQL Error");
		html_title("SQL Error");
	}
	if(errflag==WARNING)
	{
		html_start_page("SQL Warning");
		html_title("SQL Warning");
	}
	
   	html_dispstr(100, sqlstmt,0);
	sprintf(errstr,"SQLSTATE: %s\n",SQLSTATE);
   	html_dispstr(100, errstr,0);
	sprintf(errstr,"SQLCODE: %d\n", (int) SQLCODE);
   	html_dispstr(100, errstr,0);
 
   	EXEC SQL get diagnostics :exception_count = NUMBER,
       	:overflow = MORE;
	sprintf(errstr,"EXCEPTIONS:  Number=%d\t", exception_count);
   	html_dispstr(100, errstr,0);

   	for(i=1;i<=exception_count;i++)
	{
		EXEC SQL get diagnostics  exception :i
			:sqlstate_code = RETURNED_SQLSTATE,
			:class_id = CLASS_ORIGIN, :subclass_id = SUBCLASS_ORIGIN,
			:message = MESSAGE_TEXT, :messlen = MESSAGE_LENGTH;
		html_tabline();
		sprintf(errstr,"EXCEPTION %d: SQLSTATE=%s\n",i,sqlstate_code);
   		html_dispstr(100, errstr,0);
		message[messlen-1] = '\0';
		sprintf(errstr,"MESSAGE TEXT: %s\n", message);
   		html_dispstr(100, errstr,0);
		j=byleng(class_id, stleng(class_id));
		class_id[j] = '\0';
		sprintf(errstr,"CLASS ORIGIN: %s\n",class_id);
   		html_dispstr(100, errstr,0);
		j = byleng(subclass_id, stleng(subclass_id));
		subclass_id[j] = '\0';
		sprintf(errstr,"SUBCLASS ORIGIN: %s\n",subclass_id);
   		html_dispstr(100, errstr,0);
	}
 
	html_stop_tab();
	html_close();
}
 
int checkit(char *sqlstmt, short errcon)
{
    int sqlerr_code=SUCCESS;
    int sqlcode;

    sqlcode=SQLCODE;  
	if(SQLCODE)
	{
		/* 
			Certain errors are treated separately
		*/
		switch(SQLCODE)
		{
			case(-387):
			case(-951):
			case(-952):
        		sqlerr_code=sqlcode;
				break;
			default:
				if(realerror()==RTERROR)
    				disp_err(sqlstmt,sqlcode);
        		sqlerr_code=sqlcode;
				if(errcon)
	 				exit(sqlerr_code);
				break;
		}
	}
    return(sqlerr_code);
}

int realerror()
{
    int err_code=RTERROR;

    if(SQLSTATE[0]=='0') 
	{
		switch(SQLSTATE[1])
		{
			case '0': /* success - return 0 */
				err_code = SUCCESS;
				break;
			case '1': /* warning - return 1 */
				err_code = WARNING;
				break;
			case '2': /* end of data - return 100 */
				err_code = NODATA;
				break;
			default: /* error - return SQLCODE */
				break;
		}
	}
	return(err_code);
}


