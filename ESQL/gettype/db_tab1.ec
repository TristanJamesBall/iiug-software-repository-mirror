#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <decimal.h>
#include <setjmp.h>
#include <signal.h>
#include <errno.h>

EXEC SQL include sqltypes;

#define LCASE(c) (isalpha(c) ? (isupper(c) ? tolower(c) : c) : c)

jmp_buf sjbuf;

#define DB 1
#define CN 2
int db_or_cn;		/* to determine whether to close or disconnect */

EXEC SQL BEGIN DECLARE SECTION;
char dbenv[81];
char server[19];
EXEC SQL END DECLARE SECTION;

char msgbuf[81];
char  large_fld[12];
char  small_fld[12];
short large_size;
short small_size;
char  dt_size[36];
char  intv_size[36];
char  hex_string[5] = "" ;
short null_size;
int   min_length;
int   max_length;
char  fld_nm[12];
short fld_size;
char  ct_str[51];
char  not_null[10];
short msize;
short nsize;
short large_lngth;
short small_lngth;

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    int from = 0;
    char *p;
    int onintr();
    long err_chk(), dspcols();

    /*
     * sqlstart establishes an implicit default connection to the
     * server specified by INFORMIXSERVER; sqlstart() should only be
     * called when there are no other connections.
     */

    sqlstart();			
    db_or_cn = DB;

    signal(SIGINT, onintr);
    from = setjmp(sjbuf);

    strcpy ( dbenv,  argv[1] ) ;

    p = strchr(dbenv,'@');

	if (p == NULL)
	    {


	    /*
	     * if the database command does not contain a server
	     * name, then open the database on the implicit default
	     * connection established by sqlstart() or on current connection.
	     */


	    EXEC SQL database :dbenv;
	    db_or_cn = DB;
	    if (err_chk("OPEN") < 0)
		exit( -1 ) ;
	    }

	else
	    {

	    /*
	     * if the database command does contain a server
	     * name, then open the database on the server specified.
	     */

	    EXEC SQL connect to :dbenv;
	    db_or_cn = CN;
	    if (err_chk("Connect to") < 0)
		exit ( -1 );

	    if (dbenv[0] == '@')
		{
		/*
		 * if ONLY the server name has been provided,
		 * we still need to ask for a database name.
		 */
		printf("\n\n\tEnter the database name: ");
		while (getans(dbenv, sizeof(dbenv)) < 0)
		    {
		    printf("\n\tIllegal name\t");
		    exit ( -1 );
		    }
		EXEC SQL database :dbenv;
		db_or_cn = CN;	/* so it will be disconnected */
		if (err_chk("OPEN") < 0)
		    exit ( -1 );
		}
	    }


    dsptbls();
    EXEC SQL disconnect all;
    exit(1);
}

/*
    The onintr() function catches SIGINT and terminates the database engine.
    It then allows the user to select another database.
*/

onintr()
{
    char ans;

    ans = ' ';
    printf("\n ***INTERRUPT *** \n");
    signal(SIGINT, onintr);
    sqlbreak();
    if (db_or_cn == DB)
	EXEC SQL close database;
    else
	EXEC SQL disconnect current;
    while(ans != 'y' && ans != 'n')
        {
	printf("\n\n\t*** Select another database? (y/n)");
	getans(&ans,1);
        }
    if(ans == 'y')
        longjmp(sjbuf,0);
    exit(1);
}

/*
    The dsptbls() function selects the tabname and tabid columns from the
    systables table and displays them. It then calls dspcols() to display
    the columns.
*/

dsptbls()
{
    EXEC SQL BEGIN DECLARE SECTION;
    char tabnm[19];
    long tabid;
    EXEC SQL END DECLARE SECTION;

    EXEC SQL declare systabs cursor for
             select tabname, tabid from systables
             order by tabname;
    EXEC SQL open systabs;
    if(err_chk("OPEN") < 0)
	return(0);
    while(1)
        {
	EXEC SQL fetch systabs into :tabnm, :tabid;
	if((err_chk("fetch")) != 0)
	    break;
	printf("\n\n\nTable Name: %s   Tabid: %d\n", tabnm, tabid);
	if(dspcols(tabid) < 0)
	    break;
	}
	printf("\n");
}

