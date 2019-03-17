
/*  Has defines for all stuff used in the custom runner.
 *  This file must be maintained to match what is in
 *    the 4GL equivalent of this file to set these
 *    values so they can be used an evaluated on the
 *    4GL side
 */


#define WRG_NUMBER_PARMS -10
#define WRG_PARMS_LONG -10L

#define FILENOTEXIST -70
#define FILEACCESSDENIED -71

/* openfile */
#define OPENERROR -1
#define OPENARGERROR -2
#define OPENREAD 0
#define OPENWRITE 1
#define OPENREADWRITE 2
#define OPENNOMATTERWHAT 50
#define OPENIFEXISTS 51 
#define OPENIFNOTEXISTS 52 
#define OPENTRUNCATE 53
#define OPENAPPEND 54
#define OPENREADONLY 55

#define MAXLINELENGTH 1024
#define MAXLINELENREACHED -50

/* readchar, readline */
#define READERROR -1
#define READEOF 0
#define READOK 1

/* writechar, writeline */
#define WRITEERROR -1
#define WRITEOK 1

/* closefile */
#define CLOSEERROR -1
#define CLOSEOK 0

/* tmpfilename */
#define TMPFILENAMEERROR -1
#define TMPFILENAMEOK 0

/* deletefile */
#define DELETEFILEOK 0
#define DELETEFILEERROR -1

/* statfile */
#define STATFILEERROR -1
#define STATFILEOK 0
#define FT_PLAINFILE 110
#define FT_DIRECTORY 111
#define FT_BLOCKSPECIAL 112
#define FT_CHARSPECIAL 113
#define FT_FIFO 114
#define FT_SYMLINK 115
#define FT_UNKNOWN 150

/* createfile */
#define CREATEFILEOK 0
#define CREATEFILEERROR -1

/* purgefile */
#define PURGEFILEOK 0
#define PURGEFILEERROR -1

/* fileseek */
#define FILESEEKERROR -1
#define FILESEEKOK 0
#define FILE_BEGINNING SEEK_SET
#define FILE_CURRENT SEEK_CUR
#define FILE_END SEEK_END

/* renamefile */
#define RENAMEFILEERROR -1
#define RENAMEFILEOK 0

/* filetell */
#define FILETELLERROR -1L
