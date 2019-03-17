/***************************************************
 *
 *    Mike's File I/O Routines
 *
 *    Copywrite 1995 by Mike Reetz
 *
 *    Not to be used commercially without this copywrite message.
 *    No claim is made as to the appropriateness of this software.
 *    Use at your own risk.  No waranty is expressed or implied.
 *
 *
 *    ###############################################################
 *
 *
 *    This is a library of file I/O routines modeled after those provided
 *    in most std C environments.  It is suitable for inclusion in compiled
 *    and interpreted 4GL (via a custom runner).
 *    
 *    See the man page file_io.man for more info.
 *    
 *    Here is a list of functions and their args:
 *    
 *    openfile(charstr filename, int file_flags) RETURNING int file_descriptor
 *    closefile(int file_descriptor) RETURNING int error_num
 *    
 *    readchar(int file_descriptor) RETURNING int error_num, char character_read
 *    readline(int file_descriptor) RETURNING int error_num, charstr line_read
 *    
 *    writechar(int file_descriptor, char char_to_write) RETURNING int error_num
 *    writeline(int file_descriptor, charstr line_to_write, int str_length, int add_newline)
 *    	RETURNING int error_num
 *    
 *    tmpfilename(charstr temp_dir_name, charstr tempfile_name_prefix) 
 *    	RETURNING int error_num, charstr temporary_filename
 *    
 *    getprocid() RETURNING int pid
 *    
 *    getpprocid() RETURNING int ppid
 *    
 *    deletefile(charstr filename_to_delete) RETURNING int error_num
 *
 *    statfile(charstr filename_to_stat) 
 *	RETURNING int error_num, 
 *		  charstr owner_name,
 *		  charstr group_name,
 *		  charstr mode_string,			Ex: 664
 *		  long file_size,
 *		  int file_type,			Ex: FT_PLAINFILE, FT_DIRECTORY, etc.
 *		  charstr last_access_time,		Ex: "1994-12-31 23:59:59"
 *		  charstr last_modification_time,	Ex: "1994-12-31 23:59:59"
 *		  charstr last_status_change_time	Ex: "1994-12-31 23:59:59"
 *    
 *    createfile(charstr filename_to_create) RETURNING int error_num
 *
 *    purgefile(charstr filename_to_purge) RETURNING int error_num
 *	(Has a problem....)
 *
 *    fileseek(int file_descriptor, long offset, int origin) RETURNING int error_num
 *
 *    renamefile(charstr orig_file_name, charstr new_file_name) RETURNING int error_num
 *
 *    filetell(int file_descriptor) RETURNING long offset
 *
 *   Mike Reetz (miker) 2/3/94
 *
 *   Rev 1.1
 *	Second version.  All routines done now.
 *
 *   Rev 1.0
 *	Initial version.  Not all routines done.
 *
 ***************************************************/

#include "global_defs.h"

#include <stdio.h>
#include <fcntl.h>
#include <sys/mode.h>
#include <errno.h>
#include <string.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <pwd.h>		/* Password stuff */
#include <grp.h>		/* Password stuff */

extern int errno;
extern char *sys_errlist[];
extern int sys_nerr;

/***************************************************
 *
 *
 ***************************************************/
int openfile(num_args)
int num_args;
	{
	   /* num_args is the number of args from the
	    *  4gl program....should be 2 in this case
	    */
	   
	   char filename[1024];
	   int file_descriptor;
	   int filename_len;
	   int filemode;
	   int fileoflag;
	   
	   if (num_args != 2)  {
    		 retint(WRG_NUMBER_PARMS);
		 return(1);
	   }
	   /* Pop in reverse order */
	   
	   /* Pop oflag flags */
	   popint(&fileoflag);
	   switch (fileoflag)  {
		    case OPENNOMATTERWHAT:
		      fileoflag = (O_CREAT | O_RDWR);
		      break;
		    case OPENIFNOTEXISTS:
		      fileoflag = (O_CREAT | O_EXCL | O_RDWR);
		      break;
		    case OPENIFEXISTS:
		      fileoflag = (O_RDWR);
		      break;
		    case OPENTRUNCATE:
		      fileoflag = (O_TRUNC | O_RDWR);
		      break;
		    case OPENAPPEND:
		      fileoflag = (O_APPEND | O_RDWR);
		      break;
		    case OPENREADONLY:
		      fileoflag = (O_RDONLY);
		      break;
		    default:
		      retint(OPENARGERROR);
		      return(1);
	
	   }
	   
	   /* Pop File name */
	   popquote(filename, 1023);

	   rm_trailing_ws(filename);
	   
	   /* Try to open file */
		 file_descriptor = open(filename, fileoflag, S_IRUSR | S_IWUSR | S_IRGRP | S_IWGRP | S_IROTH | S_IWOTH);
	   
	   retint(file_descriptor);
	   
	   return(1);
	}

