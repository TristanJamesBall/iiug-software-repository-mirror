DATABASE sysmaster
GLOBALS

DEFINE gr_systables          RECORD LIKE systables.*
DEFINE gr_syscolumns         RECORD  LIKE syscolumns.*

DEFINE gr_syschecks          RECORD
       tabname              CHAR(18),
       constrname           CHAR(18),
       checktext            CHAR(512)
END RECORD

DEFINE gr_sysindexes         RECORD LIKE sysindexes.*
    
END GLOBALS

# This is kind of a catch-all/Do-all Record
DEFINE V RECORD
  tabid         INTEGER,
  owner         CHAR(8),
  tabname       CHAR(18),
  idxname       CHAR(18),
  tabtype       CHAR(15), 
  sequence      SMALLINT,
  colname       CHAR(18),
  colType       CHAR(10),
  collength     INTEGER,
  colScale      INTEGER,
  AllowNull     CHAR(01),
  SplType       CHAR(20),
  TheDefault    LIKE SYSDEFAULTS.DEFAULT
END RECORD 

DEFINE CmdLine      CHAR(256)
DEFINE idxname      CHAR(18)
DEFINE newIdx       INTEGER
DEFINE tabname      LIKE  SYSTABLES.TABNAME
DEFINE owner        LIKE  SYSTABLES.OWNER
DEFINE MaxCols      INTEGER
DEFINE serverName   LIKE sysconfig.cf_original

DEFINE rootDir      CHAR(256)
DEFINE curDir       CHAR(512)
DEFINE serverDir    CHAR(256)
DEFINE config_page  CHAR(256)


DEFINE buildAll     SMALLINT
DEFINE dbs          ARRAY[100] of RECORD LIKE sysdatabases.*
DEFINE theDB        CHAR(20)
DEFINE dbidx        INTEGER
DEFINE dbCount      INTEGER

DEFINE td_Count     INTEGER
DEFINE cd_Count     INTEGER
DEFINE tbDesc       CHAR(256)
DEFINE colDesc      CHAR(256)

#############################################################
#############################################################
MAIN

WHENEVER ERROR CONTINUE

LET rootDir = fgl_getenv("PWD")
LET buildAll = 1

IF ProcessArgs() = 1
THEN
  CALL displayUsage()
  EXIT PROGRAM
END IF

CALL Main_Loop()

END MAIN

#############################################################
#############################################################
FUNCTION Main_Loop()
DEFINE DBHtml     CHAR(256)
DEFINE errMsg     CHAR(256)
DEFINE tblCount   INTEGER

# Get the name of the current server
SELECT cf_effective INTO serverName
FROM sysconfig
WHERE cf_name = "DBSERVERNAME"

DISPLAY "Building Pages for Server : ", serverName CLIPPED

LET serverDir = rootDir CLIPPED, "/", serverName CLIPPED
LET dbidx = 1
LET MaxCols = 4

# Create the a directory for the current server
LET CmdLine = "mkdir -p ", serverDir CLIPPED
RUN CmdLine

# Create the Directory that will hold all the databases for the server
LET curDir = serverDir CLIPPED, "/Databases/"
LET CmdLine = "mkdir  ", curDir CLIPPED
RUN CmdLine

# DBHtml will be the main page that references the databases
LET DBHtml = serverDir CLIPPED, "/DBNames.html"
START REPORT dbIndex TO DBhtmL

#Build a couple Misc pages - BlankPage and InfmxTypes
CALL BuildMiscPages()

# Build the server specific pages - currently only Config.html
CALL BuildServerPage()

# Query sysdatabases for a list of databases being managed by this server
# I do not include the sysmaster database in this list of databases
CALL GetDatabases()

# Process Each database found. 
# dbCount is actually one greater than the number of databases found.
WHILE dbidx < dbCount
  # Open a connection to the database
  DATABASE dbs[dbidx].name
  # Verify that we can connect to the database
  IF SQLCA.SQLCODE = 0 
  THEN
    # Add the database name to the html table of databases in DBNames.html
    LET tblCount = 0
    SELECT COUNT(*) INTO tblCount
    FROM systables
    WHERE tabid > 99
    OUTPUT TO REPORT dbIndex(dbs[dbidx].*, tblCount, 0)
    DISPLAY "Building pages for database : ", dbs[dbidx].name CLIPPED
    # Create the directories for the current database pages
    LET CmdLine = "rm -rf ", curDir CLIPPED, dbs[dbidx].name CLIPPED
    RUN CmdLine
    LET CmdLine = "mkdir  ", curDir CLIPPED, dbs[dbidx].name CLIPPED
    RUN CmdLine
    LET CmdLIne = "mkdir  ", curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Procedures"
    RUN CmdLine
    LET CmdLIne = "mkdir  ", curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Tables"
    RUN CmdLine
    LET CmdLIne = "mkdir  ", curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Triggers"
    RUN CmdLine
    LET CmdLIne = "mkdir  ", curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Views"
    RUN CmdLine

    CALL PrepSqls()        # Prepare the SQLs for this database
    CALL BuildFrameSet()   # Build the main database page
    CALL BuildOwnersList() # build the owners list page
    CALL BuildProcsPages() # Build the html pages containing all procedures
    CALL BuildTrigsPages() # Build the html pages for all the triggers
    CALL BuildViewPages()
    CALL BuildTablePages() # Now with all that out of the way, build the table pages.

    DISPLAY "Completed building pages for ", dbs[dbidx].name CLIPPED
    DISPLAY ""
    CLOSE DATABASE         # Close the current database and move to the next one.
  ELSE   # If I could not connect to the database display a message indicating why
    OUTPUT TO REPORT dbIndex(dbs[dbidx].*, 0, 1)
    LET errMsg = ERR_GET(SQLCA.SQLCODE)
    DISPLAY "Cannot build pages for database : ", dbs[dbidx].name CLIPPED
    DISPLAY errMsg CLIPPED
  END IF
  LET dbidx = dbidx + 1
END WHILE 

FINISH REPORT dbIndex

END FUNCTION


###########################################
###########################################
FUNCTION ProcessArgs()
DEFINE argCount  SMALLINT
DEFINE theArg    CHAR(64)
DEFINE idx       SMALLINT
DEFINE aFound    SMALLINT
DEFINE dFound    SMALLINT

LET argCount = NUM_ARGS()
LET aFound = 0
LET dFound = 0

FOR idx = 1 TO argCount
  LET theArg = ARG_VAL(idx)
  CASE theArg
    WHEN "-a"               # Process All Databases 
      LET aFound = 1
      IF dFound = 1
      THEN
        RETURN 1
      ELSE
        LET buildAll = 1
      END IF
    WHEN "-d"               # Process only the indicated database
      LET dFound = 1
      IF aFound = 1
      THEN
        RETURN 1
      ELSE
        LET idx = idx + 1
        LET theDB = ARG_VAL(idx)
        LET buildAll = 0
      END IF
    WHEN "-p"               # Declare a directory for the top of the heirarchy
      LET idx = idx + 1
      LET rootDir = ARG_VAL(idx)
      LET CmdLine = "mkdir ", rootDir CLIPPED
      RUN CmdLine
    WHEN "-h"               # Display the help/usage screen
        RETURN 1
  END CASE
END FOR

RETURN 0
END FUNCTION

###########################################
###########################################
FUNCTION displayUsage()
DISPLAY " "
DISPLAY "USAGE"
DISPLAY "	infmx2html [-a|-d dbName] [-p pathname] [-h]"
DISPLAY "WHERE "
DISPLAY "		-a	Build pages for ALL databases."
DISPLAY "		-d	Build pages for selected database dbName."
DISPLAY "		-p      Set base directory to pathname."
DISPLAY "		-h      Display this help screen."
DISPLAY " "
DISPLAY "  Options -a & -d are mutually exclusive and will cause program"
DISPLAY "  to abort without producing any pages."
DISPLAY " "
DISPLAY "  Default is to build pages for ALL databases off the current directory"
DISPLAY " "
END FUNCTION

###########################################
###########################################
FUNCTION BuildServerPage()
DEFINE config       RECORD LIKE sysconfig.*
DEFINE sql_stmt     CHAR(256)

# Build a page containing the original/CURRENT/default configurations
LET config_page = serverDir CLIPPED, "/Config.html"
START REPORT configPage TO config_page

LET sql_stmt = "SELECT * ",
               " FROM sysconfig ",
               " ORDER BY cf_name "
PREPARE cfg_prep FROM sql_stmt
DECLARE cfg_curs CURSOR FOR cfg_prep

FOREACH cfg_curs INTO config.*
  OUTPUT TO REPORT configPage(config.*)
END FOREACH
FINISH REPORT configPage

END FUNCTION

###########################################
###########################################
FUNCTION GetDatabases()
DEFINE sql_stmt      CHAR(256)

LET dbCount = 1

LET sql_stmt = "SELECT * ",
               " FROM sysdatabases",
               " WHERE name != 'sysmaster'",
               " ORDER BY name "

PREPARE db_prep FROM sql_stmt
DECLARE db_curs CURSOR FOR db_prep

LET sql_stmt = "SELECT * ",
               " FROM sysdatabases",
               " WHERE name = ?"

PREPARE db2_prep FROM sql_stmt
DECLARE db2_curs CURSOR FOR db2_prep

IF buildALL = 1
THEN
  FOREACH db_curs INTO dbs[dbCount].*
    LET dbCount = dbCount + 1
    IF dbCount > 90
    THEN
      EXIT FOREACH
    END IF
  END FOREACH
ELSE
  OPEN db2_curs USING theDB
  FETCH db2_curs INTO dbs[dbCount].*
  CLOSE db2_curs
  LET dbCount = 2
END IF

END FUNCTION

###########################################
###########################################
FUNCTION BuildMiscPages()
DEFINE BlankFile    CHAR(256)
DEFINE TypesFile    CHAR(256)

LET BlankFile = rootDir CLIPPED, "/BlankPage.html"
START REPORT BlankPage TO BlankFile
OUTPUT TO REPORT BlankPage()
FINISH REPORT BlankPage

LET TypesFile = rootDir CLIPPED, "/InfmxTypes.html"
START REPORT DataTypes TO TypesFile
OUTPUT TO REPORT DataTypes()
FINISH REPORT DataTypes
END FUNCTION

###########################################
###########################################
FUNCTION PrepSqls()
DEFINE sql_stmt CHAR(1000)

DISPLAY "Preparing cursors"

# This cursor will retreive a list of owners and how many
# Tables the owner owns
LET sql_stmt = "SELECT owner, count(*) ",
               " FROM 'informix'.systables ",
               " WHERE tabid > 99 ",
               " GROUP BY owner ",
               " ORDER BY owner "

PREPARE OwnerStmt FROM sql_stmt
DECLARE OwnerCurs SCROLL CURSOR FOR OwnerStmt

# This cursor will retreive a list of tables owned by the 'owner'
#
LET sql_stmt = "SELECT * ",
               " FROM 'informix'.systables ",
               " WHERE tabid > 99 ",
               " AND tabtype = 'T' ",
               " AND owner = ? ",
               " ORDER BY tabname "

PREPARE OwnerTablesStmt FROM sql_stmt
DECLARE OwnersTableCurs CURSOR FOR OwnerTablesStmt


  # This cursor will retrieve all database  tables 
  # It WILL NOT return the informix system tables

LET sql_stmt = "SELECT *  ",
               "FROM 'informix'.systables ",
               " WHERE tabid > 99 ",
               " AND tabtype = 'T' ",
               " ORDER BY owner, tabtype, tabname"

PREPARE SysStmt FROM sql_stmt
DECLARE SysTab SCROLL CURSOR FOR SysStmt

LET sql_stmt = "SELECT a.tabname, a.owner, b.seqno, b.viewtext  ",
               " FROM 'informix'.systables a, ",
               "     'informix'.sysviews b ",
               " WHERE a.tabid > 99 ",
               " AND a.tabtype = 'V' ",
               " AND b.tabid = a.tabid ",
               " ORDER BY a.tabname, b.seqno"

PREPARE ViewStmt FROM sql_stmt
DECLARE ViewTab SCROLL CURSOR FOR ViewStmt

