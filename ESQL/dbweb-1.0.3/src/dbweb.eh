#ifndef DBWEB_EH  /* To handle multiple includes */

	#define DBWEB_EH

	EXEC SQL include sqlhdr.h;

	EXEC SQL DEFINE DBW_NAMESIZE    128;
	EXEC SQL DEFINE DBW_USERSIZE    34;
	EXEC SQL DEFINE DBW_VIEWSIZE    64;
	EXEC SQL DEFINE DBW_TRIGSIZE    256;
	EXEC SQL DEFINE DBW_PROCSIZE    256;

	EXEC SQL DEFINE  DBW_SERV_SIZE  DBW_NAMESIZE;  /* Server    */
	EXEC SQL DEFINE  DBW_DB_SIZE    DBW_NAMESIZE;  /* Server    */
	EXEC SQL DEFINE  DBW_TABLE_SIZE DBW_NAMESIZE;  /* Table     */
	EXEC SQL DEFINE  DBW_OWNER_SIZE DBW_USERSIZE;  /* Owner     */
	EXEC SQL DEFINE  DBW_DBS_SIZE   DBW_NAMESIZE;  /* Dbspace   */
	EXEC SQL DEFINE  DBW_CON_SIZE   DBW_NAMESIZE;  /* Conntype  */

	/*
		The only global informix structure, means we do have to
		keep getting the username/passwd.  It is only required
		for the interface to SQLCMD
	*/
	EXEC SQL BEGIN DECLARE SECTION;
		char *userinfo[2];
	EXEC SQL END DECLARE SECTION;
#endif