/*
    The dspcols() function accesses the syscols table to display the name,
    data type and length of each column in the table specified by tabid.
*/

long dspcols(tabid)
EXEC SQL BEGIN DECLARE SECTION;
int tabid;
EXEC SQL END DECLARE SECTION;
{
    EXEC SQL BEGIN DECLARE SECTION;
    char colname[19];
    short coltype, collength, colno;
    EXEC SQL END DECLARE SECTION;
    long ret;
    char *rtypname();

    EXEC SQL declare syscols cursor for
              select colname, coltype, collength, colno
                from syscolumns
               where tabid = :tabid
               order by colno
    ;

    EXEC SQL open syscols;

    if(err_chk("OPEN") < 0)
        exit(1);

    printf("\n\t%3s\t%-20s %-10s\n","No", "Column", "Type" );

    while(1)
        {
	EXEC SQL fetch syscols into :colname, :coltype, :collength, :colno;
	if((ret = err_chk("fetch")) != 0)
	    return(ret);
        convert_type (coltype, collength);
	
	printf("\n\t%3d\t%-20s %s", colno, colname, ct_str);
        }
/*
printf("\n\t%3d\t%-20s %-10s\t\t%d", colno, colname, rtypname(coltype),
collength);
*/
}

getans(ans, len)
char *ans;
int len;
{
    char buf[512], c;
    int n = 0;

    while((c = getchar()) != '\n')
        buf[n++] = LCASE(c);
    buf[n] = '\0';
    if(n > 1 && n >= len)
        return(-1);
    if(len <= 1)
        *ans = buf[0];
    else
	strncpy(ans, buf, len);
    return 1;
}

/*
   The err_chk() function checks the SQLSTATE status variable to see
   if an error has occurred following an SQL statement. If an error has
   occurred, err_chk executes the GET DIAGNOSTICS statement and prints
   the detail for each exception that is returned.
*/

long err_chk(s)
char *s;
{
EXEC SQL BEGIN DECLARE SECTION;
int exception_count;
char overflow[2];
int exception_num=1;
char class[255];
char subclass[255];
char message[255];
int messlen;
int rowcount;
char sqlstate[6];
int i;
EXEC SQL END DECLARE SECTION;

   if (!strncmp(SQLSTATE, "00", 2) || !strncmp(SQLSTATE,"02",2))
      {
      return(SQLCODE);
      }
   else
      {
         /*
         printf("---------------------------------");
         printf("-------------------------\n");
         printf("%s:\t SQLSTATE: %s\n",s,SQLSTATE);
         printf("SQLCODE: %d\n", SQLCODE);
         */

         EXEC SQL get diagnostics :exception_count = NUMBER,
                  :overflow = MORE;

         /*
         printf("NUMBER: %d\n", exception_count);
         printf("MORE : %s\n", overflow);
         */

         for (i = 1; i <= exception_count; i++)
             {

             EXEC SQL get diagnostics  exception :i :sqlstate =
                      RETURNED_SQLSTATE,
                      :class = CLASS_ORIGIN, :subclass = SUBCLASS_ORIGIN,
                      :message = MESSAGE_TEXT, :messlen = MESSAGE_LENGTH;

             /*
             printf("SQLSTATE: %s\n",sqlstate);
             printf("CLASS: %s\n",class);
             printf("SUBCLASS: %s\n",subclass);
             printf("TEXT: %s\n",message);
             printf("MESSLEN: %d\n",messlen);
             */
             }

         /*
          * Return the SQLCODE
         */

       return(SQLCODE);
       }
}