LET sql_stmt = "SELECT * ",
          "FROM 'informix'.SYSINDEXES ",
        "WHERE TABID  = ? "

PREPARE SysIndexStmt FROM sql_stmt
DECLARE SysIndex SCROLL CURSOR FOR SysIndexStmt


LET sql_stmt = "SELECT * ",
               "FROM 'informix'.SYSCOLUMNS ",
               "WHERE TABID = ? ",
               "ORDER BY COLNO "

PREPARE ColStmt FROM sql_stmt
DECLARE ColTab SCROLL CURSOR FOR ColStmt

LET sql_stmt = "SELECT c.owner, c.tabname ", 
               "FROM 'informix'.sysconstraints a, ",
               "     'informix'.sysreferences b, ",
               "     'informix'.systables c ",
               "WHERE a.tabid = ? ",
               "AND  a.constrid = b.constrid ",
               "AND  b.ptabid = c.tabid "

PREPARE ParentStmt FROM sql_stmt
DECLARE ParentCurs CURSOR FOR ParentStmt

LET sql_stmt = "SELECT c.owner, c.tabname ", 
               "FROM 'informix'.sysconstraints a, ",
               "     'informix'.sysreferences b, ",
               "     'informix'.systables c ",
               "WHERE b.ptabid = ? ",
               "AND  a.constrid = b.constrid ",
               "AND  c.tabid = a.tabid "

PREPARE ChildStmt FROM sql_stmt
DECLARE ChildCurs CURSOR FOR ChildStmt

LET sql_stmt = "SELECT c.tabname, b.constrname, a.seqno, a.checktext",
               " FROM syschecks a,",
               "      sysconstraints b,",
               "      systables c",
               " WHERE c.tabid = ? ",
               "   AND b.tabid = c.tabid",
               "   AND a.constrid = b.constrid",
               "   AND a.type = 'T'",
               "   AND b.constrtype = 'C' ",
               " ORDER BY 1, 2, 3"
PREPARE CheckStmt FROM sql_stmt
DECLARE CheckCurs CURSOR FOR CheckStmt

LET sql_stmt = "SELECT type, default ",
               "FROM 'informix'.SYSDEFAULTS ",
               "WHERE TABID = ? ",
               "  AND colno = ? "

PREPARE DefltStmt FROM sql_stmt
DECLARE DefltCurs CURSOR FOR DefltStmt

SELECT COUNT(*) INTO td_Count
  FROM systables
  WHERE tabname = "tabdefs"

IF td_Count = 1
THEN
  LET sql_stmt = "SELECT desc ",
                 "FROM tabdefs ",
                 "WHERE tabname = ? ",
                 "AND owner = ?"
ELSE # The second query is only here to fool the program 
  LET sql_stmt = "SELECT null ",
                 "FROM systables ",
                 "WHERE tabname = ? ",
                 "  AND owner = ? "
END IF
  PREPARE td_prep FROM sql_stmt
  DECLARE td_curs CURSOR FOR td_prep

SELECT COUNT(*) INTO cd_Count
  FROM systables
  WHERE tabname = "coldefs"

IF cd_Count = 1
THEN
  LET sql_stmt = "SELECT desc ",
                 " FROM coldefs ",
                 " WHERE tabname = ? ",
                 "   AND owner = ? ",
                 "   AND colname = ? "
ELSE # The second query is only here to fool the program 
  LET sql_stmt = "SELECT null ",
                 "  FROM syscolumns a, systables b ",
                 " WHERE b.tabid = a.tabid ",
                 "   AND b.tabname = ? ",
                 "   AND b.owner = ? ",
                 "   AND a.colname = ? "
END IF
PREPARE cd_prep FROM sql_stmt
DECLARE cd_curs CURSOR FOR td_prep


END FUNCTION


####################################################
# This function will define the file names and build
# a set of pages containing Frames to navigate through
# the pages yet to be build.
####################################################
FUNCTION BuildFrameSet()
DEFINE DataBaseFile CHAR(256)
DEFINE ProcFile     CHAR(256)
DEFINE TrigFile     CHAR(256)
DEFINE TypeFile     CHAR(256)
DEFINE TableFile    CHAR(256)
DEFINE DBNavFile    CHAR(256)
DEFINE ViewFile     CHAR(256)

DISPLAY "Building Framesets"

LET DataBaseFile = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Database.html"
LET DBNavFile    = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/DBNavBar.html"
LET ProcFile     = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Procedures.html"
LET TrigFile     = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Triggers.html"
LET ViewFile     = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Views.html"
LET TableFile    = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Tables.html"

START REPORT DataBaseFrames TO DataBaseFile
OUTPUT TO REPORT DataBaseFrames()
FINISH REPORT DataBaseFrames

START REPORT DBNav TO DBNavFile
OUTPUT TO REPORT DBNav()
FINISH REPORT DBNav

START REPORT ProcFrames TO ProcFile
OUTPUT TO REPORT ProcFrames()
FINISH REPORT ProcFrames

START REPORT TrigFrames TO TrigFile
OUTPUT TO REPORT TrigFrames()
FINISH REPORT TrigFrames

START REPORT ViewFrames TO ViewFile
OUTPUT TO REPORT ViewFrames()
FINISH REPORT ViewFrames

START REPORT TableFrames TO TableFile
OUTPUT TO REPORT TableFrames()
FINISH REPORT TableFrames


END FUNCTION

####################################################
# This function will build a list of table owners with
# Links to an HTML page containing an index of tables
# Owned by the owner
####################################################
FUNCTION BuildOwnersList()
DEFINE OwnerHtml   CHAR(256)
DEFINE theOwner    CHAR(8)
DEFINE theQty      INTEGER

DISPLAY "Building List Of Owners"
LET OwnerHtml = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/OwnerList.html"

START REPORT OwnersIndex TO  OwnerHtml
FOREACH OwnerCurs INTO theOwner, theQty
  OUTPUT TO REPORT OwnersIndex(theOwner, theQty)
  CALL BuildABCIndex(theOwner)
  CALL BuildHtmlIndex(TheOwner)
END FOREACH

FINISH REPORT OwnersIndex

END FUNCTION

####################################################
# This function will build an indexed, table of 
# contents for the database pages.
####################################################
FUNCTION BuildHtmlIndex(TheOwner)
DEFINE theOwner     CHAR(8)
DEFINE CurChar      CHAR(1)
DEFINE TheHtmlPage  CHAR(256)
DEFINE idx          INTEGER

LET CurChar = ' '
LET idx = 0
LET TheHtmlPage = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/", TheOwner CLIPPED, "TablesIndex.html"

START REPORT OwnerTableIndex TO TheHtmlPage

OPEN OwnersTableCurs USING TheOwner
FETCH OwnersTableCurs INTO gr_systables.* 
WHILE SQLCA.SQLCODE = 0 
  LET v.tabid    = gr_systables.tabid

  LET v.tabname  = UPSHIFT(gr_systables.tabname)
  LET v.tabtype  = TABTYPE(gr_systables.tabtype)
  LET CurChar = v.tabname[1]

  OUTPUT TO REPORT OwnerTableIndex(TheOwner, CurChar, v.tabname)

  FETCH OwnersTableCurs INTO gr_systables.* 

END WHILE

CLOSE OwnersTableCurs
FINISH REPORT OwnerTableIndex

END FUNCTION

###############################################################
# Build the individual HTML pages
# Each page will contain 4 html tables
#  1st the Indexs that the tables uses
#  2nd if found the parents and Children of the table
#  3rd if found a table containing CHECKS and the text
#  4rd the table definition itself
###############################################################
FUNCTION BuildTablePages()
DEFINE HTMLName   CHAR(256)
DEFINE PgCntr     INTEGER

DISPLAY "Building Tables Pages"
LET PgCntr = 0

  FOREACH SysTab INTO gr_systables.*
    LET PgCntr = PgCntr + 1
    LET v.tabid    = gr_systables.tabid
    LET v.tabname  = UPSHIFT(gr_systables.tabname)
    LET v.tabtype  = TABTYPE(gr_systables.tabtype)
    LET v.owner    = gr_systables.owner

    LET HTMLName = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Tables/", v.owner CLIPPED, v.tabname CLIPPED, ".html"
    START REPORT html TO  HTMLName
  
    CALL GetIndexes()
    CALL GetParentChild()
    CALL GetChecks()
    IF td_Count = 1
    THEN
      INITIALIZE tbDesc TO null
      CALL GetTBDesc()
      OUTPUT TO REPORT html(v.*, 4)
    END IF

    # GET Columns Data
    OPEN ColTab USING gr_systables.tabid
    FETCH ColTab INTO gr_syscolumns.*
    WHILE SQLCA.SQLCODE = 0
      LET v.sequence = gr_syscolumns.colno
      LET v.colname  = gr_syscolumns.colname
      CALL Col_Type(gr_syscolumns.collength, gr_syscolumns.coltype)
                 RETURNING v.coltype,v.collength,v.colscale,v.allownull, v.SplType
  
      CALL GetDefaults() RETURNING v.TheDefault

      IF cd_Count = 1
      THEN
        INITIALIZE colDesc TO null
        CALL GetColDesc()
      END IF
  
      OUTPUT TO REPORT html(v.*, 2)
      
      FETCH ColTab INTO gr_syscolumns.*
    END WHILE
    CLOSE ColTab
    FINISH REPORT html
  END FOREACH

DISPLAY "Built ", PgCntr USING "<<<<<<&", " Table Pages"

END FUNCTION 

############################################################
############################################################
FUNCTION BuildViewPages()
DEFINE tabname     LIKE 'informix'.systables.tabname
DEFINE seqno       LIKE 'informix'.sysviews.seqno
DEFINE owner       LIKE 'informix'.systables.owner
DEFINE l_tabname     LIKE 'informix'.systables.tabname
DEFINE l_owner       LIKE 'informix'.systables.owner
DEFINE ViewPage    CHAR(256)
DEFINE ViewList    CHAR(256)
DEFINE Viewtext    LIKE 'informix'.sysviews.viewtext
DEFINE VText       CHAR(1000)
DEFINE Reformatted  CHAR(3000)
DEFINE vidx        INTEGER
DEFINE l_stat      INTEGER

INITIALIZE Reformatted TO NULL
INITIALIZE ViewText TO NULL
INITIALIZE VText TO NULL
DISPLAY "Building Views Pages"
LET l_stat = 0
LET ViewList = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/ViewIndex.html"
START REPORT ViewIndexRpt TO ViewList

OPEN ViewTab 
FETCH ViewTab INTO l_tabname, l_owner, seqno, VText

LET l_stat = SQLCA.SQLCODE
#DISPLAY "View Found : ", l_tabname CLIPPED
#DISPLAY "1 ViewText ", VText CLIPPED

IF l_stat != 0
THEN
  LET l_tabname = "None Found"
  LET l_owner = "N/A"
END IF

OUTPUT TO REPORT ViewIndexRpt(l_tabname, l_owner)
  WHILE l_stat = 0
    FETCH ViewTab INTO tabname, owner, seqno, ViewText
    LET l_stat = SQLCA.SQLCODE

    IF l_stat = 0
    THEN
      #DISPLAY "2 ViewText ", ViewText CLIPPED
      # If we got here we have now performed 2 FETCHS Successfully
      IF seqno = 0
      THEN
        OUTPUT TO REPORT ViewIndexRpt(l_tabname, l_owner)
        LET ViewPage = curDir CLIPPED, dbs[dbidx].name CLIPPED, '/Views/', 
                   l_owner CLIPPED, UPSHIFT(l_tabname) CLIPPED, '.html'
        START REPORT theView TO ViewPage

        #DISPLAY "1 Calling Reformat with <", VText CLIPPED, ">"

        LET Reformatted = Reformat(VText)

        OUTPUT TO REPORT theView(l_tabname, l_owner, Reformatted)
        FINISH REPORT theView

        INITIALIZE Reformatted TO NULL
        INITIALIZE VText TO NULL
        LET l_tabname = tabname
        LET l_owner = owner
        LET VText = ViewText CLIPPED
        INITIALIZE ViewText TO NULL
      ELSE
        LET VText = VText CLIPPED, ViewText
      END IF
    ELSE
      LET ViewPage = curDir CLIPPED, dbs[dbidx].name CLIPPED, '/Views/', 
                   l_owner CLIPPED, UPSHIFT(l_tabname) CLIPPED, '.html'
      START REPORT theView TO ViewPage
      #DISPLAY "seqno = ", seqno USING "&&&"
      #DISPLAY "2 Calling Reformat with <", VText CLIPPED, ">"
      LET Reformatted = Reformat(VText)
      OUTPUT TO REPORT theView(l_tabname, l_owner, Reformatted)
      INITIALIZE Reformatted TO NULL
      INITIALIZE ViewText TO NULL
      INITIALIZE VText TO NULL
      FINISH REPORT theView
    END IF
  END WHILE