/***************************************************
 *
 *
 ***************************************************/
int readchar(num_args)
int num_args;
	{
	   /* num_args should be 1 */
	   
	   int file_descriptor;
	   char char_read[2];
	   int ret_code;
	   
	   char_read[0] = NULL;
	 
	   if (num_args != 1)  {
		 retint(WRG_NUMBER_PARMS);
		 retquote(char_read);
		 return(2);
	   }
	   
	   /* Pop file descritor */
	   popint(&file_descriptor);
	   
	   /* Read a char */
	   ret_code = read(file_descriptor, char_read, 1);
	   
	   char_read[1] = NULL;        /* NULL terminate char_read */
	   
	   /* Push ret_code */
	   if (ret_code < 0)  {
		 retint(READERROR);
	   }
	   else  {
		 if (ret_code == 0)  {
		    retint(READEOF);
		 }
		 else  {
		    retint(READOK);
		 }
	   }
   
	   /* Push the char we read */
	   retquote(char_read);
	   
	   return(2);
	}
	   
/***************************************************
 *
 *
 ***************************************************/
int readline(num_args)
int num_args;
	{
	   int file_descriptor;
	   char string_read[1024];
	   int ret_code;
	   char char_read[2];
	   int num_chars_read = 0;
	   
	   string_read[0] = NULL;
	   char_read[0] = NULL;
	   char_read[1] = NULL;

	   /* num_args should be 1 */
	   if (num_args != 1)  {
		 retint(WRG_NUMBER_PARMS);
		 retquote(char_read);
		 return(1);
	   }
	   
	   /* Pop file descriptor */
	   popint(&file_descriptor);
	   
	   /* Read a char at a time looking for NL */
	   for (;;)  {
		 ret_code = read(file_descriptor, char_read, 1);
		 switch (ret_code)  {
		    case 1:            /* read OK */
		       num_chars_read++;
		       if (num_chars_read > MAXLINELENGTH)  {
			     retint(MAXLINELENREACHED);
				retquote(string_read);
				return(2);
			  }
		       if (char_read[0] == '\012')  {
				/*  Found EOL */
				retint(READOK);
				retquote(string_read);
				return(2);
			  }
		       strncat(string_read, char_read, 1);
		       break;
		    case 0:             /* EOF */
		       retint(READEOF);
		       retquote(string_read);
		       return(2);
		       break;
		    default:            /* Error */
		       retint(READERROR);
		       retquote(string_read);
		       return(2);
		       break;
		 }
	   }
	}


/***************************************************
 *
 *
 ***************************************************/
int writechar(num_args)
int num_args;
	{
	   /* num_args should be 2 */
	   
	   char char_to_write[2];
	   int file_descriptor;
	   int ret_code;
	   
	   if (num_args != 2)  {
		 retint(WRG_NUMBER_PARMS);
		 return(1);
	   }
	   
	   /* Pop in reverse order */

	   /* Pop char to write */
	   popquote(char_to_write, 2);
	   
	   /* Pop file descriptor */
	   popint(&file_descriptor);
	   
	   char_to_write[1] = NULL;     /* NULL terminate char_to_write */
	   
	   /* Write the char */
	   ret_code = write(file_descriptor, char_to_write, 1);
	   
	   if (ret_code != 1)  {
		 retint(WRITEERROR);
	   }
	   else  {
		 retint(WRITEOK);
	   }
	   
	   return(1);
	}
	   
		 
/***************************************************
 *
 *
 ***************************************************/
