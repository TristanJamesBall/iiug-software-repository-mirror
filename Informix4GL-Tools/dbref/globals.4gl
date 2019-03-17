{******************************************************************************

  Project:      DBREF utility design

  Version:      @(#)globals.4gl	2.1 9/12/95

  Title:        globals.4gl   

  Abstract:     4GL program file

  Functional Description:
		Dbref package globals definitions

  Environment:  Informix SQL/4GL

  Author:       Pavel Kazenin (pavel@cso.spb.su), 20-MAR-1995

  Revision History:

  --------Name-------- -----Revision Date-----
  --------------------------Revision Description--------------------------
  Pavel Kazenin        11-SEP-1995
  - Turned to version 2.1
  - Added exit_code - code returning
  - Added args record - arguments passed out from command line
*******************************************************************************}

globals
   
   define dbname                    char(18),   # Database Name
	  tablename		    char(18),	# Table Name
	  logon                     char(8),    # loged in user name
	  SccsID                    char(64),   # SCCS string for what(1)
	  exit_code                 integer,    # code returning
	  args          record
	     d_flag		smallint,	# Database name indicator
	     l_flag             smallint,       # 'load' script wanted
	     u_flag             smallint,       # 'unload' script wanted
	     r_flag             smallint,       # 'delete' script wanted
	     e_flag             smallint,       # bad constraints list wanted
	     t_flag             smallint,       # table investigating
	     o_flag		smallint	# display | to file
			end record,

	#
	# The following globals are taken from getopt.4gl 
	#
	optind  INTEGER,        { Where we've got through list }
	argnum  INTEGER,        { Corresponds to ARGC }
	argstr  CHAR(80),       { Current argument }
	arglen  INTEGER,        { Length of current argument }
	chridx  INTEGER,        { How far through argstr we have analysed }
	no_opt  INTEGER         { Has `--' argument been read? }
	     
end globals