CLOSE ViewTab
FINISH REPORT ViewIndexRpt

END FUNCTION
  

############################################################
############################################################
FUNCTION Reformat(theText)
DEFINE theText    CHAR(2048)
DEFINE rText      CHAR(3000)
DEFINE i          INTEGER
DEFINE theWord    CHAR(128)
DEFINE endWord    SMALLINT
DEFINE startParen SMALLINT
DEFINE endParen   SMALLINT
DEFINE inParen   SMALLINT
DEFINE isOwner    SMALLINT
DEFINE tableNext  SMALLINT
DEFINE isFrom     SMALLINT
DEFINE isDone     SMALLINT
DEFINE owner      CHAR(8)
DEFINE tbl        CHAR(18)
DEFINE isDot      SMALLINT
DEFINE isTable    SMALLINT
DEFINE dspChar    CHAR(1)
DEFINE afterDot   SMALLINT
DEFINE isView     SMALLINT
DEFINE isSelect   SMALLINT 
DEFINE isProcedure SMALLINT

LET endWord = 0
LET startParen = 0
LET endParen = 0
LET inParen = 0
LET isOwner = 0
LET tableNext = 0
LET isFrom = 0
LET isDone = 0
LET isDot = 0
LET isTable = 0
LET afterDot = 0
LET isView = 0
LET isSelect = 0
LET isProcedure = 0

INITIALIZE theWord TO NULL
INITIALIZE rText TO NULL
LET rText = "<DIR>"

FOR i = 1 to LENGTH(theText)
  IF startParen = 1
  THEN
    LET inParen = 1
    LET startParen = 0
  END IF
  CASE theText[i]
    WHEN '('
      LET endWord = 1
      LET startParen = 1
    WHEN ')'
      LET endWord = 1  
      LET endParen = 1
      LET inParen = 0
    WHEN ' '
      LET endWord = 1
    WHEN '"'
      LET endWord = 1
      IF isOwner = 0
      THEN
        LET isOwner = 1
      END IF
    WHEN ';'
      LET isDone = 1
      LET endWord = 1
    WHEN ','
      LET endWord = 1
    WHEN '.'
      LET isDot = 1
      LET endWord = 1
    OTHERWISE 
      LET endWord = 0
      IF tableNext = 1
      THEN
        LET tableNext = 0
        LET isTable = 1
      END IF
      LET theWord = theWord CLIPPED, theText[i]
  END CASE
  IF endWord = 1
  THEN
    LET dspChar = theText[i]
    # I found that informix will return the view statement in lowercase regardless
    # of whether or not I use UPPER CASE or lower when I write it.
    CASE theWord 
      WHEN 'create'
        LET theWord = '<FONT color="990000">CREATE</FONT>'
      WHEN 'view'
        LET theWord = '<FONT color="990000"> VIEW</FONT>'
        LET isView = 1
      WHEN 'as'
        LET theWord = '<BR><FONT color="990000">AS</FONT><BR>'
      WHEN 'select'
        LET theWord = '<BR><FONT color="990000">SELECT</FONT><DIR>'
        LET isSelect = 1
      WHEN 'unique'
        LET theWord = '<FONT color="990000"> UNIQUE</FONT>'
        LET isSelect = 0
      WHEN 'distinct'
        LET theWord = '<FONT color="990000"> DISTINCT</FONT>'
        LET isSelect = 0
      WHEN 'from'
        LET theWord = '</DIR><FONT color="990000"> <BR>FROM</FONT> '
        LET isSelect = 0
      WHEN 'where'
        LET theWord = '<BR><FONT color="990000">WHERE</FONT>'
        LET isSelect = 0
      WHEN 'and'
        LET theWord = ',<BR><FONT color="990000">AND</FONT>'
        LET isSelect = 0
      WHEN 'or'
        LET theWord = ',<BR><FONT color="990000">OR</FONT>'
        LET isSelect = 0
      WHEN 'union'
        LET theWord = '<BR><FONT color="990000">UNION</FONT><BR>'
        LET isSelect = 0
      WHEN 'group'
        LET theWord = '<BR><FONT color="336600"> GROUP</FONT>'
        LET isSelect = 0
      WHEN 'with'
        LET theWord = '<BR><FONT color="336600"> WITH</FONT>'
        LET isSelect = 0
      WHEN 'check'
        LET theWord = '<FONT color="336600"> CHECK</FONT>'
        LET isSelect = 0
      WHEN 'option'
        LET theWord = '<FONT color="336600"> OPTION</FONT>'
        LET isSelect = 0
      WHEN 'order'
        LET theWord = '<BR><FONT color="336600"> ORDER</FONT>'
        LET isSelect = 0
      WHEN 'by'
        LET theWord = '<FONT color="336600"> BY</FONT>'
        LET isSelect = 0
    END CASE
    CASE
      WHEN isOwner = 1
        LET owner = theWord CLIPPED
        LET theWord = ''
        LET isOwner = 0
        LET tableNext = 1
      WHEN isTable = 1 AND isDot = 0
        LET isTable = 0
        LET tbl = UPSHIFT(theWord)
        IF isView = 1                # If this table is a view I do not want to try to add a link to it.
        THEN
          LET rText = rText CLIPPED, ' "', owner CLIPPED, '".', theWord CLIPPED
          LET isView = 0
        ELSE
          LET rText = rText CLIPPED, 
                      ' <a href="../Tables/', owner CLIPPED, tbl CLIPPED, 
                      '.html" TARGET="',tbl CLIPPED, '">"', owner CLIPPED, '".', theWord CLIPPED, '</a> '
        END IF
        LET theWord = ''
        LET isTable = 0
        LET afterDot = 0
      WHEN isDot = 1
        IF tableNext = 0
        THEN
          LET rText = rText CLIPPED,  " ", theWord CLIPPED, "."
        END IF
        LET theWord = ''
        LET isDot = 0
        LET afterDot = 1
      WHEN startParen = 1
        LET rtext = rText CLIPPED, " ", theWord CLIPPED, "<DIR>(<BR>"
        LET theWord = ''
      WHEN inParen = 1
        LET rtext = rText CLIPPED, ' <FONT color="FFCC00">', theWord CLIPPED, "</FONT>, <BR>"
        LET theWord = ''
      WHEN endParen = 1
        LET rtext = rText CLIPPED, ' <FONT color="FFCC00">', theWord CLIPPED, "</FONT><BR>)</DIR>"
        LET theWord = ''
        LET endParen = 0
      WHEN isSelect AND theText[i,i] = ','
        LET rText = rText CLIPPED, theWord CLIPPED, ',<BR>'
      OTHERWISE
        IF afterDot = 1
        THEN
          LET rText = rText CLIPPED, theWord CLIPPED
          LET afterDot = 0
        ELSE
          LET rText = rText CLIPPED, " ", theWord CLIPPED
        END IF
        LET theWord = ''
    END CASE
  END IF
END FOR

LET rText = rText CLIPPED, "</DIR>"
RETURN rText

END FUNCTION



############################################################
############################################################
FUNCTION GetTBDesc()

OPEN td_curs USING gr_systables.tabid, gr_systables.owner
FETCH td_curs INTO tbDesc

IF SQLCA.SQLCODE <> 0
THEN
  LET tbDesc = "No Description Found"
END IF

CLOSE td_curs

END FUNCTION

############################################################
############################################################
FUNCTION GetColDesc()

OPEN cd_curs USING gr_systables.tabid, gr_systables.owner, gr_syscolumns.colname
FETCH cd_curs INTO colDesc

IF SQLCA.SQLCODE <> 0
THEN
  LET colDesc = "No Description Found"
END IF

CLOSE cd_curs

END FUNCTION

############################################################
############################################################
FUNCTION BuildABCIndex(Owner)
DEFINE Owner     CHAR(8)
DEFINE TheChars  CHAR(26)
DEFINE  idx      INTEGER
DEFINE TheChar  CHAR(1)
DEFINE OutHTML   CHAR(256)

LET OutHTML = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/", Owner CLIPPED, "_Index.html"

LET TheChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

  START REPORT OwnerABCIndex TO OutHTML
  FOR idx = 1 TO 26
    LET TheChar = TheChars[idx]
    OUTPUT TO REPORT OwnerABCIndex(Owner, TheChar)
  END FOR
  FINISH REPORT OwnerABCIndex

END FUNCTION
 


############################################################
############################################################
FUNCTION GetParentChild()
DEFINE Parent LIKE SYSTABLES.tabname
DEFINE l_stat INTEGER

  LET NewIdx = 0
  OUTPUT TO REPORT html(v.*, 0)
  OPEN ParentCurs USING v.tabid
  FETCH ParentCurs  INTO owner, tabname
  LET l_stat = SQLCA.SQLCODE
  IF l_stat = 100 THEN
    LET NewIdx = 4      # No Parent Tables Found
    OUTPUT TO REPORT html(v.*, 0)
  END IF
  LET NewIdx = 2
  WHILE l_stat = 0
    OUTPUT TO REPORT html(v.*, 0)
    FETCH ParentCurs INTO owner, tabname
    LET l_stat = SQLCA.SQLCODE
  END WHILE
  CLOSE ParentCurs
  LET NewIdx = 3

  LET NewIdx = 1
  OUTPUT TO REPORT html(v.*, 0)
  OPEN ChildCurs USING v.tabid
  FETCH ChildCurs INTO owner, tabname
  LET l_stat = SQLCA.SQLCODE
  IF l_stat = 100 THEN
    LET NewIdx = 5      # No Child Tables Found
    OUTPUT TO REPORT html(v.*, 0)
  END IF
  LET NewIdx = 2
  WHILE l_stat = 0
    OUTPUT TO REPORT html(v.*, 0)
    FETCH ChildCurs INTO owner, tabname
    LET l_stat = SQLCA.SQLCODE
  END WHILE
  CLOSE ChildCurs
END FUNCTION
  
############################################################
############################################################
FUNCTION getIndexes()
DEFINE IdxType CHAR(1)

  OPEN SysIndex USING v.tabid
  FETCH SysIndex INTO gr_sysindexes.*

  WHILE SQLCA.SQLCODE = 0 
        LET newIdx = 1

  LET v.tabid    = gr_sysindexes.tabid
                { Get the table usage description }
                
  LET v.idxname  = UPSHIFT(gr_sysindexes.idxname)
  LET v.tabtype  = TABTYPE(gr_sysindexes.idxtype)
  { Part1 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part1) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 01
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF
                LET newIdx = 0

  { Part2 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part2) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence =02 
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF

  { Part3 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part3) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 03
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF

  { Part4 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part4) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 04
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF

  { Part5 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part5) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 05
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF

  { Part6 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part6) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 06
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF

  { Part7 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part7) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 07
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF

  { Part8 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part8) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 08
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF
  { Part9 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part9) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 09
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF
  { Part10 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part10) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 10
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF
  { Part11 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part11) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 11
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF
  { Part12 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part12) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 12
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF
  { Part13 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part13) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 13
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF
  { Part14 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part14) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 14
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF
  { Part15 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part15) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 15
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF
  { Part16 }
         CALL GET_COL(gr_sysindexes.tabid,
        gr_sysindexes.part16) RETURNING STATUS
  IF STATUS = 0 THEN
   LET v.sequence = 16
          LET v.colname  = gr_syscolumns.colname
                        OUTPUT TO REPORT html(v.*, 1)
  END IF
    FETCH SysIndex INTO gr_sysindexes.*


  END WHILE
  LET v.idxname = " "
  CLOSE SysIndex