int writeline(num_args)
int num_args;
	{
	   
	   int add_nl;
	   int string_length;
	   char string_to_write[1024];
	   int file_descriptor;
	   int ret_code;
	   
	   if (num_args != 4)  {
		 retint(WRG_NUMBER_PARMS);
		 return(1);
	   }
	   
	   /* Pop in reverse order */
	   
	   /* Pop add_nl */
	   popint(&add_nl);
	   
	   /* Pop string_length */
	   popint(&string_length);
	   
	   if (string_length >= 1024)  {
		 retint(MAXLINELENREACHED);
		 return(1);
	   }
	   
	   /* Pop string to write */
	   popquote(string_to_write, string_length+1);

	   /* Pop file descriptor */
	   popint(&file_descriptor);
	   
	   /* Write the string */
	   ret_code = write(file_descriptor, string_to_write, strlen(string_to_write));
	   
	   if (ret_code != strlen(string_to_write))  {
		 retint(WRITEERROR);
		 return(1);
	   }
	   
	   if (add_nl)  {
		 ret_code = write(file_descriptor, "\012", 1);
		 if (ret_code != 1)  {
		    retint(WRITEERROR);
		    return(1);
		 }
	   }
	   
	   retint(WRITEOK);
	   return(1);
	}
	  
		
		   
/***************************************************
 *
 *
 ***************************************************/
int closefile(num_args)
int num_args;
	{
	   /* num_args should be 1 */
	   
	   int file_descriptor;
	   int ret_code;
	   
	   if (num_args != 1)  {
		 retint(WRG_NUMBER_PARMS);
		 return(1);
	   }
	   
	   /* Pop file descriptor */
	   popint(&file_descriptor);
	   
	   /* Close file */
	   ret_code = close(file_descriptor);
	   
	   if (ret_code == 0)  {
		 retint(CLOSEOK);
	   }
	   else  {
		 retint(CLOSEERROR);
	   }
	   
	   return(1);
	}

/***************************************************
 *
 *
 ***************************************************/
int tmpfilename(num_args)
int num_args;
	{
	   
	   char *tmpfilename;
	   
	   char tempdir[1024];
	   char tempfilename_prefix[1024];
	   
	   char tmp_string[2];
	   tmp_string[0] = NULL;
	   tmp_string[1] = NULL;
	   
	   /* num_args should be 2 */
	   if (num_args != 2)  {
		 retint(WRG_NUMBER_PARMS);
		 retquote(tmp_string);
		 return(2);
	   }
	   
	   /* Pop prefix */
	   popquote(tempfilename_prefix, 1023);

	   rm_trailing_ws(tempfilename_prefix);
	   
	   /* Pop dir */
	   popquote(tempdir, 1023);

	   rm_trailing_ws(tempdir);
	   
	   tmpfilename = tempnam(tempdir, tempfilename_prefix);
	   
	   if (tmpfilename)  {
		 retint(TMPFILENAMEOK);
		 retquote(tmpfilename);
		 return(2);
	   }
	   else  {
		 retint(TMPFILENAMEERROR);
		 retquote(tmp_string);
		 return(2);
	   }
	}
	   
/***************************************************
 *
 *
 ***************************************************/
int getprocid()
	{
	   
	   int pid;
	   
	   pid=getpid();
	   
	   retint(pid);
	   return(1);
	   
	}
/***************************************************
 *
 *
 ***************************************************/
int getpprocid()
	{
	   int ppid;
	   
	   ppid=getppid();
	   
	   retint(ppid);
	   return(1);
	}
	   
/***************************************************
 *
 *
 ***************************************************/
