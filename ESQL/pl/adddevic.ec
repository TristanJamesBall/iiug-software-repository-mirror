#include <stdio.h>

int main(argc, argv)
int argc;
char *argv[];
{
 
    EXEC SQL BEGIN DECLARE SECTION;
        int count;
        char dev_name[18];
        int seq;
        char path[128];
        char prep[500];
    EXEC SQL END DECLARE SECTION;
 
    strcpy(dev_name, argv[1]);

    EXEC SQL connect to 'onpload';
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR CONNECTING:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }
 

    for(seq = 2; seq < argc; seq++)
        hpl_adddevice( dev_name, seq, argv[seq]);

    printf("\nDone adding devices\n");

    return 0;
}



int hpl_adddevice( ch_dev_name, si_seq, ch_path)
char ch_dev_name[18];
int si_seq;
char ch_path[128];
{
    EXEC SQL BEGIN DECLARE SECTION;
        int count;
        char dev_name[18];
        int seq;
        char path[128];
        char prep[500];
    EXEC SQL END DECLARE SECTION;

     strcpy(dev_name, ch_dev_name);
     strcpy(path, ch_path);
     seq = si_seq;

     count = 0;
     count = hpl_device(ch_dev_name, si_seq, ch_path);

     if ( count > 0 )
        return -239;

     EXEC SQL INSERT INTO DEVICE VALUES (:dev_name, :seq, "FILE", :path, 
                  0, 0, NULL, "N", NULL);
     
     return sqlca.sqlcode;
}


 
int hpl_device( ch_dev_name, si_seq, ch_path )
char ch_dev_name[18];
int si_seq;
char ch_path[128];
{
 
    EXEC SQL BEGIN DECLARE SECTION;
        int count;
        char dev_name[18];
        int seq;
        char path[128];
        char prep[500];
    EXEC SQL END DECLARE SECTION;
 
 
    count = 0;
    strcpy(dev_name, ch_dev_name);
    strcpy(path, ch_path);
    seq = si_seq;
 
    if(sqlca.sqlcode != 0)
     {
      printf("\nERROR CONNECTING:SQLCODE=%d\n", sqlca.sqlcode);
      return sqlca.sqlcode;
     }
 
   EXEC SQL select count(*) into :count from device where name = :dev_name
                and seq = :seq;
   if ( count == 0 )
   {
        EXEC SQL select count(*) into :count from device where name = :dev_name
                and file = :path;
    }
 
   return count;
}

