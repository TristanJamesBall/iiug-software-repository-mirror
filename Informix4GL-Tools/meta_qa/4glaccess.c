/*  @(#) 4glaccess.c 1.1.1.10 97/01/27 */

/*******************************************************************
 * Refer to fgiusr.c which is used to link these functions into    *
 * the 4gl rapid pcode runner, the executable and the debugger.    *
 *******************************************************************/

/*

C-informix 4gl interface library. - JH Sep 1993.
Added the new _file API. - MB Nov 1996.

*/


#define FGL_MAX_FILE_HANDLES 64
#include <sys/ioctl.h>
#include <sys/types.h>
#include <sys/errno.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <signal.h>
#include <math.h>
#include <fglsys.h>

/* extra definition of errno since it does not seem to get picked up automatically on Solaris*/
/* int errno ; */

/* prototype the functions */
int _run(int);
int get_my_pid(int);
int check_pid(int);
int get_tmp_name(int);
int get_env_var(int);
int open_ascii(int);
int open_ascii_a(int);
int open_ascii_w(int);
int read_ascii();
int write_ascii(int);
int close_ascii();
int open_file(int);
int read_file(int);
int write_file(int);
int close_file(int);
int getexp(int);

/* store a list of file handles which are referenced from
 * 4gl by the index.
 * static variables are initialised to null at startup.
 * Note position 0 not used.
 */
static FILE *fglhandles[FGL_MAX_FILE_HANDLES];

/*******************************************************************
 * C-language interface similar to INFORMIX's run, but doesn't     *
 * clear screen.                                                   *
 * Informix 4gl usage:                                             *
     let errcode = _run( "ls -l" )
 *******************************************************************/
_run( nargs )
int     nargs;
{
    char     cmd[3082];
    short    i;

    ibm_lib4gl_popQuotedStr(cmd,sizeof(cmd)-1);      /* 4gl arg into variable     */
    i = system( cmd );
    ibm_lib4gl_returnInt2(i);
    return(1);                  /* number of args on return stack. */
}


/*******************************************************************
 * Informix 4gl usage:                                             *
   let pid = get_my_pid()
 *******************************************************************/
get_my_pid( nargs )
    int        nargs;
{
    ibm_lib4gl_returnInt4( getpid() );
    return(1);                  /* number of args on return stack. */
}



/*******************************************************************
 * returns: process <pid> exists                                   *
   call: let i = check_pid( pid )
 *******************************************************************/
check_pid( nargs )
    int     nargs;
{
    int        kill_signal;
    int        locked_id;

    ibm_lib4gl_popInt4((int*) &locked_id );            /* 4gl arg into variable     */
    kill_signal =  kill(locked_id,SIGCONT);
    if ( (kill_signal == 0) || (errno != ESRCH) || (errno == EPERM) )
    {
        ibm_lib4gl_returnInt2( 0 );
        return 1;
    }
    ibm_lib4gl_returnInt2 (1);
    return(1);                  /* number of args on return stack. */
}


/*******************************************************************
 * Make temporary unique file name.                                *
 * Informix 4gl usage:                                             *
     let s = get_tmp_name( prefix )
 *******************************************************************/
get_tmp_name( nargs )
    int        nargs;
{
    static        start = 0;
    char        template[64];

    ibm_lib4gl_popQuotedStr( template,64 );          /* 4gl arg into variable     */
    strcpy( strstr( template," " ),"XXXXXX" );
    mktemp( template );
    ibm_lib4gl_returnQuotedStr( template );
    return(1);                  /* number of args on return stack. */
}

/*******************************************************************
 * get an environment varible's value ( $HOME)
 * INFORMIX Informix 4gl usage:
     let string = get_env_var( "HOME" )
 *******************************************************************/
get_env_var( nargs )
int nargs;
{
    char varname[33];
    char varval[128];
    char *cp;

    ibm_lib4gl_popQuotedStr(varname,32);             /* 4gl arg into variable     */
    varname[strchr(varname,' ')-varname] = '\0';
    cp=getenv(varname);
    strcpy( varval,cp);
    ibm_lib4gl_returnQuotedStr(varval);
    return(1);                  /* number of args on return stack. */
}

/*******************************************************************
 * The "ascii" functions below have been superceded by the "file"
 * functions below them.
 * They are retained here for backward compatibility.
 *******************************************************************/

FILE *f;
FILE *fw;


/*******************************************************************
 * See open_file().                                                *
 * open an ascii file for reading. NOTE: only one such file can be
 * open at a time !!!!
 * INFORMIX Informix 4gl usage:
    let errcode = open_ascii( "/txt/ascii.txt" )
 *******************************************************************/