END FUNCTION

############################################################
############################################################
FUNCTION GetChecks()
DEFINE l_stat INTEGER
DEFINE tabname CHAR(18)
DEFINE constrname CHAR(18)
DEFINE chktext CHAR(1024)
DEFINE seqno   INTEGER

LET l_stat = 0
  OPEN CheckCurs USING v.tabid
  FETCH CheckCurs INTO gr_syschecks.tabname, gr_syschecks.constrname,
                       seqno, gr_syschecks.checktext
  LET l_stat = SQLCA.SQLCODE
  WHILE l_stat = 0
    FETCH CheckCurs INTO tabname, constrname, seqno, chktext
    LET l_stat = SQLCA.SQLCODE
    IF l_stat = 0
    THEN 
      # If we got here we have now performed 2 FETCHS Successfully 
      IF seqno = 0 
      THEN
        OUTPUT TO REPORT html(v.*, 3)
        LET gr_syschecks.tabname = tabname
        LET gr_syschecks.constrname = constrname
        LET gr_syschecks.checktext = chktext
      ELSE
        LET gr_syschecks.checktext = gr_syschecks.checktext CLIPPED, chktext CLIPPED
      END IF
    ELSE
      OUTPUT TO REPORT html(v.*, 3)
    END IF
  END WHILE
  CLOSE CheckCurs
END FUNCTION
    
    
############################################################
############################################################
FUNCTION GetDefaults()
DEFINE TheType LIKE SYSDEFAULTS.TYPE
DEFINE TheDefault LIKE SYSDEFAULTS.DEFAULT
DEFINE tempVal LIKE SYSDEFAULTS.DEFAULT
DEFINE tVal LIKE SYSDEFAULTS.DEFAULT
DEFINE idx INTEGER
DEFINE val_start SMALLINT

LET val_start = 0

      OPEN DefltCurs USING v.tabid, gr_syscolumns.colno
      FETCH DefltCurs INTO TheType, TheDefault
      IF SQLCA.SQLCODE != 0 THEN
        LET TheDefault = "No Default Value"
        RETURN TheDefault
      END IF
      CLOSE DefltCurs

      CASE TheType
        WHEN 'U' LET TheDefault = 'USER DEFAULT VALUE'
        WHEN 'C' LET TheDefault = 'The CURRENT DataTime'
        WHEN 'N' LET TheDefault = 'NULL'
        WHEN 'T' LET TheDefault = 'TODAY'
        WHEN 'S' LET TheDefault = 'DBSERVERNAME'
        WHEN 'L' 
          LET tVal = TheDefault CLIPPED
          INITIALIZE tempVal TO NULL
          IF v.coltype != "CHAR"
          THEN
           FOR idx = 1 TO LENGTH(tVal)
             IF tVal[idx] = " " AND val_start = 0
             THEN 
               LET val_start = 1
               CONTINUE FOR
             END IF
             IF val_start > 0 AND (tVal[idx] < " " OR tVal[idx] > "~")
             THEN 
               EXIT FOR
             END IF
             IF val_start > 0
             THEN
               LET tempVal[val_start] = tVal[idx]
               LET val_start = val_start + 1
             END IF
           END FOR
           LET TheDefault = tempVal CLIPPED
         END IF
      END CASE

RETURN TheDefault
END FUNCTION
        

############################################################
############################################################
{ Return ColType, IsNull,Length, Scale for Decimals or Money Values }
FUNCTION Col_Type(pcollen,Arg)
DEFINE pcollen,               {Coll Length Sent via parameter}
       Arg        INTEGER ,
       TypeReturn CHAR(10),   {ColType}
       Allow_Null CHAR(01),   {IsNull }
       LenReturn  INTEGER,    {Length }
       ScaReturn  INTEGER     {Scale  }
DEFINE TheType CHAR(20)
DEFINE TheLargest  CHAR(12)

DEFINE TheSmallest CHAR(12)
DEFINE TheLength   INTEGER
DEFINE LargestQ    INTEGER
DEFINE SmallestQ   INTEGER

LET TheLength = pcollen / 256
LET LargestQ = (pcollen MOD 256) / 16
LET SmallestQ = (pcollen MOD 256) MOD 16
LET TheType = ' '

	
  { Calculate IS NULL }
  IF Arg >= 256 THEN
  LET Allow_Null = 'N'
  LET Arg = Arg - 256
  ELSE
  LET Allow_Null = 'Y'
  END IF

  LET ScaReturn = 0
            LET LenReturn = pcollen 

  { Calculate ColType }
  CASE Arg
    WHEN 0  LET TypeReturn = 'CHAR      '
    WHEN 1  LET TypeReturn = 'SMALLINT  '
    WHEN 2  LET TypeReturn = 'INTEGER   '
    WHEN 3  LET TypeReturn = 'FLOAT     '
    WHEN 4  LET TypeReturn = 'SMALLFLOAT'
    WHEN 5  LET TypeReturn = 'DECIMAL   '
            CALL LenScale(pcollen) RETURNING LenReturn,ScaReturn  
    WHEN 6  LET TypeReturn = 'SERIAL    '
    WHEN 7  LET TypeReturn = 'DATE      '
    WHEN 8  LET TypeReturn = 'MONEY     '
            CALL LenScale(pcollen) RETURNING LenReturn,ScaReturn  
    WHEN 9  LET TypeReturn = 'NULL      ' #This one is not listed in the book as being used.
    WHEN 10 LET TypeReturn = 'DATETIME  '
            LET TheType = GetField(LargestQ) CLIPPED, " To ", GetField(SmallestQ) CLIPPED
            LET LenReturn = TheLength
    WHEN 11 LET TypeReturn = 'BYTE      '
    WHEN 12 LET TypeReturn = 'TEXT      '
    WHEN 13 LET TypeReturn = 'VARCHAR   '
            CALL LenScale(pcollen) RETURNING LenReturn,ScaReturn  
    WHEN 14 LET TypeReturn = 'INTERVAL  '
            LET TheType = GetField(LargestQ) CLIPPED, " To ", GetField(SmallestQ) CLIPPED
            LET LenReturn = TheLength
    WHEN 15 LET TypeReturn = 'NCHAR     '
    WHEN 16 LET TypeReturn = 'NVARCHAR  '
            CALL LenScale(pcollen) RETURNING LenReturn,ScaReturn  
    OTHERWISE  LET TypeReturn = 'UNDEFINED '
  END CASE

 RETURN TypeReturn, LenReturn, ScaReturn, Allow_Null, TheType
END FUNCTION 

############################################################
############################################################
FUNCTION GetField(Qualifier)
DEFINE Qualifier INTEGER
DEFINE RetVal  CHAR(12)

  CASE Qualifier
    WHEN 0 LET RetVal = "YEAR"
    WHEN 2 LET RetVal = "MONTH"
    WHEN 4 LET RetVal = "DAY"
    WHEN 6 LET RetVal = "HOUR"
    WHEN 8 LET RetVal = "MINUTE"
    WHEN 10 LET RetVal = "SECOND"
    WHEN 11 LET RetVal = "FRACTION(1)"
    WHEN 12 LET RetVal = "FRACTION(2)"
    WHEN 13 LET RetVal = "FRACTION(3)"
    WHEN 14 LET RetVal = "FRACTION(4)"
    WHEN 15 LET RetVal = "FRACTION(5)"
  OTHERWISE
    LET RetVal = Qualifier USING "####&"
  END CASE

RETURN RetVal

END FUNCTION

############################################################
############################################################
FUNCTION LenScale(dividendo)

   DEFINE 

      Dividendo,
      Len,
      Scale        INTEGER
  
   LET Scale    = dividendo MOD 256 
   LET Len      = (dividendo - Scale)/256

   RETURN Len,Scale 

END FUNCTION


############################################################
############################################################
FUNCTION TABTYPE(Arg)
   DEFINE Arg CHAR(01),
   ArgReturn CHAR(15)

   CASE Arg
 WHEN 'T' LET ArgReturn = 'TABLE'
 WHEN 'V' LET ArgReturn = 'VIEW '
 WHEN 'S' LET ArgReturn = 'SYNONYM'
 WHEN 'P' LET ArgReturn = 'PRIVATE SYNONYM'
 WHEN 'U' LET ArgReturn = 'UNIQUE INDEX'
 WHEN 'D' LET ArgReturn = 'DUPLICATE INDEX'
   END CASE
   RETURN ArgReturn
END FUNCTION

############################################################
############################################################
FUNCTION GET_COL(ltabid,lcolno)
 DEFINE ltabid  INTEGER, 
        lcolno  SMALLINT


   SELECT * INTO gr_syscolumns.*
   FROM SYSCOLUMNS
   WHERE TABID = ltabid 
     AND colno = lcolno

  RETURN STATUS 
END FUNCTION 

############################################################
REPORT configPage(config)
DEFINE config  RECORD LIKE sysconfig.*

OUTPUT 
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0

FORMAT 
  FIRST PAGE HEADER
    PRINT  "<HTML>"
    PRINT  "  <HEAD>"
    PRINT  "    <TITLE>Server Configurations For Server :", serverName CLIPPED, "</TITLE>"
    PRINT  "  </HEAD>"
    PRINT  '  <BODY BGCOLOR="#FFFFCC">'
    PRINT  '    <CENTER>'
    PRINT  '       <TABLE BORDER=1 CELLPADDING=5 BGCOLOR="#336666">'
    PRINT  '         <TR bgcolor="#FFCC66">'
    PRINT  '           <TH COLSPAN="4"><CENTER><FONT SIZE=-1>SERVER : ', 
                           serverName CLIPPED, '</FONT></CENTER></TH>'
    PRINT  '         </TR>'
    PRINT  '         <TR bgcolor="#FFCC66">'
    PRINT  '           <TD COLSPAN="4"><CENTER><B>Last Updated : ', TODAY USING "ddd, mmm.dd, yyyy", 
                          '</B></CENTER></TH>'
    PRINT  '         </TR>'
    PRINT  '         <TR BGCOLOR="#CCCC99">'
    PRINT  '           <TD><CENTER><FONT SIZE=-1><B>PARAMETER</B></FONT></CENTER></TD>'
    PRINT  '           <TD><CENTER><FONT SIZE=-1><B>CURRENT<BR>VALUE</B></FONT></CENTER></TD>'
    PRINT  '           <TD><CENTER><FONT SIZE=-1><B>ORIGINAL<BR>VALUE</B></FONT></CENTER></TD>'
    PRINT  '           <TD><CENTER><FONT SIZE=-1><B>DEFAULT<BR>VALUE</B></FONT></CENTER></TD>'
    PRINT  '         </TR>'

ON EVERY ROW
    PRINT  '         <TR>'
    PRINT  '           <TD bgcolor="#00EEEE">',config.cf_name CLIPPED, '</TD>'
    PRINT  '           <TD bgcolor="00CCCC">', config.cf_effective CLIPPED, '</TD>'
    PRINT  '           <TD bgcolor="00CC66">', config.cf_original CLIPPED, '</TD>'
    PRINT  '           <TD bgcolor="0099FF">', config.cf_default CLIPPED, '</TD>'
    PRINT  '         </TR>'


ON LAST ROW
  PRINT   '      </TABLE>'
  PRINT   '    </CENTER>'
  PRINT   '  </BODY>'
  PRINT   '</HTML>'

END REPORT



############################################################
# The sysdatabases table has different fields depending on the engine
# you are running. However it appears that the flags are the same
# So I decided to use the flags to make these determinations
# sysdatabases.flags = 0 = no logging
# sysdatabases.flags = 1 = unbuffered logging
# sysdatabases.flags = 2 = buffered loging
# sysdatabases.flags = 4 = ansi compliant database
# sysdatabases.flags = 8 = read only
# sysdatabases.flags = 16 = nls database
############################################################
REPORT dbIndex(curDB, tblCount, noPerm)
DEFINE curDB     RECORD LIKE sysdatabases.*
DEFINE tblCount  INTEGER
DEFINE noPerm    SMALLINT
DEFINE logging   CHAR(30)
DEFINE ansi      CHAR(1)
DEFINE nls       CHAR(1)
DEFINE read_only CHAR(1)
DEFINE log_level SMALLINT

