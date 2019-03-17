/*
********************************************************************************
     PROGRAM:  ascii_lib.ec - Library routines for the ascii series
 DESCRIPTION:  Standard Routines for use with the ascii ec series of programs.
      AUTHOR:  Tim Schaefer, Data Design Technologies, Inc.
********************************************************************************
 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:50-04 $
      $Locker:  $
         $Log: ascii_lib.ec,v $
         Revision 1.1  1997-06-01 12:22:50-04  inxutil
         Initial revision

-----------------------------------------------------------------------------
*/

$ include "ascii_lib.h" ;
$ include "cnvt_type.h" ;

/*******************************************************************************/
int trim_db_name()
{
      int i = 0;
      int j = 0;
      int t_len = 0;

      memset(t_db_name,'\0',strlen(t_db_name));

      t_len = strlen( db_name );
      for ( i = 0 ; i <= t_len ; i++ )
          {
           if ( db_name[i] != ' ' )
              {
              t_db_name[j] = db_name[i];
              ++j ;
              }
          }
      t_db_name[j] = '\0';
}
/*******************************************************************************/
int trim_tabname( f_tabname )
$char f_tabname[19];
{
      int i = 0;
      int j = 0;
      int t_len = 0;

      memset(t_tabname,'\0',strlen(t_tabname));

      t_len = strlen( f_tabname );
      for ( i = 0 ; i <= t_len ; i++ )
          {
           if ( f_tabname[i] != ' ' )
              {
              t_tabname[j] = f_tabname[i];
              ++j ;
              }
          }
      t_tabname[j] = '\0';
}
/*******************************************************************************/
int trim_colname( colname )
$char colname[19];
{
      int i = 0;
      int j = 0;
      int t_len = 0;

      memset(t_colname,'\0',strlen(t_colname));

      t_len = strlen( colname );
      j=0;
      for ( i = 0 ; i <= t_len ; i++ )
          {
            if ( colname[i] != ' ' )
               {
               t_colname[j] = colname[i];
               ++j;
               }
          }
      t_colname[j] = '\0';
}
/*******************************************************************************/
int trim_idxname( idxname )
$char idxname[19];
{
      int i = 0;
      int j = 0;
      int t_len = 0;

      memset(t_idxname,'\0',strlen(t_idxname));

      t_len = strlen( idxname );
      j=0;
      for ( i = 0 ; i <= t_len ; i++ )
          {
            if ( idxname[i] != ' ' )
               {
               t_idxname[j] = idxname[i];
               ++j;
               }
          }
      t_idxname[j] = '\0';
}

/*******************************************************************************/
int trim_cpart( cpart )
$char cpart[19];
{
      int i = 0;
      int j = 0;
      int t_len = 0;

      memset(t_cpart,'\0',strlen(t_cpart));

      t_len = strlen( cpart );
      j=0;
      for ( i = 0 ; i <= t_len ; i++ )
          {
            if ( cpart[i] != ' ' )
               {
                 t_cpart[j] = cpart[i];
                 ++j;
               }
          }
      t_cpart[j] = '\0';
}
/*******************************************************************************/
int trim_constra( constrname )
$char constrname[19];
{
      int i = 0;
      int j = 0;
      int t_len = 0;

      memset(t_constrname,'\0',strlen(t_constrname));

      t_len = strlen( constrname );
      for ( i = 0 ; i <= t_len ; i++ )
          {
           if ( constrname[i] != ' ' )
              {
              t_constrname[j] = constrname[i];
              ++j ;
              }
          }
      t_constrname[j] = '\0';
}
/*******************************************************************************/
int prt_header( file_pointer )
FILE *file_pointer ;
{
    fprintf( file_pointer, "content-type:   text/ascii\n\n" );
}
/*******************************************************************************/
int prt_body_top( file_pointer )
FILE *file_pointer ;
{
    fprintf( stdout, "%s\n",  title_string )  ;
}
/*******************************************************************************/
int prt_trailer( file_pointer )
FILE *file_pointer ;
{
    fprintf( file_pointer, "\n");
}