open_ascii( nargs )
int nargs;
{
    char filename[81];
    if (nargs != 1)
    {
        fprintf(stderr,"open_ascii: needs a filename parameter\n");
        ibm_lib4gl_returnInt2(1);
    }
    else
    {
        ibm_lib4gl_popQuotedStr(filename,80);        /* 4gl arg into variable     */
        filename[strchr(filename,' ')-filename] = '\0';
        if((f = fopen(filename,"r")) == (FILE *) 0)
        {
            perror("cannot open");
            ibm_lib4gl_returnInt2(1);
        }
        else
        {
            ibm_lib4gl_returnInt2(0);
        }
    }
    return(1);                  /* number of args on return stack. */
}


/*******************************************************************
 * See open_file().                                                *
 * As for open_ascii, but opens file in write mode, without clearing.
 *******************************************************************/
open_ascii_a( nargs )
int nargs;
{
    char filename[81];
    if (nargs != 1)
    {
        fprintf(stderr,"open_ascii_a: needs a filename parameter\n");
        ibm_lib4gl_returnInt2(1);
    }
    else
    {
        ibm_lib4gl_popQuotedStr(filename,80);        /* 4gl arg into variable     */
        filename[strchr(filename,' ')-filename] = '\0';
        if((fw = fopen(filename,"a")) == (FILE *) 0)
        {
            perror("cannot open");
            ibm_lib4gl_returnInt2(1);
        }
        else
        {
            ibm_lib4gl_returnInt2(0);
        }
    }
    return(1);                  /* number of args on return stack. */
}

/* Cater for vi line length limit of 512,     */
/* NOTE: updated to 600 characters 30/05/2003 */
/* as the vi line limit no longer exists.     */
/* linefeed and null terminator.              */
#define STRING_SIZE 16384

char string[ STRING_SIZE ];


/*******************************************************************
 * See open_file().                                                *
 * As for open_ascii, but opens file in write mode, clears it.
 *******************************************************************/
open_ascii_w( nargs )
int nargs;
{
    char filename[81];
    if (nargs != 1)
    {
        fprintf(stderr,"open_ascii_w: needs a filename parameter\n");
        ibm_lib4gl_returnInt2(1);
    }
    else
    {
        ibm_lib4gl_popQuotedStr(filename,80);        /* 4gl arg into variable     */
        filename[strchr(filename,' ')-filename] = '\0';
        if((fw = fopen(filename,"w")) == (FILE *) 0)
        {
            perror("cannot open");
            ibm_lib4gl_returnInt2(1);
        }
        else
        {
            ibm_lib4gl_returnInt2(0);
        }
    }
    return(1);                  /* number of args on return stack. */
}


/*******************************************************************
 * See read_file().                                                *
 * Reads the next string from a file opened with open_ascii().     *
 * Informix 4gl usage:                                             *
      call read_ascii() returning str,ret_val
 * End of file is indicated by a '1' in ret_val
 *******************************************************************/
read_ascii()
{
    if (f == (FILE *) 0)
    {
        fprintf(stderr,"read_ascii: file not opened by open_ascii\n");
        ibm_lib4gl_returnQuotedStr("");
        ibm_lib4gl_returnInt2(2);
    }
    else
    {
        if (fgets(string,STRING_SIZE,f) == NULL)
        {
            ibm_lib4gl_returnQuotedStr("");
            ibm_lib4gl_returnInt2(1);
        }
        else
        {
            char    *c = string + strlen( string ) - 1;

            while( *c == '\n' || *c == '\r' ) { *c = '\0'; c--; }
            ibm_lib4gl_returnQuotedStr(string);
            ibm_lib4gl_returnInt2(0);
        }
    }
    return(2);                  /* number of args on return stack. */
}


/*******************************************************************
 * See write_file().                                               *
 * Writes to ascii file opened with open_ascii_w()                 *
 * Informix 4gl usage:                                             *
     call write_ascii( string,length-1 ) returning ret_val
 * Ret_val is set to 1 on write failure.
 *******************************************************************/
write_ascii( nargs )
    int nargs;
{
    short len;
    ibm_lib4gl_popInt2(&len);                        /* 4gl arg into variable     */
    ibm_lib4gl_popQuotedStr(string,STRING_SIZE);     /* 4gl arg into variable     */
    string[len]='\0';
    if (fw == (FILE *) 0)
    {
        fprintf(stderr,"write_ascii: file not open\n");
        ibm_lib4gl_returnInt2(2);
    }
    else
    {
        if (fwrite(string,1,len,fw) != len)
        {
            ibm_lib4gl_returnInt2(1);
        }
        else
        {
            ibm_lib4gl_returnInt2(0);
        }
    }
    return(1);                  /* number of args on return stack. */
}