OUTPUT 
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0

FORMAT 
  FIRST PAGE HEADER
   PRINT  "<HTML>"
   PRINT  "  <HEAD>"
   PRINT  "    <TITLE>Databases</TITLE>"
   PRINT  "  </HEAD>"
   PRINT  '  <BODY BGCOLOR="#FFFFCC">'
   PRINT  '    <CENTER>'
   PRINT  '       <TABLE BORDER=1 CELLPADDING=5 BGCOLOR="#336666">'
   PRINT  '         <TR BGCOLOR="#FFCC66">'
   PRINT  '           <TH COLSPAN=8><CENTER>Databases For Server :'
   PRINT  '             <A HREF="Config.html">', serverName CLIPPED, '</A></CENTER>'
   PRINT  '           </TH>'
   PRINT  '         </TR>'
   PRINT  '         <TR>'
   PRINT  '           <TD COLSPAN=8 BGCOLOR="#FFCC66"><CENTER><B>Pages Last Updated : ', 
                      TODAY USING "ddd, mmm. dd, yyyy", '</B></CENTER></TD>'
   PRINT  '         </TR>'
   PRINT  '         <TR BGCOLOR="#CCCC99">'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>DATABASE</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>TABLE<BR>COUNT</B</FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>OWNER</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>DATE CREATED</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>LOGGING</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>ANSI<br>COMPLIANT?</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>NLS<br>ENABLED?</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>READ<br>ONLY?</B></FONT></CENTER></TD>'
   PRINT  '         </TR>'

ON EVERY ROW
  LET log_level = (curDB.flags MOD 4)
  CASE log_level
    WHEN 3 LET logging = "Buffered<br>Unbuffered"
    WHEN 2 LET logging = "Buffered"
    WHEN 1 LET logging = "Un-Buffered"
    WHEN 0 LET logging = "No Logging"
  END CASE

  IF ((curDB.flags MOD 8)/4) = 1
  THEN
    LET ansi = "Y"
  ELSE
    LET ansi = "N"
  END IF

  IF curDB.flags/16 = 1
  THEN
    LET nls = "Y"
  ELSE
    LET nls = "N"
  END IF

  IF ((curDB.flags MOD 16)/8) = 1
  THEN
    LET read_only = "Y"
  ELSE
    LET read_only = "N"
  END IF
  IF noPerm = 0
  THEN
    PRINT   '         <TR BGCOLOR="#00EEEE">'
    PRINT   '           <TD><a href="Databases/', curDB.name CLIPPED, '/Database.html">', curDB.name CLIPPED, '</a></TD>'
  ELSE
    PRINT   '         <TR BGCOLOR="#FF3333">'
    PRINT   '           <TD>', curDB.name CLIPPED, '</TD>'
  END IF
  PRINT   '           <TD>', tblCount USING "####&", '</TD>'
  PRINT   '           <TD>', curDB.owner CLIPPED, '</TD>'
  PRINT   '           <TD>', curDB.created USING "ddd, mmm. dd, yyyy", '</TD>'
  PRINT   '           <TD>', logging CLIPPED, '</TD>'
  PRINT   '           <TD>', ansi, '</TD>'
  PRINT   '           <TD>', nls, '</TD>'
  PRINT   '           <TD>', read_only, '</TD>'
  PRINT   '         </TR>'

ON LAST ROW
  PRINT   '      </TABLE>'
  PRINT   '      <FONT COLOR="#FF3333">**DATABASES HIGHTED IN RED COULD NOT BE ACCESSED**</FONT>'
  PRINT   '    </CENTER>'
  PRINT   '  </BODY>'
  PRINT   '</HTML>'
 
END REPORT 


############################################################
# This report creates an html page containing a list of ALL owners
# in the database selected. Each owner name is linked to an HTML
# page containing an 'ABC' index.
############################################################
REPORT OwnersIndex(Owner, Qty)
DEFINE Owner    CHAR(8)
DEFINE Qty      INTEGER
DEFINE idx      INTEGER

OUTPUT 
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0

ORDER EXTERNAL BY Owner

FORMAT
FIRST PAGE HEADER
   LET idx = 0
   PRINT  "<HTML>"
   PRINT  "  <HEAD>"
   PRINT  "  </HEAD>"
   PRINT  '  <BODY BGCOLOR="#FFFFCC">'
   PRINT  '    <CENTER>'
   PRINT  '       <TABLE BORDER=1 CELLPADDING=5 BGCOLOR="#336666">'
   PRINT  '         <TR BGCOLOR="#CCCC99">'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>OWNER NAME</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>TABLE COUNT</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>OWNER NAME</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>TABLE COUNT</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>OWNER NAME</B></FONT></CENTER></TD>'
   PRINT  '           <TD><CENTER><FONT SIZE=-1><B>TABLE COUNT</B></FONT></CENTER></TD>'
   PRINT  '         </TR>'

ON EVERY ROW
  IF idx = 0 THEN
    PRINT   '         <TR BGCOLOR="#00FFFF">'
  END IF
  PRINT   '           <TD><A HREF="', Owner CLIPPED, '_Index.html" TARGET="OwnerIndexes">',
                       '<CENTER><FONT SIZE=-1>', Owner CLIPPED, '</FONT></CENTER></A></TD>'
  PRINT   '           <TD>', Qty USING "####&", '</TD>'
  LET idx = idx + 1
  IF idx = 3 THEN
    PRINT   '         </TR>'
    LET idx = 0
  END IF

ON LAST ROW
  IF idx != 0 THEN
    PRINT "         </TR>"
  ELSE
    PRINT
  END IF
  PRINT "       </TABLE>"
  PRINT "    </CENTER>"
  PRINT "  </BODY>"
  PRINT "</HTML>"

END REPORT 

############################################################
# This function creates an html page that contains the "ABC" index
# For the specified Owner.
############################################################
REPORT OwnerABCIndex(Owner, TheChar)
DEFINE Owner    CHAR(8)
DEFINE TheChar  CHAR(1)
DEFINE idx      INTEGER

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0

FORMAT
FIRST PAGE HEADER
   LET idx = 0
   PRINT  "<HTML>"
   PRINT  "  <HEAD>"
   PRINT  "  </HEAD>"
   PRINT  '  <BODY BGCOLOR="#FFFFCC" onload="parent.TableSpace.location=\'',Owner CLIPPED, 'TablesIndex.html\'">'
   PRINT  '    <CENTER>'
   PRINT  '      <B>OWNER: <I><U>',Owner CLIPPED, '</U></I></B>'
   PRINT  '      <TABLE BORDER=0 CELLPADDING=2 BGCOLOR="#336666">'
   PRINT  '        <TR BGCOLOR="#CCFF66">'

ON EVERY ROW
   PRINT  '          <TD>'
   PRINT  '            <CENTER>'
   PRINT  '              <A href="', Owner CLIPPED, 'TablesIndex.html#', TheChar, '" TARGET="TableSpace">', TheChar, '</A>'
   PRINT  '            </CENTER>'
   PRINT  '          </TD>'

ON LAST ROW
   PRINT  "        </TR>"
   PRINT  "      </TABLE>"
   PRINT  "    </CENTER>"
   PRINT  "  </BODY>"
   PRINT  "</HTML>"
    
END REPORT

############################################################
# This Report creates an HTML page containing the table index
# scheme for the given owner/table
############################################################
REPORT OwnerTableIndex(Owner, TheChar, TabName)
DEFINE Owner    CHAR(8)
DEFINE TheChar  CHAR(1)
DEFINE TabName  CHAR(18)
DEFINE idx    SMALLINT
DEFINE FillVal   SMALLINT


OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0

ORDER EXTERNAL BY TheChar

FORMAT
FIRST PAGE HEADER
  LET idx = 0
  PRINT  "<HTML>"
  PRINT  "  <HEAD>"
  PRINT  "  </HEAD>"
  PRINT  '  <BODY BGCOLOR="#FFFFCC">'
  PRINT  '    <CENTER>'
  PRINT  '       <TABLE BORDER=0 CELLPADDING=2 BGCOLOR="#336666">'
  PRINT  '         <TR>'

BEFORE GROUP OF TheChar
  LET FillVal = MaxCols - idx

  IF FillVal > 0 AND FillVal < MaxCols THEN
    PRINT  '           <TD colspan="', FillVal USING "<<<<", '""></TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
  END IF
  PRINT  '           <TD bgcolor="#FFCC66" colspan="', MaxCols USING "<<<<", '">'
  PRINT  '             <CENTER><A name="#', TheChar, '">', TheChar, '</A></CENTER>'
  PRINT  '           </TD>'
  PRINT  '         </TR>'
  LET idx = 0

ON EVERY ROW
  IF idx = 0 THEN
    PRINT  '         <TR BGCOLOR="#CCCC99">'
  END IF
    PRINT  '           <TD>'
  PRINT  '                <A href="Tables/', Owner CLIPPED, TabName CLIPPED, '.html " TARGET="', 
         Owner CLIPPED, TabName CLIPPED, '">', TabName CLIPPED, '</A>'
  PRINT  '            </TD>'
  LET idx = idx + 1
  IF idx = MaxCols THEN
    PRINT '           </TR>'
    LET idx = 0
  END IF

ON LAST ROW
  PRINT '         </TR>'
  PRINT '       </TABLE>'
  PRINT '    </CENTER>'
  PRINT '  </BODY>'
  PRINT '</HTML>'
    
END REPORT

############################################################
# This Report creates an HTML page containing the table specific
# scheme for the given owner/table
############################################################
REPORT html(v, idx)
DEFINE V RECORD
  tabid       INTEGER,
  owner       CHAR(8),
  tabname     CHAR(18),
  idxname     CHAR(18),
  tabtype     CHAR(15), 
  sequence    SMALLINT,
  colname     CHAR(18),
  colType     CHAR(10),
  collength   INTEGER,
  colScale    INTEGER,
  AllowNull   CHAR(01),
  SplType     CHAR(20),
  TheDefault  LIKE SYSDEFAULTS.default
  END RECORD 
DEFINE tn CHAR(18)
DEFINE idx INTEGER
DEFINE lcklvl CHAR(6)

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0

ORDER EXTERNAL BY  idx

FORMAT
FIRST PAGE HEADER
 INITIALIZE idxname TO NULL
 PRINT  "<HTML>"
 PRINT  "  <HEAD>"
 PRINT  "    <TITLE>TABLE : ",v.tabname CLIPPED, "</TITLE>"
 PRINT  "  </HEAD>"
 PRINT  '  <BODY BGCOLOR="#FFFFCC">'

