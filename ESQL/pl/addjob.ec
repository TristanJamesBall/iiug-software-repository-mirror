#include <stdio.h>

int main(argc, argv)
int argc;
char *argv[];
{

    EXEC SQL BEGIN DECLARE SECTION;
        char pr_proj[10];
        char pr_jobname[30];
        char pr_delim[02];
        char pr_tab[30];
        char pr_db[30];
        char pr_log[256];
        char pr_rej[256];
        char prep[500];
        long  fmt_id;
        long  map_id;
    EXEC SQL END DECLARE SECTION;

    if (argc != 6)
      {
       printf("\nInvalid # of args - found  %d\n", argc);
       printf("\nUsage: addjob PROJ# JOBNAME DELIM TAB DBASE\n");
       return -1;
      }

    strcpy(pr_proj, argv[1]);
    strcpy(pr_jobname, argv[2]);
    strcpy(pr_delim, argv[3]);
    strcpy(pr_tab, argv[4]);
    strcpy(pr_db, argv[5]);

    strcpy(pr_log, "/tmp/");
    strcat(pr_log, pr_jobname);
    strcat(pr_log, ".log");

    strcpy(pr_rej, "/tmp/");
    strcat(pr_rej, pr_jobname);
    strcat(pr_rej, ".rej");

    printf("\nDEBUG:PROJID=%s, JOBNAME=%s, DELIM=%s\n", pr_proj, 
           pr_jobname, pr_delim);
    printf("\nDEBUG:TABLE=%s, DATABASE=%s\n", pr_tab, pr_db);

    EXEC SQL connect to 'onpload';
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR CONNECTING:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }

    EXEC SQL INSERT INTO FORMATS VALUES
   (0, :pr_proj, :pr_jobname, "Delimited", "Delimited",
    "Sparcstation", "ASCII",
    0, NULL, NULL, "newline", "ASCII", :pr_delim, "ASCII", NULL, NULL,
    NULL, NULL, "N");

    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR INS FORMATS:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }

    fmt_id=sqlca.sqlerrd[1];
    printf("\nDEBUG:FORMATS SERIAL=%d\n", fmt_id);

    strcpy(prep, "select '11111111' formid, colno, colname, '1' ftype, '0' f1, '0' f2, '0' f3, '0' f4, '' f5 from ");
    strcat(prep, pr_db);
    strcat(prep, ":syscolumns c, ");
    strcat(prep, pr_db);
    strcat(prep, ":systables t where t.tabname = '");
    strcat(prep, pr_tab);
    strcat(prep, "'");
    strcat(prep, " and t.tabid = c.tabid INTO TEMP asdf;");

    printf("%s\n", prep);
    EXEC SQL PREPARE p1 FROM :prep;
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR PREP SEL INTO TEMP asdf:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }

    EXEC SQL EXECUTE p1;
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR EXEC SEL INTO TEMP asdf:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }

    EXEC SQL UPDATE asdf SET formid = :fmt_id;
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR UPDT TEMP asdf FORMID:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }

    EXEC SQL INSERT INTO formatitem SELECT * FROM asdf;
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR INS INTO FORMATITEM SELECT FROM asdf:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }

     EXEC SQL INSERT INTO maps VALUES ( :pr_proj, 0, :pr_jobname, 'Record',
                                        :pr_db, :pr_tab, NULL, :fmt_id, 'N');
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR INS INTO maps :SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }

    map_id=sqlca.sqlerrd[1];
    printf("\nDEBUG :MAP SERIAL=%d\n", map_id);

    EXEC SQL SELECT '11111111' formid, colno, colname, colname fname
FROM asdf INTO TEMP asdf1;
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR INS INTO asdf1 FROM asdf :SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }

     EXEC SQL UPDATE asdf1 SET formid = :map_id;
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR UPDT asdf1 SET formid:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }

    EXEC SQL INSERT INTO mapitem SELECT * FROM asdf1;
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR INS mapitem SELECT FROM asdf1:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }


    EXEC SQL 
      INSERT INTO session VALUES ( 'U', NULL, 'N', 0, :pr_jobname, ' ', NULL,
      :pr_jobname, :pr_jobname, NULL, NULL, NULL, NULL, NULL, 
      :pr_rej, :pr_log, :pr_proj, 
      0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 130, 1, 0, 0, 0, 0);
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR INS session:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }


    EXEC SQL disconnect current;

return 0;
}