int statfile(num_args)
int num_args;
    {

	char filename[1024];
	struct stat *sbuf;
	int ret_code;

	int filetype;
	long filesize;
	char filemode[11];
	char gid[25];
	char uid[25];
	char lastaccesstime[20];
	char lastmodificationtime[20];
	char laststatuschange[20];

	struct passwd *pw;
	struct group *gr;

	if (num_args != 1) {
		retint(WRG_NUMBER_PARMS);
		return(1);
	}

	/* Pop in reverse order */

	/* Pop filename to delete */
	popquote(filename, 1023);

	rm_trailing_ws(filename);

	/* Get status */
	if (stat(filename, sbuf) == -1) {
		/* either stat gave an error or it doesn't exist */
		switch (errno) {
			case ENOENT:	/* file/path doesn't exist */
				retint(FILENOTEXIST);
				break;
			case EACCES:	/* access denied to file/path */
				retint(FILEACCESSDENIED);
				break;
			default:
				retint(STATFILEERROR);
				break;
		}
		/* Other args */
		retquote("");
		retquote("");
		retquote("");
		retlong((long)0);
		retint(FT_UNKNOWN);
		retquote("");
		retquote("");
		retquote("");
		return(9);
	}

	/*  Filetype  */
	switch (sbuf->st_mode & S_IFMT)  {
		case S_IFDIR:
			filetype = FT_DIRECTORY;
			break;
		case S_IFBLK:
			filetype = FT_BLOCKSPECIAL;
			break;
		case S_IFCHR:
			filetype = FT_CHARSPECIAL;
			break;
		case S_IFREG:
			filetype = FT_PLAINFILE;
			break;
		case S_IFIFO:
			filetype = FT_FIFO;
			break;
		case S_IFLNK:
			filetype = FT_SYMLINK;
			break;
		default:
			filetype = FT_UNKNOWN;
			break;
	}

	/* File size */
	filesize = sbuf->st_size;

	/* File Mode */
	sprintf(filemode, "%o", sbuf->st_mode & 0777);

	/* Group ID */
	if ((gr = getgrgid(sbuf->st_gid)) == NULL)
		sprintf(gid, "unknown");
	else
		sprintf(gid, "%s", gr->gr_name);

	/* Owner ID */
	if ((pw = getpwuid(sbuf->st_uid)) == NULL)
		sprintf(uid, "unknown");
	else
		sprintf(uid, "%s", pw->pw_name);

	/* File time stamps */
	strftime(lastaccesstime, 20, "%Y-%m-%d %H:%M:%S", localtime(&sbuf->st_atime));
	strftime(lastmodificationtime, 20, "%Y-%m-%d %H:%M:%S", localtime(&sbuf->st_mtime));
	strftime(laststatuschange, 20, "%Y-%m-%d %H:%M:%S", localtime(&sbuf->st_ctime));


	/* Push in RETURNING order */
	retint(STATFILEOK);
	retquote(uid);
	retquote(gid);
	retquote(filemode);
	retlong(filesize);
	retint(filetype);
	retquote(lastaccesstime);
	retquote(lastmodificationtime);
	retquote(laststatuschange);
	return(9);
	   
    }
	   

/***************************************************
 *
 *
 ***************************************************/
int deletefile(num_args)
int num_args;
    {

	char filename[1024];
	int ret_code;

	if (num_args != 1) {
		retint(WRG_NUMBER_PARMS);
		return(1);
	}

	/* Pop in reverse order */

	/* Pop filename to delete */
	popquote(filename, 1023);

	rm_trailing_ws(filename);

	/* Try to delete */
	ret_code = remove(filename);

	if (ret_code == 0) {
		retint(DELETEFILEOK);
		return(1);
	}
	else {
		retint(DELETEFILEERROR);
		return(1);
	}
	   
    }  /* End deletefile */
	   
/***************************************************
 *
 *
 ***************************************************/
int createfile(num_args)
int num_args;
    {

	char filename[1024];
	int file_descriptor;
	int ret_code;

	if (num_args != 1) {
		retint(WRG_NUMBER_PARMS);
		return(1);
	}

	/* Pop in reverse order */

	/* Pop filename to create */
	popquote(filename, 1023);

	rm_trailing_ws(filename);

	/* Try to open file */
	file_descriptor = open(filename, O_CREAT | O_TRUNC | O_RDWR, S_IRUSR | S_IWUSR | S_IRGRP | S_IWGRP | S_IROTH | S_IWOTH);

	if (file_descriptor < 0) {		/* Error on open, error */
		retint(CREATEFILEERROR);
		return(1);
	}

	/* Close file now */
	ret_code = close(file_descriptor);
	   
	if (ret_code == 0)  {
		retint(CREATEFILEOK);
	}
	else  {
		retint(CREATEFILEERROR);
	}
	   
	return(1);
	   
    }
	   
/***************************************************
 *
 *
 ***************************************************/