BEFORE GROUP OF idx
  PRINT  COLUMN 05, "<CENTER>"
  PRINT  COLUMN 07, '<TABLE BORDER=2 CELLPADDING=3 width="655" BGCOLOR="#336666">'
  IF idx = 0
  THEN
    PRINT COLUMN 09, '<TR bgcolor="#FFCC66">'
    PRINT COLUMN 11, '<TH colspan=2 ><CENTER><FONT SIZE=-1>PARENT/CHILDREN</FONT></CENTER></TH>'
    PRINT COLUMN 09, '</TR>'
  END IF
  IF idx = 1 
  THEN
    IF gr_systables.locklevel = 'R'
    THEN
      LET lcklvl = "ROW"
    ELSE
      LET lcklvl = "TABLE"
    END IF
    PRINT COLUMN 09, '<TR BGCOLOR="#CCCC00">'
    PRINT COLUMN 11, '<TH colspan=2><CENTER><FONT SIZE=-1>TABLE NAME:',v.tabname CLIPPED, '</FONT></CENTER></TH>'
    PRINT COLUMN 11, '<TH colspan=2><CENTER><FONT SIZE=-1>LOCK LEVEL:', lcklvl CLIPPED, '</FONT></CENTER></TH>'
    PRINT COLUMN 09, '</TR>'
    PRINT COLUMN 09, '<TR BGCOLOR="#FFCC66">'
    PRINT COLUMN 11, '<TD COLSPAN=4><CENTER><FONT SIZE=-1>INDEXES</FONT></CENTER></TD>'
    PRINT COLUMN 09, '</TR>'
    PRINT COLUMN 09, '<TR BGCOLOR="#CCCC99">'
    PRINT COLUMN 11, '<TD><FONT SIZE=-1>Index Type</FONT></TD>'
    PRINT COLUMN 11, '<TD><FONT SIZE=-1>Table Name</FONT></TD>'
    PRINT COLUMN 11, '<TD><FONT SIZE=-1>Clustering</FONT></TD>'
    PRINT COLUMN 11, '<TD><FONT SIZE=-1>Index Name</FONT></TD>'
    PRINT COLUMN 09, '</TR>'
  END IF
  IF idx = 2 
  THEN
    IF cd_Count = 1
    THEN
      PRINT COLUMN 09, '<TR bgcolor="#FFCC66"><TH colspan=9 align="center">COLUMN DEFINITIONS</TH></TR>'
    ELSE
      PRINT COLUMN 09, '<TR bgcolor="#FFCC66"><TH colspan=8 align="center">COLUMN DEFINITIONS</TH></TR>'
    END IF
    PRINT '      <TR bgcolor="#CCCC99">'
    PRINT '        <TD><FONT SIZE=-1>COLUMN#</FONT></TD>'
    PRINT '        <TD><FONT SIZE=-1>COLUMN<BR>NAME</FONT></TD>'
    PRINT '        <TD><FONT SIZE=-1>TYPE</FONT></TD>'
    PRINT '        <TD><FONT SIZE=-1>SPECIAL</FONT></TD>'
    PRINT '        <TD><FONT SIZE=-1>LENGTH</FONT></TD>'
    PRINT '        <TD><FONT SIZE=-1>SCALE</FONT></TD>'
    PRINT '        <TD><FONT SIZE=-1>NULLS?</FONT></TD>'
    PRINT '        <TD><FONT SIZE=-1>DEFAULT VALUE</FONT></TD>'
    IF cd_Count = 1
    THEN
      PRINT     '        <TD><FONT SIZE=-1>DEFINITION</FONT></TD>'
    END IF
      PRINT "      </TR>"
  END IF
  IF idx = 3
  THEN
    PRINT  COLUMN 09, '<TR BGCOLOR="#FFCC66">'
    PRINT  COLUMN 11, '<TH colspan=2 ><CENTER><FONT SIZE=-1>CHECKS</FONT></CENTER></TH>'
    PRINT  COLUMN 09, '</TR>'
    PRINT  COLUMN 09, '<TR BGCOLOR="#CCCC99">'
    PRINT  COLUMN 11, '<TD><CENTER><FONT SIZE=-1>CONSTRAINT NAME</FONT></CENTER></TD>'
    PRINT  COLUMN 11, '<TD><CENTER><FONT SIZE=-1>CHECK TEXT</FONT></CENTER></TD>'
    PRINT  COLUMN 09, '</TR>'
  END IF
  IF idx = 4
  THEN
    PRINT  COLUMN 09, '<TR bgcolor="#FFCC66">'
    PRINT  COLUMN 11, '<TH colspan=2 ><CENTER><FONT SIZE=-1>TABLE DEFINITION</FONT></CENTER></TH></TR>'
  END IF
  


AFTER GROUP OF idx
  IF idx < 2 THEN
    PRINT COLUMN 11, "</FONT></TD>"
    PRINT COLUMN 09, "</TR>"
  END IF
  PRINT COLUMN 05, "</TABLE>"
  PRINT COLUMN 05, "</CENTER>"

ON EVERY ROW
  IF idx = 0 THEN
    IF newIdx = 0 THEN
      PRINT  COLUMN 09, '<TR BGCOLOR="#00FFFF"><TD>PARENT TABLES</TD>'
      PRINT  COLUMN 11, '<TD><FONT SIZE=-1>'
    END IF
    IF NewIdx = 1 THEN
      PRINT  COLUMN 09, '<TR BGCOLOR="#00FFFF"><TD>CHILD TABLES</TD>'
      PRINT  COLUMN 11, '<TD><FONT SIZE=-1>'
    END IF
    IF NewIdx = 2 THEN
      LET tn = UPSHIFT(tabname)
      PRINT COLUMN 13, '<BR> <A href="', Owner CLIPPED, tn CLIPPED, '.html " TARGET="',
         Owner CLIPPED, tn CLIPPED, '"> "', owner CLIPPED, '".', tabname CLIPPED, '</A>'
    END IF
    IF NewIdx = 3 THEN
      PRINT COLUMN 15, '</FONT>'
      PRINT COLUMN 13, '</TD>'
      PRINT COLUMN 11, '</TR>'
    END IF
    IF NewIdx = 4 THEN
      PRINT COLUMN 13, 'No Parent Tables Found</FONT></TD></TR>'
    END IF
    IF NewIdx = 5 THEN
      PRINT COLUMN 13, 'No Child Tables Found'
    END IF
  END IF

  IF idx = 1 THEN
    IF newIdx = 1 THEN
      PRINT COLUMN 09, '<TR bgcolor="#00FFFF"> <TD align="left" valign="top" ><FONT SIZE=-1>',V.tabtype CLIPPED, '</FONT></TD>'
      PRINT COLUMN 11, '<TD  align="left" valign="top" ><FONT SIZE=-1>', v.tabname CLIPPED, "</FONT></TD>"
      IF gr_sysindexes.clustered = 'C' THEN
        PRINT COLUMN 11, '<TD align="center" valign="top" ><FONT SIZE=-1> CLUSTERED</FONT></TD>'
      ELSE
        PRINT COLUMN 11, '<TD align="center" valign="top" ><FONT SIZE=-1> NON-CLUSTERED</FONT></TD>'
      END IF
      PRINT COLUMN 11, '<TD  align="left" ><FONT SIZE=-1>'
      LET idxname = v.idxname
    END IF
    PRINT COLUMN 10, v.colname CLIPPED
    PRINT COLUMN 10, "<BR>"
  END IF

  IF idx = 2 THEN
    PRINT '      <TR BGCOLOR="#00FFFF">'
    PRINT '        <TD align="center" ><FONT SIZE=-1>',v.sequence USING "##&", "</FONT></TD>"
    PRINT '        <TD align="left" ><FONT SIZE=-1>', v.colname CLIPPED, "</FONT></TD>"
    PRINT '        <TD align="left" ><FONT SIZE=-1><A HREF="../../../../InfmxTypes.html#', v.coltype CLIPPED, '" TARGET="InfmxTypes">',v.coltype clipped, '</A></FONT></TD>'
    PRINT '        <TD align="left" ><FONT SIZE=-1>', v.SplType CLIPPED, "</FONT></TD>"
    PRINT '        <TD align="right"><FONT SIZE=-1>', v.collength USING "###&", "</FONT></TD>"
    PRINT '        <TD align="right"><FONT SIZE=-1>', v.colscale USING "###&", "</FONT></TD>"
    PRINT '        <TD align="center"><FONT SIZE=-1>', v.allownull CLIPPED, "</FONT></TD>"
    PRINT '        <TD align="center"><FONT SIZE=-1>', v.Thedefault CLIPPED, "</FONT></TD>"
    IF cd_Count = 1
    THEN
      PRINT '        <TD align="center"><FONT SIZE=-1>', colDesc CLIPPED, '</FONT></TD>'
    END IF
    PRINT '      </TR>'
  END IF
  IF idx = 3
  THEN
    PRINT  COLUMN 09, '<TR BGCOLOR="#00FFFF">'
    PRINT  COLUMN 11, '<TD><FONT SIZE=-1>', gr_syschecks.constrname CLIPPED, '</FONT></TD>'
    PRINT  COLUMN 11, '<TD><FONT SIZE=-1>', gr_syschecks.checktext CLIPPED, '</FONT></TD>'
    PRINT  COLUMN 09, '</TR>'
  END IF
  IF idx = 4
  THEN
    PRINT COLUMN 09, '<TR align="center" BGCOLOR="#00FFFF"><TD><FONT SIZE=-1>',tbDesc CLIPPED, '</FONT></TD></TR>'
  END IF


ON LAST ROW
  PRINT COLUMN 03, "</BODY>"
  PRINT COLUMN 01, "</HTML>"

END REPORT

##############################################################################
# WHen you select a data type in from one of the table definitions you will 
# get this page which will give you some information about the datatype selected
##############################################################################
REPORT DataTypes()

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
  FIRST PAGE HEADER
    PRINT  "<HTML>"
    PRINT  "  <HEAD>"
    PRINT  "  </HEAD>"
    PRINT  '  <BODY BGCOLOR="#FFFFCC">'
    PRINT  '    <CENTER>'
    PRINT  '       <TABLE BORDER=1 CELLPADDING=2>'
    PRINT  '         <TR>'
    PRINT  '           <TH bgcolor="#00FFFF">Data Type</TH>'
    PRINT  '           <TH bgcolor="#00FFFF">Description</TH>'
    PRINT  '           <TH bgcolor="#00FFFF">Valid Values</TH>'
    PRINT  '           <TH bgcolor="#00FFFF">Aliases</TH>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="SMALLINT"><B>SMALLINT</B></A></TD>'
    PRINT  '           <TD><I>This data type includes whole numbers</I></TD>'
    PRINT  '           <TD>-32,767 to +32,767</TD>'
    PRINT  '           <TD>NONE</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="INTEGER"><B>INTEGER</B></A></TD>'
    PRINT  '           <TD><I>This data type includes whole numbers</I></TD>'
    PRINT  '           <TD>-2,147,483,647 TO +2,147,483,647</TD>'
    PRINT  '           <TD>INT</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="DECIMAL"><B>DECIMAL<I>[(m[,n])]</I></B></A></TD>'
    PRINT  '           <TD><I>This data type includes decimal floating-point numbers</I> </TD>'
    PRINT  '           <TD>Precision = <I>m</I>(<=32), Scale = <I>n (<=m)</I></TD>'
    PRINT  '           <TD>DEC, NUMERIC</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="SMALLFLOAT"><B>SMALLFLOAT</B></A></TD>'
    PRINT  '           <TD><I>This data type includes binary floating-point numbers corresponding to the </I>float<I> type of the C language.</I> </TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '           <TD>REAL</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="FLOAT"><B>FLOAT<I>[(n)]</I></B></A></TD>'
    PRINT  '           <TD><I>This data type includes binary floating-point numbers corresponding to the </I>double<I> type of the C language.</I> </TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '           <TD>DOUBLE PRECISION</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="MONEY"><B>MONEY<I>[(m [,n])]</I></B></A></TD>'
    PRINT  '           <TD><I>The money data type is just like the type </I>DECIMAL<I> But variable of the type MONEY are displayed with a currency sign.</I> </TD>'
    PRINT  '           <TD>MONEY(<I>m</I>) Is the same as MONEY(<I>m</I>, 2). MONEY Is the same as MONEY(16, 2)</TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="CHAR"><B>CHAR <I>[(n)]</I><B></A></TD>'
    PRINT  '           <TD><I>These are cahracter strings of length </I>n<I>, where </I>n<I> <= 32,767 </I></TD>'
    PRINT  '           <TD></TD>'
    PRINT  '           <TD>CHARACTER</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="DATE"><B>DATE<B></A></TD>'
    PRINT  '           <TD><I>These are dates from a DATE column or expression. DATE Values are stored as integers, whose values are the number of days since 12/31/1899 </I></TD>'
    PRINT  '           <TD>01/01/01 to 12/31/9999</TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="DATETIME"><B>DATETIME<B></TD>'
    PRINT  '           <TD><I>These are instances in time, including both the date and the time-of-day specifications.</I></TD>'
    PRINT  '           <TD>See Appendix J in your <I>Informix 4gl Reference Manual</I></TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="INTERVAL"><B>INTERVAL<B></A></TD>'
    PRINT  '           <TD><I>These are signed durations of time measured in one or more of the same units as DATETIME</I></TD>'
    PRINT  '           <TD>See Appendix J in your <I>Informix 4gl Reference Manual</I></TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="SERIAL"><B>SERIAL<B></A></TD>'
    PRINT  '           <TD><I>The Serial data type stores a sequential integer assigned automatically by the database server.</I></TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="LIKE"><B>LIKE <I>table.column</I><B></A></TD>'
    PRINT  '           <TD><I>Use this to define a variable that is of the same type as </I>table.column</TD>'
    PRINT  '           <TD>If the type of <I>table.column</I> is <I>serial</I> Informix assignes the type <I>INTEGER</I></TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="RECORD"><B>RECORD<B></A></TD>'
    PRINT  '           <TD><I>This data type describes a set of variable of possibly differing types, including other records.</I></TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '           <TD>.</TD>'
    PRINT  '         </TR>'
    PRINT  '         <TR>'
    PRINT  '           <TD><A NAME="ARRAY"><B>ARRAY<I>[i, j, k]</I><B></A></TD>'
    PRINT  '           <TD><I>This data type </I>i x j x k<I>variable of the same data type.<I></TD>'
    PRINT  '           <TD>ARRAY variable can have from 1 to 3 dimensions.</TD>'
    PRINT  '           <TD>.</TD>'
    