/*******************************************************************
 * See close_file().                                               *
 * Close the ascii file.                                           *
 * Informix 4gl usage:                                             *
    call close_ascii()
 *******************************************************************/
close_ascii()
{
    fclose(f);
    fclose(fw);
    return(0);                  /* number of args on return stack. */
}

/*******************************************************************
 * See close_file().                                               *
 * Close the ascii write file.                                     *
 * Informix 4gl usage:                                             *
    call close_ascii()
 *******************************************************************/
close_ascii_w()
{
    fclose(fw);
    return(0);                  /* number of args on return stack. */
}


/********************** NEW FLAT FILE FUNCTIONS ********************
 * These functions supercede the old _ascii functions which are
 * limited to ONE READ and ONE WRITE file.
 *
 * These functions provide a simple mapping between the
 * standard "C" function call level interface or (API).
 *
 * The major difference is the file handle from the OPEN, which must
 * be stored and passed back every time to a READ, WRITE or CLOSE.
 *******************************************************************/

/*******************************************************************
 * Strip trailing white space from a string
 * Internal to this compilation unit only.
 *******************************************************************/
static
void strip_spaces(char *str)
{    int    i=strlen(str)-1;

    while(i>=0 && str[i]==' ')
        str[i--]='\0';
    }

FILE *_handle;

/*******************************************************************
 * open an ascii file for "r"eading, "a"ppending or "w"riting.
 * NOTE: This function returns the <handle> which is required by the
 *       write and and read functions
 * INFORMIX Informix 4gl usage:
    let contracts = open_file( "/txt/ascii.txt", "r" )
    if contracts = 0 then
        display "error: no contracts file handle"
    end if
 *******************************************************************/
open_file( nargs )
int nargs;
{
    char filename[80];
    char mode_[4];
    int  i;

    if (nargs != 2)
    {
        fprintf(stderr,"open_file() parameters: filename, mode [rwa]\n");
        ibm_lib4gl_returnInt2(1);
    }
    else
    {
        ibm_lib4gl_popVarChar(mode_,4);            /*4gl arg into variable. Last*/
        ibm_lib4gl_popVarChar(filename,80);        /* one on = first one off.   */

        strip_spaces(mode_);         /* Get rid of trailing spaces */
        strip_spaces(filename);      /* Get rid of trailing spaces */
/*
fprintf(stdout, "debug 1\n" );
fprintf(stdout, "filename: %s mode_: %s\n", filename, mode_);
*/
        if((_handle = fopen(filename,mode_)) == (FILE *) 0L)
        {
            perror("cannot open file");
            ibm_lib4gl_returnInt4(0L);
        }
        else
        {
			int i;
			for (i=1; i<FGL_MAX_FILE_HANDLES; i++) 
			{
				if (fglhandles[i] == NULL) 
				{
					break;
				}
			}
			if (i<FGL_MAX_FILE_HANDLES)
			{
				fglhandles[i] = _handle;
				ibm_lib4gl_returnInt4(i+1);
			} 
			else
			{
				printf("Open failed: Max open files exceeded (%d)\n", FGL_MAX_FILE_HANDLES);
				ibm_lib4gl_returnInt4(0);
			}
        }
/*
fprintf(stdout, "debug 2\n" );
fprintf(stdout, "_handle: %d \n", _handle);
*/
    }
    return(1);                  /* number of args on return stack. */
} /* open_file( nargs ) */


/*******************************************************************
 * Reads the next line from a file handle opened with open_file(). *
 * Informix 4gl usage:                                             *
    call read_file( contracts ) returning str, eof
    case eof
        when 0
            exit case
        when 1
            display "end of contracts file encountered"
        when 2
            display "contracts file is not open"
        when 3
            display "parameter count mismatch"
        otherwise
            display "unknown error reading contracts: ", eof
    end case
 *******************************************************************/
read_file( nargs )
int nargs;
{
    if (nargs != 1)                   /* Check number of arguments */
    {
        fprintf(stderr,"read_file() params: handle\n");
        ibm_lib4gl_returnQuotedStr("");
        ibm_lib4gl_returnInt2(3);
    }
    else
    {
		int i=0;
        ibm_lib4gl_popInt4((int*) &i );          /* 4gl arg into variable     */
		i--;
		if (i>=0 && i<FGL_MAX_FILE_HANDLES)
		{
			_handle = fglhandles[i];
		}
		else
		{
			_handle = NULL;
			fprintf(stderr,"read_file() params: handle\n");
			ibm_lib4gl_returnQuotedStr("");
			ibm_lib4gl_returnInt2(3);
		}

        if (_handle == NULL)
        {
            fprintf(stderr,"read_file(): not open\n");
            ibm_lib4gl_returnQuotedStr("");
            ibm_lib4gl_returnInt2(2);
        }
        else
        {
            if (fgets(string,STRING_SIZE,_handle) == NULL)
            {
                ibm_lib4gl_returnQuotedStr("");
                ibm_lib4gl_returnInt2(1);
            }
            else
            {
                /* Replace trailing newline or carriage return with a null */
                int    i=strlen(string)-1;

            	/* fprintf(stderr,"read.fgets(string)=`%s'\n",string); */
                while(i>=0 && (string[i]=='\n' || string[i]=='\r'))
                    string[i--]='\0';
            	/* fprintf(stderr,"read.string2=`%s'\n",string); */

                ibm_lib4gl_returnQuotedStr(string);
                ibm_lib4gl_returnInt2(0);
            }
        }
    }
    return(2);                 /* number of args on return stack. */
} /* read_file( nargs ) */