int purgefile(num_args)
int num_args;
	{

	char filename[1024];
	int file_descriptor;
	int ret_code;
	struct stat *sbuf;
	FILE *errfile;

/* errfile = fopen("error.out", "a"); */
/* fprintf(errfile, "Entering purgefile...\n"); */

	if (num_args != 1) {
		retint(WRG_NUMBER_PARMS);
		return(1);
	}

	/* Pop in reverse order */

	/* Pop filename to pruge */
	popquote(filename, 1023);
/* fprintf(errfile, "  filename before ws strip = %s\n", filename); */

	rm_trailing_ws(filename);
/* fprintf(errfile, "  filename after ws strip = %s\n", filename); */

	/* See if file exists */
	if (stat(filename, sbuf) == -1) {
		/* either stat gave an error or it doesn't exist */
		switch (errno) {
			case ENOENT:	/* file/path doesn't exist */
				retint(FILENOTEXIST);
				break;
			case EACCES:	/* access denied to file/path */
				retint(FILEACCESSDENIED);
				break;
			default:
				retint(errno);
				break;
		}
/* fclose(errfile); */
		return(1);
	}
/* fprintf(errfile, "in purgefile...stat OK\n"); fflush(stderr); */

	/* File must exist */
	/* Try to open file */
	file_descriptor = open(filename, O_TRUNC | O_RDWR, S_IRUSR | S_IWUSR | S_IRGRP | S_IWGRP | S_IROTH | S_IWOTH);

	if (file_descriptor < 0) {		/* Error on open, error */
		/* retint(PURGEFILEERROR); */
		retint(-9999);
/* fclose(errfile); */
		return(1);
	}
/* fprintf(errfile, "in purgefile...open OK\n"); fflush(stderr); */

	/* Close file now */
	ret_code = close(file_descriptor);
	   
	if (ret_code == 0)  {
		retint(PURGEFILEOK);
	}
	else  {
		/* retint(PURGEFILEERROR); */
		retint(-99999);
	}
	   
/* fclose(errfile); */
	return(1);
	   
    }
	   
/***************************************************
 *
 *
 ***************************************************/
int fileseek(num_args)
int num_args;
    {

	int origin;
	long offset;
	int file_descriptor;

	/* num_args should be 3 */
	if (num_args != 3) {
		retint(WRG_NUMBER_PARMS);
		return(1);
	}

	/* Pop in reverse order */
	/* Pop origin */
	popint(&origin);

	/* Pop offset */
	poplong(&offset);

	/* Pop file_descriptor */
	popint(&file_descriptor);

	if (lseek(file_descriptor, (long)offset, origin) == -1L) {
		retint(FILESEEKERROR);
	}
	else {
		retint(FILESEEKOK);
	}

	return(1);
	   
    }
	   
/***************************************************
 *
 *
 ***************************************************/
int renamefile(num_args)
int num_args;
    {

	char orig_filename[1024];
	char new_filename[1024];


	/* num_args should be 2 */
	if (num_args != 2) {
		retint(WRG_NUMBER_PARMS);
		return(1);
	}

	/* Pop in reverse order */
	/* Pop new file name */
	popquote(new_filename, 1023);

	rm_trailing_ws(new_filename);

	/* Pop original file name */
	popquote(orig_filename, 1023);

	rm_trailing_ws(orig_filename);

	if (rename(orig_filename, new_filename) != 0) {
		retint(RENAMEFILEERROR);
	}
	else {
		retint(RENAMEFILEOK);
	}

	return(1);
	   
    }
	   
/***************************************************
 *
 *
 ***************************************************/
int filetell(num_args)
int num_args;
    {

	int file_descriptor;
	long offset;


    	/* num_args should be 1 */
    	if (num_args != 1) {
    		retlong(WRG_PARMS_LONG);
    		return(1);
    	}

    	/* Pop arg */
    	popint(&file_descriptor);


    	offset = tell(file_descriptor);
    	if (offset == -1L) {
    		retlong(FILETELLERROR);
    	}
    	else {
    		retlong(offset);
    	}

    	return(1);

    }



/***************************************************
 *
 *
 ***************************************************/
int rm_trailing_ws(tmpptr)
char *tmpptr;
	{

	int x;
	int ret_val;

	/* Point x to EOS */
	x = strlen(tmpptr) - 1;

	while (tmpptr[x] == 32 && x >= 0) {
		x--;
	}

	x++;

	tmpptr[x] = NULL;
}