ON LAST ROW
    PRINT  '         </TR>'
    PRINT  '       </TABLE>'
    PRINT  '    <CENTER>'
    PRINT  '  </BODY>'
    PRINT  '</HTML>'

END REPORT


#####################################################
# This report simply creates a blank html page
#####################################################
REPORT BlankPage()

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
FIRST PAGE HEADER
  PRINT '<HTML>'
  PRINT '  <BODY bgcolor="ffffcc">'

ON LAST ROW
  PRINT '  </BODY>'
  PRINT '</HTML>'

END REPORT

#####################################################

FUNCTION BuildProcsPages()
DEFINE sql_stmt  CHAR(256)
DEFINE TempStr   CHAR(256)
DEFINE Procedure RECORD LIKE SYSPROCEDURES.*
DEFINE ProcBody  CHAR(10000)
DEFINE IdxName   CHAR(256)
DEFINE BodyName  CHAR(256)
DEFINE seqno     INTEGER
DEFINE procCount INTEGER

DISPLAY "Building Procedures Pages"

LET IdxName = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/ProcIndex.html"
LET procCount = 0

LET sql_stmt = "SELECT * ",
               "FROM 'informix'.SYSPROCEDURES ",
               "ORDER BY procid "
              
PREPARE proc_stmt FROM sql_stmt
DECLARE proc_curs CURSOR WITH HOLD for proc_stmt

LET sql_stmt = "SELECT seqno, data ",
               "FROM 'informix'.SYSPROCBODY ",
               "WHERE procid = ? ",
               "AND datakey = 'T' ",
               "ORDER BY seqno "


PREPARE body_stmt FROM sql_stmt
DECLARE body_curs CURSOR FOR body_stmt

START REPORT ProcIndexRpt TO IdxName

FOREACH proc_curs INTO Procedure.*
  LET procCount = procCount + 1
  INITIALIZE ProcBody TO NULL
  OPEN body_curs USING Procedure.procid
  FETCH body_curs INTO seqno, TempStr

  WHILE SQLCA.SQLCODE = 0 
    LET ProcBody = ProcBody CLIPPED, TempStr CLIPPED
    FETCH body_curs INTO seqno, TempStr
  END WHILE
  CLOSE body_curs

  LET BodyName = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Procedures/", Procedure.owner CLIPPED, Procedure.procname CLIPPED, ".html"

  START REPORT ProcBodyRpt TO BodyName
  OUTPUT TO REPORT ProcBodyRpt(Procedure.*, ProcBody)
  FINISH REPORT ProcBodyRpt

  OUTPUT TO REPORT ProcIndexRpt(Procedure.*)
END FOREACH

FINISH REPORT ProcIndexRpt

IF procCount = 0 THEN
  START REPORT BlankIndexes TO IdxName
  OUTPUT TO REPORT BlankIndexes("Procedures")
  FINISH REPORT BlankIndexes
END IF

END FUNCTION


######################################################
REPORT DataBaseFrames()

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
ON EVERY ROW
  PRINT  '<HTML>'
  PRINT  '  <FRAMESET BORDER=0 FRAMEBORDER=NO noresize rows="75,*">'
  PRINT '    <FRAME marginheight=0 SRC="DBNavBar.html" NAME="DBList">'
  PRINT '    <FRAME marginheight=0 SRC="../../../BlankPage.html" NAME="WorkSpace">'
  PRINT  '  </FRAMESET>'
  PRINT  '</HTML>'
END REPORT 

######################################################
REPORT DBNav()

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
ON EVERY ROW
  PRINT '<HTML>'
  PRINT '  <BODY bgcolor="ffffcc">'
  PRINT '    <CENTER>'
  PRINT '      <TABLE BORDER=1 CELLPADDING=5 BGCOLOR="#336666">'
  PRINT '        <TR BGCOLOR="#FFCC66">'
  PRINT '          <TH COLSPAN="4"><CENTER>Database : ',dbs[dbidx].name CLIPPED, '<CENTER></TH>'
  PRINT '        </TR>'
  PRINT '        <TR BGCOLOR="#CCCC99">'
  PRINT '          <TD><CENTER><A HREF="Procedures.html" TARGET="WorkSpace">PROCEDURES</A></CENTER></TD>'
  PRINT '          <TD><CENTER><A HREF="Triggers.html" TARGET="WorkSpace">TRIGGERS</A></CENTER></TD>'
  PRINT '          <TD><CENTER><A HREF="Views.html" TARGET="WorkSpace">VIEWS</A></CENTER></TD>'
  PRINT '          <TD><CENTER><A HREF="Tables.html" TARGET="WorkSpace">TABLES</A></CENTER></TD>'
  PRINT '        </TR>'
  PRINT '      </TABLE>'
  PRINT '    </CENTER>'
  PRINT '  </BODY>'
  PRINT '</HTML>'
END REPORT 

######################################################
REPORT ProcFrames()

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
ON EVERY ROW
  PRINT  '<HTML>'
  PRINT  '  <FRAMESET BORDER=0 FRAMEBORDER=NO noresize rows="145,40, *">'
  PRINT  '    <FRAME marginheight=0 SRC="ProcIndex.html" NAME="ProcList">'
  PRINT  '    <FRAME marginheight=0 SRC="../../../BlankPage.html" NAME="ProcMargin">'
  PRINT  '    <FRAME marginheight=0 SRC="../../../BlankPage.html" NAME="ProcBody">'
  PRINT  '  </FRAMESET>'
  PRINT  '</HTML>'

END REPORT 

######################################################
REPORT TrigFrames()

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
ON EVERY ROW
  PRINT  '<HTML>'
  PRINT  '  <FRAMESET BORDER=0 FRAMEBORDER=NO noresize rows="145,40, *">'
  PRINT  '    <FRAME marginheight=0 SRC="TrigIndex.html" NAME="TrigList">'
  PRINT  '    <FRAME marginheight=0 SRC="../../../BlankPage.html" NAME="TrigMargin">'
  PRINT  '    <FRAME marginheight=0 SRC="../../../BlankPage.html" NAME="TrigBody">'
  PRINT  '  </FRAMESET>'
  PRINT  '</HTML>'

END REPORT 

######################################################
REPORT ViewFrames()

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
ON EVERY ROW
  PRINT  '<HTML>'
  PRINT  '  <FRAMESET BORDER=0 FRAMEBORDER=NO noresize rows="145,40, *">'
  PRINT  '    <FRAME marginheight=0 SRC="ViewIndex.html" NAME="ProcList">'
  PRINT  '    <FRAME marginheight=0 SRC="../../../BlankPage.html" NAME="ViewMargin">'
  PRINT  '    <FRAME marginheight=0 SRC="../../../BlankPage.html" NAME="ViewBody">'
  PRINT  '  </FRAMESET>'
  PRINT  '</HTML>'

END REPORT


######################################################
REPORT TableFrames()

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
ON EVERY ROW
  PRINT  '<HTML>'
  PRINT  '  <FRAMESET BORDER=0 FRAMEBORDER=NO noresize rows="90,50, *">'
  PRINT '    <FRAME marginheight=0 SRC="OwnerList.html" NAME="OwnerList">'
  PRINT '    <FRAME marginheight=0 SRC="../../../BlankPage.html" NAME="OwnerIndexes">'
  PRINT '    <FRAME marginheight=0 SRC="../../../BlankPage.html" NAME="TableSpace">'
  PRINT  '  </FRAMESET>'
  PRINT  '</HTML>'

END REPORT 

#####################################################

REPORT ProcIndexRpt(Procedure)
DEFINE Procedure RECORD LIKE SYSPROCEDURES.*

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
FIRST PAGE HEADER
  PRINT '<HTML>'
  PRINT '  <BODY bgcolor="ffffcc">'
  PRINT '    <CENTER>'
  PRINT '      <TABLE BORDER=1 CELLPADDING=2 BGCOLOR="#336666">'
  PRINT '        <TR BGCOLOR="#CCCC00">'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>PROCNAME</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>OWNER</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>PROCID</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>MODE</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>PROC ARG COUNT</B></FONT></CENTER></TH>'
  PRINT '        </TR>'
 

ON LAST ROW
  PRINT '      </TABLE>'
  PRINT '    </CENTER>'
  PRINT '  </BODY>'
  PRINT '</HTML>'

ON EVERY ROW
  PRINT '        <TR BGCOLOR="#00FFFF">'
  PRINT '          <TD align=left>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              <A HREF="Procedures/', Procedure.owner CLIPPED, Procedure.procname CLIPPED,
        '.html" TARGET="ProcBody">', Procedure.procname CLIPPED,'</A>'
  PRINT '            </FONT>'
  PRINT '          </TD>'
  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              ', Procedure.owner CLIPPED
  PRINT '            </FONT>'
  PRINT '          </TD>'
  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              <CENTER>', Procedure.procid  USING "<<<<&", '</CENTER>'
  PRINT '            </FONT>'
  PRINT '          </TD>'
  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  IF Procedure.mode = "D" THEN
    PRINT '              DBA'
  ELSE
    PRINT '              OWNER'
  END IF
  PRINT '            </FONT>'
  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              <CENTER>', Procedure.numargs USING "<<<<&", '</CENTER>'
  PRINT '            </FONT>'
  PRINT '          </TD>'
  PRINT '        </TR>'

END REPORT

#####################################################

REPORT ProcBodyRpt(Procedure, Body)
DEFINE Procedure RECORD LIKE SYSPROCEDURES.*
DEFINE Body      CHAR(10000)

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT

ON EVERY ROW
  PRINT '<HTML>'
  PRINT '  <BODY BGCOLOR="#FFFFCC">'
  PRINT '    <CENTER>'
  PRINT '      <TABLE BORDER=1 BGCOLOR="#336666">'
  PRINT '        <TR BGCOLOR="#CCCC00">'
  PRINT '          <TH><CENTER><FONT SIZE=-1>PROCEDURE NAME</FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1>PROCEDURE OWNER</FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1>PROCEDURE ID</FONT></CENTER></TH>'
  PRINT '        </TR>'
  PRINT '        <TR BGCOLOR="#00FFFF">'
  PRINT '          <TD>', Procedure.procname CLIPPED, '</TD>'
  PRINT '          <TD>', Procedure.owner CLIPPED, '</TD>'
  PRINT '          <TD>', Procedure.procid CLIPPED, '</TD>'
  PRINT '        </TR>'
  PRINT '      </TABLE>'
  PRINT '    </CENTER>'
  PRINT '    <BR>'
  PRINT '    <PRE>'
  PRINT Body CLIPPED
  PRINT '    </PRE>'
  PRINT '  </BODY>'
  PRINT '</HTML>'

END REPORT

#####################################################

FUNCTION BuildTrigsPages()
DEFINE sql_stmt  CHAR(256)
DEFINE TempStr   CHAR(256)
DEFINE Trigger RECORD LIKE SYSTRIGGERS.*
DEFINE EventType CHAR(18)
DEFINE TrigBody  CHAR(10000)
DEFINE TrigAct   CHAR(10000)
DEFINE IdxName   CHAR(256)
DEFINE BodyName  CHAR(256)
DEFINE seqno     INTEGER
DEFINE tabOwner  CHAR(8)
DEFINE tabName   CHAR(18)
DEFINE trigCount INTEGER
DEFINE datakey   CHAR(1)