convert_type (coltype_num, col_length)
int  coltype_num;
int  col_length ;
{
int cnv_coltype = 0;
int cnv_collen  = 0;

  strcpy( not_null , "" ) ;

  if ( coltype_num >= 256 )
     {
      cnv_coltype = coltype_num - 256 ;
      coltype_num = cnv_coltype;
      strcpy( not_null , " NOT NULL " );
     }

  switch( coltype_num )
	{
       	case 0:
             	sprintf( ct_str, "CHAR (%d)", col_length );
		break;
       	case 1:
            	strcpy( ct_str , "SMALLINT" );
		break;
       	case 2:
            	strcpy( ct_str , "INTEGER" );
		break;
       	case 3:
            	strcpy( ct_str , "FLOAT" );
		break;
       	case 4:
            	strcpy( ct_str , "SMALLFLOAT" );
		break;
       	case 5:
            	msize = col_length / 256;
            	nsize = col_length % 256;
		if ( nsize == 255 || nsize <= 0 )
                   {
		   sprintf(ct_str , "DECIMAL (%d)", msize );
		   }
		else
		   {
		   sprintf(ct_str , "DECIMAL (%d,%d)", msize, nsize );
		   }
		break;
       	case 6:
            	strcpy( ct_str , "SERIAL" );
		break;
       	case 7:
            	strcpy( ct_str , "DATE" );
		break;
       	case 8:
            	msize = col_length / 256 ;
            	nsize = col_length % 256 ;
            	sprintf( ct_str , "MONEY (%d", msize );
            	if ( nsize != 2 )
               	{
               	strcat( ct_str, ", " );
               	strcat( ct_str, nsize );
               	}
            	strcat( ct_str , ")" );
		break;

       	case 9:
            	strcpy( ct_str , "UNDEFINED" );
		break;

       	case 10:
            	cnvrt_dt (col_length) ;
            	sprintf( ct_str , "DATETIME %s", dt_size ) ;
		break;

       	case 11:
            	strcpy ( ct_str , "BYTE" );
		break;

       	case 12:
            	strcpy ( ct_str , "TEXT" );
		break;

       	case 13:
		min_length = 0;
		max_length = 0;
  		if ( col_length >= 256 )
     		   {
      		   cnv_collen = col_length - 256 ;
      		   col_length = cnv_collen;
     		   }
            	cnvrt_varch (col_length) ;
		sprintf( ct_str , ""  );
            	if ( min_length > 0 )
                   {
            	   sprintf( ct_str , "VARCHAR(%d,%d)", max_length, min_length
);
                   }
                else
               	   {
            	   sprintf( ct_str , "VARCHAR(%d)", max_length );
               	   }
		break;

       	case 14:
            	cnvrt_intvl(col_length) ;
            	sprintf( ct_str , "INTERVAL %s", intv_size );
		break;

       default:
            	sprintf( ct_str , "UNDEFINED: %d", coltype_num );
    }

    strcat( ct_str , not_null );

}

cnvrt_dt (clngth)
long clngth;
{
  sprintf(hex_string, ""  );
  sprintf(hex_string, "%4x", clngth );

  qual_fld ('l', hex_string[2]) ;
   strcpy( large_fld, fld_nm );

  qual_fld ('s', hex_string[3]) ;
  strcpy( small_fld, fld_nm );

  strcpy( dt_size , large_fld );
  strcat( dt_size , " TO "    );
  strcat( dt_size , small_fld );
}

cnvrt_intvl (clngth)
long  clngth ;
{
  long  fld_lngth ;
  short  i;

  sprintf(hex_string, ""  );
  sprintf(hex_string, "%3x", clngth );

  qual_fld ('l', hex_string[1]) ;
   strcpy( large_fld, fld_nm );

  qual_fld ('s', hex_string[2]) ;
   strcpy( small_fld, fld_nm );

  fld_lngth = intvl_lngth(clngth);

  if ( fld_lngth > 0 )
     {
       strcpy ( large_fld , " (" );
       strcat ( large_fld , fld_lngth );
       strcat ( large_fld , ")" );
     }
   strcpy( intv_size , large_fld );
   strcat( intv_size , " TO "    );
   strcat( intv_size , small_fld );
}

cnvrt_varch (clngth)
long  clngth ;
{
  int str0;
  int str1;
  int str2;
  int str3;

  sprintf(hex_string, ""  );
  sprintf(hex_string, "%4x", clngth );

  str0 = dec_digit(hex_string[0]) ;
  str1 = dec_digit(hex_string[1]) ;
  str2 = dec_digit(hex_string[2]) ;
  str3 = dec_digit(hex_string[3]) ;

  if ( str0 > 0 )
     {
     min_length = str0 + str1 ;
     }
  else
     {
     min_length = 1 ;
     }

  max_length = clngth;
}