/******************************************************************
 * Writes to a file opened with open_file( <handle> )             *
 * Informix 4gl usage 1:                                          *
    if write_file( string,contracts ) != 0 then
        display "contract file write error"
    end if

 * Informix 4gl usage 2:                                          *
    case write_file( string,contracts )
        when 1
            display "error: contract file write failed."
        when 2
            display "error: contract file not open."
        when 3
            display "error: contract file parameter count."
    end case
 ******************************************************************/
write_file( nargs )
int nargs;
{
    short len;
    if (nargs != 2)                  /* Check arguments           */
    {
        fprintf(stderr,"write_file() params: string, handle\n");
        ibm_lib4gl_returnInt2(3);
    }
    else
    {
		int i = 0;
        ibm_lib4gl_popInt4((int*) &i );         /* Pop 4gl arg into variable */
		i--;
		_handle = NULL;

		/* Fetch the handle out of the static array */
		if (i>=0 && i<FGL_MAX_FILE_HANDLES)
		{
			_handle = fglhandles[i];
		}
		if (_handle == NULL)
		{
			_handle = NULL;
			fprintf(stderr,"write_file() invalid handle)\n");
			ibm_lib4gl_returnInt2(2);
			return(1);
		}
        ibm_lib4gl_popVarChar(string,STRING_SIZE-1);/* Null terminated. Padded */
		/*fprintf(stderr, "write.string1=`%s'\n",string);*/
        if (_handle == (FILE *) 0)
        {
            fprintf(stderr,"write_file(): not open\n");
            ibm_lib4gl_returnInt2(2);
        }
        else
        {
            strip_spaces(string);
			/*fprintf(stderr, "write.string2=`%s'\n",string);*/
            len=strlen(string);
            /*
            fprintf(stdout, "debug 3\n" );
            fprintf(stdout, "_handle: %d string: %s len: %d\n", _handle, string, len);
            */
            if (len >= STRING_SIZE-1)
            {
                len = STRING_SIZE-2; /* Truncate to fit limit     */
            }
            string[len] = '\n';      /* Insert linefeed           */
            string[len+1] = '\0';    /* Terminate with null again */
            if (fwrite(string,1,len+1,_handle) != len+1)
            {
                ibm_lib4gl_returnInt2(1);
            }
            else
            {
                ibm_lib4gl_returnInt2(0);
            }
        }
    }
    return(1);                 /* Number of args on return stack. */
} /* write_file( nargs ) */


/******************************************************************
 * Close the file attached to <handle>.                           *
 * Informix 4gl usage:                                            *
    if close_file( contracts ) != 0 then
        display "error: couldn't close contracts file"
    end if
 ******************************************************************/
close_file( nargs )
int nargs;
{
    long err_;
    if (nargs != 1)                  /* Check arguments           */
    {
        fprintf(stderr,"close_file() params: handle\n");
        ibm_lib4gl_returnInt4( 1 );
    }
    else
    {
		int i=0;
        ibm_lib4gl_popInt4((int*) &i );         /* pop 4gl arg into variable */
		i--;
		_handle = NULL;
		if (i>=0 && i<FGL_MAX_FILE_HANDLES)
		{
			_handle = fglhandles[i];
			fglhandles[i] = NULL;
		}
        ibm_lib4gl_returnInt4( fclose(_handle) );
    }
    return(1);                 /* number of args on return stack. */
} /* close_file( nargs ) */


/******************************************************************
 * Purpose: Raise a number <i> to a power <j>                     *
 * Informix 4gl usage:                                            *
    let cubed_val = getexp( val,3 )
 ******************************************************************/
getexp( nargs )
int nargs;
{
	double i, j ,k;
	popdub(&i);
	popdub(&j);
	k=pow(j,i);
/*	fprintf(stdout,"K: %10.14f\n", k); */
	retdub(&k);
	return(1);
}


/****************************** EOF *******************************/