LET IdxName = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/TrigIndex.html"
DISPLAY "Building Triggers Pages "
LET trigCount = 0

LET sql_stmt = "SELECT * ",
               "FROM 'informix'.SYSTRIGGERS ",
               "ORDER BY trigid "
              
PREPARE trig_stmt FROM sql_stmt
DECLARE trig_curs CURSOR WITH HOLD for trig_stmt

LET sql_stmt = "SELECT seqno, data ",
               "FROM 'informix'.SYSTRIGBODY ",
               "WHERE trigid = ? ",
               "AND datakey = ? ",
               "ORDER BY seqno "

PREPARE trig_body_stmt FROM sql_stmt
DECLARE trig_body_curs CURSOR FOR trig_body_stmt

LET sql_stmt = "SELECT owner, tabname ",
               "FROM 'informix'.SYSTABLES ",
               "WHERE tabid = ?"

PREPARE tabid_stmt FROM sql_stmt
DECLARE tabid_curs CURSOR FOR tabid_stmt

START REPORT TrigIndexRpt TO IdxName

FOREACH trig_curs INTO Trigger.*
  LET trigCount = trigCount + 1
  LET datakey = "D"

  CASE Trigger.event
    WHEN Trigger.event = "I"
      LET EventType = "INSERT"
    WHEN Trigger.event = "U"
      LET EventType = "UPDATE"
    WHEN Trigger.event = "D"
      LET EventType = "DELETE"
    OTHERWISE 
      LET EventType = "UNKNOWN"
  END CASE

  OPEN tabid_curs USING Trigger.tabid
  FETCH tabid_curs INTO tabOwner, tabName
  CLOSE tabid_curs

  LET BodyName = curDir CLIPPED, dbs[dbidx].name CLIPPED, "/Triggers/", Trigger.owner CLIPPED, Trigger.trigname CLIPPED, ".html"
  START REPORT TrigBodyRpt TO BodyName

  INITIALIZE TrigBody TO NULL
  OPEN trig_body_curs USING Trigger.trigid, datakey
  FETCH trig_body_curs INTO seqno, TempStr

  WHILE SQLCA.SQLCODE = 0 
    LET TrigBody = TrigBody CLIPPED, TempStr CLIPPED
    FETCH trig_body_curs INTO seqno, TempStr
  END WHILE
  CLOSE trig_body_curs
  OUTPUT TO REPORT TrigBodyRpt(Trigger.*, TrigBody, tabOwner, tabName, datakey)

  LET datakey = "A"
  INITIALIZE TrigBody TO NULL
  OPEN trig_body_curs USING Trigger.trigid, datakey
  FETCH trig_body_curs INTO seqno, TempStr

  WHILE SQLCA.SQLCODE = 0 
    LET TrigBody = TrigBody CLIPPED, TempStr CLIPPED
    FETCH trig_body_curs INTO seqno, TempStr
  END WHILE
  CLOSE trig_body_curs
  OUTPUT TO REPORT TrigBodyRpt(Trigger.*, TrigBody, tabOwner, tabName, datakey)

  FINISH REPORT TrigBodyRpt

  OUTPUT TO REPORT TrigIndexRpt(Trigger.*, tabOwner, tabName)
END FOREACH
FINISH REPORT TrigIndexRpt

IF trigCount = 0 THEN
  START REPORT BlankIndexes TO IdxName
  OUTPUT TO REPORT BlankIndexes("Triggers")
  FINISH REPORT BlankIndexes
END IF
END FUNCTION



#####################################################

REPORT TrigIndexRpt(Trigger, tabOwner, tabName)
DEFINE Trigger RECORD LIKE SYSTRIGGERS.*
DEFINE tabOwner LIKE 'informix'.SYSTABLES.owner
DEFINE tabName LIKE 'informix'.SYSTABLES.tabname
DEFINE hTabname LIKE 'informix'.SYSTABLES.tabname

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
FIRST PAGE HEADER
  PRINT '<HTML>'
  PRINT '  <BODY bgcolor="ffffcc">'
  PRINT '    <CENTER>'
  PRINT '      <TABLE BORDER=1 CELLPADDING=2 BGCOLOR="#336666">'
  PRINT '        <TR BGCOLOR="#CCCC00">'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>TRIGNAME</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>OWNER</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>TRIGID</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>TABLE</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>EVENT</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>OLD</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>NEW</B></FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1><B>MODE</B></FONT></CENTER></TH>'
  PRINT '        </TR>'
 

ON LAST ROW
  PRINT '      </TABLE>'
  PRINT '    </CENTER>'
  PRINT '  </BODY>'
  PRINT '</HTML>'

ON EVERY ROW
  PRINT '        <TR BGCOLOR="#00FFFF">'
  IF Trigger.old IS NULL
  THEN
    LET Trigger.old = '-'
  END IF
  IF Trigger.new IS NULL
  THEN
    LET Trigger.new = '-'
  END IF
  LET hTabname= UPSHIFT(tabName)

  PRINT '          <TD align=left>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              <A HREF="Triggers/', Trigger.owner CLIPPED, Trigger.trigname CLIPPED,
        '.html" TARGET="TrigBody">', Trigger.trigname CLIPPED,'</A>'
  PRINT '            </FONT>'
  PRINT '          </TD>'

  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              ', Trigger.owner CLIPPED
  PRINT '            </FONT>'
  PRINT '          </TD>'

  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              <CENTER>', Trigger.trigid  USING "<<<<&", '</CENTER>'
  PRINT '            </FONT>'
  PRINT '          </TD>'

  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              <CENTER>'
  PRINT '                <A Href="Tables/', tabOwner CLIPPED, hTabname CLIPPED, '.html" TARGET="',tabOwner CLIPPED, tabName Clipped,
        '">', tabName CLIPPED, '</A>'
  PRINT '              </CENTER>'
  PRINT '            </FONT>'
  PRINT '          </TD>'

  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              <CENTER>', Trigger.event, '</CENTER>'
  PRINT '            </FONT>'
  PRINT '          </TD>'

  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              <CENTER>', Trigger.old , '</CENTER>'
  PRINT '            </FONT>'
  PRINT '          </TD>'

  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  PRINT '              <CENTER>', Trigger.new , '</CENTER>'
  PRINT '            </FONT>'
  PRINT '          </TD>'

  PRINT '          <TD>'
  PRINT '            <FONT SIZE=-1>'
  IF Trigger.mode = "D" THEN
    PRINT '              DBA'
  ELSE
    PRINT '              OWNER'
  END IF
  PRINT '            </FONT>'
  PRINT '          </TD>'
  PRINT '        </TR>'

END REPORT

#####################################################
REPORT TrigBodyRpt(Trigger, Body, tabOwner, tabName, datakey)
DEFINE Trigger RECORD LIKE SYSTRIGGERS.*
DEFINE Body      CHAR(10000)
DEFINE tabOwner  LIKE 'informix'.SYSTABLES.owner
DEFINE tabName LIKE 'informix'.SYSTABLES.tabname
DEFINE hTabName LIKE 'informix'.SYSTABLES.tabname
DEFINE datakey   CHAR(1)

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
FIRST PAGE HEADER
  LET hTabName = UPSHIFT(tabName)
  PRINT '<HTML>'
  PRINT '  <BODY BGCOLOR="#FFFFCC">'
  PRINT '    <CENTER>'
  PRINT '      <TABLE BORDER=1 BGCOLOR="#336666">'
  PRINT '        <TR BGCOLOR="#CCCC00">'
  PRINT '          <TH><CENTER><FONT SIZE=-1>TRIGGER NAME</FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1>TRIGGER OWNER</FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1>TRIGGER ID</FONT></CENTER></TH>'
  PRINT '          <TH><CENTER><FONT SIZE=-1>TRIGGER TABLE</FONT></CENTER></TH>'
  PRINT '        </TR>'
  PRINT '        <TR BGCOLOR="#00FFFF">'
  PRINT '          <TD><CENTER>', Trigger.trigname CLIPPED, '</CENTER></TD>'
  PRINT '          <TD><CENTER>', Trigger.owner CLIPPED, '</CENTER></TD>'
  PRINT '          <TD><CENTER>', Trigger.trigid CLIPPED, '</CENTER></TD>'
  PRINT '          <TD><CENTER>'
  PRINT '            <A HREF="../Tables/', tabOwner CLIPPED, hTabName CLIPPED, '.html" TARGET="', 
                       tabOwner CLIPPED, hTabName CLIPPED, '">"', tabOwner CLIPPED, '".', tabName CLIPPED
  PRINT '            </A>'
  PRINT '          </CENTER></TD>'
  PRINT '        </TR>'
  PRINT '      </TABLE>'
  PRINT '    </CENTER>'

ON EVERY ROW
  PRINT '    <BR>'
  IF datakey = "D" THEN
    PRINT '<FONT COLOR="#CC6633">Trigger Header Definition:</FONT>'
  ELSE
    PRINT '<FONT COLOR="#CC66CC">Trigger Action Definition:</FONT>'
  END IF
  PRINT '    <BR>'
  PRINT '    <PRE>'
  PRINT Body CLIPPED
  PRINT '    </PRE>'

ON LAST ROW
  PRINT '  </BODY>'
  PRINT '</HTML>'

END REPORT

######################################################
######################################################
REPORT ViewIndexRpt(tabname, owner)
DEFINE tabname LIKE systables.tabname
DEFINE owner   LIKE systables.owner

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT
FIRST PAGE HEADER
  PRINT '<HTML>'
  PRINT '  <TITLE>Views List</TITLE>'
  PRINT '  <BODY bgcolor="ffffcc">'
  PRINT '    <CENTER>'
  PRINT '      <TABLE BORDER=1 CELLPADDING=2 BGCOLOR="#336666">'
  PRINT '        <TR BGCOLOR="#CCCC00">'
  PRINT '          <TH ><CENTER><FONT SIZE=-1><B>VIEW NAME</FONT></CENTER></TH>'
  PRINT '          <TH ><CENTER><FONT SIZE=-1><B>OWNER</FONT></CENTER></TH>'
  PRINT '        </TR>'

ON EVERY ROW
  PRINT '        <TR BGCOLOR="#00FFFF">'
  PRINT '          <TD><a href="Views/', owner CLIPPED, UPSHIFT(tabname) CLIPPED, '.html" TARGET="ViewBody">', tabname CLIPPED, '</a></TD>'
  PRINT '          <TD>',owner CLIPPED, '</a></TD>'
  PRINT '        <TR>'

ON LAST ROW
  PRINT '      </TABLE>'
  PRINT '    </CENTER>'
  PRINT '  </BODY>'
  PRINT '</HTML>'

END REPORT

#####################################################
REPORT theView(view_name, view_owner, theText)
DEFINE view_name LIKE 'informix'.SYSTABLES.tabname
DEFINE view_owner  LIKE 'informix'.SYSTABLES.owner
DEFINE theText  CHAR(3000)

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT

ON EVERY ROW
  PRINT '<HTML>'
  PRINT '  <TITLE>View Definition for :', view_name CLIPPED, '</TITLE>'
  PRINT '  <BODY bgcolor="ffffcc">'
  PRINT '    <BR><FONT color="990000">View Name : </FONT>', view_name CLIPPED
  PRINT '    <BR><FONT color="990000">View Owner: </FONT>', view_owner CLIPPED
  PRINT '    <BR><BR>'
  PRINT theText CLIPPED
  PRINT '  </BODY>'
  PRINT '</HTML>'

END REPORT

#####################################################
REPORT BlankIndexes(rptName)
DEFINE rptName CHAR(18)

OUTPUT
  TOP MARGIN 0
  BOTTOM MARGIN 0
  LEFT MARGIN 0
  PAGE LENGTH 100

FORMAT

ON EVERY ROW
  PRINT '<HTML>'
  PRINT '  <BODY bgcolor="ffffcc">'
  PRINT '    <CENTER>There were no ', rptName CLIPPED, ' Found.</CENTER>'
  PRINT '  </BODY>'
  PRINT '</HTML>'

END REPORT