qual_fld (ftype, fvalue)
char ftype;
char fvalue;
{
    switch( fvalue )
	{
         case  '0':
              	strcpy ( fld_nm , "YEAR" );
              	fld_size = 4 ;
		break;

         case  '2':
              	strcpy ( fld_nm , "MONTH" );
              	fld_size = 2 ;
		break;

         case  '4':
              	strcpy ( fld_nm , "DAY" );
              	fld_size = 2 ;
		break;

         case  '6':
              	strcpy ( fld_nm , "HOUR" );
              	fld_size = 2 ;
		break;

         case  '8':
              	strcpy ( fld_nm , "MINUTE" );
              	fld_size = 2 ;
		break;

         case  'A':
         case  'a':
              	strcpy ( fld_nm , "SECOND" );
              	fld_size = 2 ;
		break;

         case  'B':
         case  'b':
              	strcpy ( fld_nm , "FRACTION (1)" );
              	fld_size = 1 ;
		break;

         case  'C':
         case  'c':
              	fld_size = 2 ;
              	if ( ftype == 'l' )
                 	{
                 	strcpy ( fld_nm , "FRACTION" );
                 	}
              	else
                 	{
                 	strcpy ( fld_nm , "FRACTION (2)" );
                 	}
		break;

         case  'D':
         case  'd':
              	strcpy ( fld_nm , "FRACTION"    );
              	fld_size = 3 ;
		break;

         case  'E':
         case  'e':
              	strcpy ( fld_nm , "FRACTION (4)" );
              	fld_size = 4 ;
		break;

         case  'F':
         case  'f':
              	strcpy ( fld_nm , "FRACTION (5)" );
              	fld_size = 5 ;
		break;

         default:
              	sprintf ( fld_nm , "uh oh:%s", fvalue );
              	fld_size = 0 ;
		break;
    }
}

intvl_lngth (clngth)
long  clngth ;
{
  long   dec_lngth      ;
  long   num_flds       ;
  long   default_lngth  ;
  long   ret_lngth      ;

  int dec_digit_1 ;
  int dec_digit_2 ;

  sprintf(hex_string, ""  );
  sprintf(hex_string, "%3x", clngth );

     dec_lngth   = atoi( hex_string[0] ) ;
     dec_digit_1 = atoi( hex_string[1] ) ;
     dec_digit_2 = atoi( hex_string[2] ) ;

     num_flds = dec_digit_2 - dec_digit_1  ;

    switch( num_flds )
	{
         case 0 :
              if ( dec_lngth == large_lngth )
                 {
                 ret_lngth = 0;
                 }
              else
                 {
                 ret_lngth = dec_lngth;
                 }
		break;

         case 1 :
              	ret_lngth = 0 ;
		break;

         case -1:
              	ret_lngth = 0 ;
		break;

         default:
              default_lngth =  (large_lngth + small_lngth) +  (num_flds - 2);
              if ( default_lngth == dec_lngth )
		 {
                 ret_lngth = 0 ;
		 }
              else
		 {
                 ret_lngth = large_lngth +  ( dec_lngth - default_lngth );
		 }
		break;
    	}

 return ( ret_lngth );

}

atolong( char s[] )
{

int i, n;

n = 0;

for ( i= 0; s[i] >= '0' && s[i] <= '9'; ++i )
    n = 10 * n + (s[i] - '0');
return n;

}

dec_digit( char_2_dig )
int char_2_dig ;
{
   int ret_int;

	switch( char_2_dig )
		{

		case 48:
			ret_int = 0;
			break;

		case 49:
			ret_int = 1;
			break;

		case 50:
			ret_int = 2;
			break;

		case 51:
			ret_int = 3;
			break;

		case 52:
			ret_int = 4;
			break;

		case 53:
			ret_int = 5;
			break;

		case 54:
			ret_int = 6;
			break;

		case 55:
			ret_int = 7;
			break;

		case 56:
			ret_int = 8;
			break;

		case 57:
			ret_int = 9;
			break;

		case 65:
		case 32:
			ret_int = 0;
			break;

		case 66:
		case 97:
			ret_int = 10;
			break;

		case 67:
		case 98:
			ret_int = 11;
			break;

		case 68:
		case 99:
			ret_int = 12;
			break;

		case 69:
		case 100:
			ret_int = 13;
			break;

		case 70:
		case 101:
			ret_int = 14;
			break;

		case 102:
			ret_int = 15;
			break;

		default:
			ret_int = char_2_dig ;
			break;
		}

	return ret_int;
}


