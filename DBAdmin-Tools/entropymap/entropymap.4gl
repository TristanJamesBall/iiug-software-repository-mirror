DATABASE dbadmin@itsoc
MAIN
			
	DEFINE lv_tabname CHAR(20)
	DEFINE lv_dbname CHAR(20)
	DEFINE lv_start CHAR(10)
	DEFINE lv_size, lv_count INTEGER
			
	DEFINE lv_sql CHAR(1000)
			
	DEFINE lv_dbspace CHAR(20)
	DEFINE ln_tabid INTEGER
	DEFINE lc_tabid, lc_oldtabid CHAR(3)
	DEFINE lc_col	CHAR(10)
	DEFINE lc_style CHAR(150)
	DEFINE lv_tab_printed INTEGER
	DEFINE lv_repname CHAR(100)
			
	DEFINE lr_tabs RECORD
			dbname	CHAR(20),
			tabname CHAR(20), 
			startaddr	CHAR(10),
			extsize	INTEGER,
			hexid CHAR(3)
		END RECORD
			
	LET lv_dbspace = ARG_VAL(1)
			
	CREATE TEMP TABLE tt_tabs
			(
			dbname CHAR(20),
			tabname CHAR(20), 
			startaddr	CHAR(10),
			extsize	INTEGER,
			hexid CHAR(3)
			) WITH NO LOG
			
	CREATE TEMP TABLE tt_shadow
			(
			hexid CHAR(3), printed CHAR(1)
			) WITH NO LOG
			
	--- Build the temp tables holding the hex dbspace and tabnum info
	LET lv_sql = 	
			"select name spacename, ",
			" hex(dbsnum)::char(10) hexdbsnum ",
			" from sysmaster:sysdbspaces ",
			" into temp tt_hexdbspaces with no log; ",
			"select dbsname dbname, tabname, ",
			" hex(partnum)::char(10) hextabnum ",
			" from sysmaster:systabnames ",
			" into temp tt_hextabnames with no log; "
			
	PREPARE p_hexinfo FROM lv_sql
	EXECUTE p_hexinfo
			
	LET lv_sql = 
			"select tn.dbname, se.tabname[1,20], hex(se.start), se.size ",
			" from sysmaster:sysextents se, ",
			" tt_hexdbspaces db, tt_hextabnames tn ",
			" where db.hexdbsnum[8,10] = tn.hextabnum[3,5] ",
			" and tn.dbname = se.dbsname ",
			" and tn.tabname = se.tabname ",
			" and db.spacename = \"",lv_dbspace clipped, "\"",
#			" and tn.tabname != \"system-rowid\"",
			"order by 3"
	PREPARE p_tab_to_dbs FROM lv_sql
	DECLARE c_tab_to_dbs CURSOR FOR p_tab_to_dbs
			
	LET lv_sql = "select * from tt_tabs ",
			" where dbname matches ? and tabname matches ?",
			" order by startaddr"
	PREPARE p_tables FROM lv_sql
	DECLARE c_tables CURSOR FOR p_tables 
			
	LET lv_count = 0
	LET ln_tabid = 0
			
	FOREACH c_tab_to_dbs INTO lv_dbname, lv_tabname, lv_start, lv_size
				
		--- Is this table already in the list?
		OPEN c_tables USING lv_dbname, lv_tabname
		FETCH c_tables INTO lr_tabs.*
		LET lc_tabid = lr_tabs.hexid
		IF SQLCA.SQLCODE = 100 THEN
			--- No so give it an id
			LET lc_tabid = to_hex(ln_tabid)
			LET ln_tabid = ln_tabid + 1
		END IF
				
		--- Insert the new record
		INSERT INTO tt_tabs VALUES 
			( lv_dbname, lv_tabname, lv_start, lv_size, lc_tabid)
		INSERT INTO tt_shadow VALUES(lc_tabid, 0)
				
	END FOREACH
			
---	UNLOAD TO "tablist" SELECT * FROM tt_tabs
			
	LET lc_oldtabid="---"
	LET lv_tabname = "*"
	LET lv_dbname = "*"
	INITIALIZE lr_tabs.* TO NULL
	LET lc_col = "lime"
			
	LET lv_repname = "/download/dba/mxp/", lv_dbspace CLIPPED, "entropy.html"
	START REPORT r_styles TO lv_repname

	FOREACH c_tables USING lv_dbname, lv_tabname INTO lr_tabs.*
		IF NOT lc_oldtabid = lr_tabs.hexid THEN

			# New table - but has it already been printed?
			SELECT UNIQUE printed 
				INTO lv_tab_printed
				FROM tt_shadow 
				WHERE hexid = lr_tabs.hexid

			LET lc_col = "lime"
			IF lv_tab_printed = 1 THEN
				LET lc_col = "red"
			END IF

		END IF

		CALL build_style(lc_col, lr_tabs.*) RETURNING lc_style

		OUTPUT TO REPORT r_styles(lc_style, lv_dbspace, lr_tabs.startaddr[1,5])
		UPDATE tt_shadow 
			SET printed = 1 
			WHERE hexid = lr_tabs.hexid
		LET lc_oldtabid = lr_tabs.hexid
				
	END FOREACH
			
	FINISH REPORT r_styles
			
END MAIN
		
		
FUNCTION to_hex(pn_num)
	DEFINE pn_num INTEGER
	DEFINE lc_hex CHAR(10)
			
	DEFINE lv_sql CHAR(200)
			
	LET lv_sql = "select hex(", pn_num, ") from systables where tabid = 99"
	PREPARE p_hex FROM lv_sql
	DECLARE c_hex CURSOR FOR p_hex
			
	FOREACH c_hex INTO lc_hex
		LET lc_hex = lc_hex[8,10]
	END FOREACH
			
	RETURN lc_hex CLIPPED
			
END FUNCTION

{==============================================================================
 Function       : build_style
 ------------------------------------------------------------------------------
 Description    : Create the CSS Style string for the report	
 ------------------------------------------------------------------------------
 On Entry       : lc_col - color; lr_tabs.* - entity info
 On Exit        : lc_style - the style string
 ==============================================================================}
FUNCTION build_style(pc_col, pr_tabs)

	DEFINE pc_col	CHAR(10)
	DEFINE pr_tabs	RECORD
			dbname		CHAR(20),
			tabname		CHAR(20), 
			startaddr	CHAR(10),
			extsize		INTEGER,
			hexid		CHAR(3)
		END RECORD
	DEFINE lc_style CHAR(150)
			
	LET lc_style = 
		"<span  style=\"background-color: ",
		pc_col CLIPPED,
		"\" title=\"",
		pr_tabs.dbname CLIPPED, ".",
		pr_tabs.tabname CLIPPED,
		" @ ", 
		pr_tabs.startaddr CLIPPED,
		", Size: ",
		pr_tabs.extsize USING "<<<<<<<<<<",
		"\">",
		pr_tabs.hexid,
		"</a></span>"

	RETURN lc_style

END FUNCTION # build_style()
		
{==============================================================================
 Report         : r_styles
 ------------------------------------------------------------------------------
 Description    : Output the entropy information for the selected dbspace
 ------------------------------------------------------------------------------
 On Entry: 
	pv_style    : The CSS style information for each entity
	pv_dbspace  : The dbspace being reported on
 ==============================================================================}
REPORT r_styles(pv_style, pv_dbspace, pc_chunk)
			
	DEFINE pv_style CHAR(150)
	DEFINE pv_dbspace CHAR(20)
	DEFINE pc_chunk CHAR(5)
			
	DEFINE rv_count INTEGER
	DEFINE rc_chunk CHAR(5)
			
	OUTPUT
		LEFT MARGIN			0
		RIGHT MARGIN		0
		TOP MARGIN			0
		BOTTOM MARGIN		0
		PAGE LENGTH			66
			
	ORDER EXTERNAL by pv_style
			
	FORMAT
		FIRST PAGE HEADER
			PRINT COLUMN 1, "<!DOCTYPE HTML PUBLIC \"-//W3C//DTD HTML ",
							"4.01 Transitional//EN\">"
			PRINT COLUMN 1, "<html>"
			PRINT COLUMN 1, "<head>"
			PRINT COLUMN 1, "<title>"
			PRINT COLUMN 1, "DBSpace entropy representation - ",
								pv_dbspace CLIPPED
			PRINT COLUMN 1, "</title>"
			PRINT COLUMN 1, "<META HTTP-EQUIV=\"Content-Type\"",
							" CONTENT=\"TEXT/html; charset=UTF-8\">"
			PRINT COLUMN 1, "</head>"
			PRINT COLUMN 1, "<body>"
			PRINT COLUMN 1, "<font face=\"courier new\""

			LET rv_count = 1
			LET rc_chunk = "-----"

		ON EVERY ROW
			IF rc_chunk != pc_chunk THEN
				PRINT COLUMN 1, "<p>"
				PRINT COLUMN 1, "<span style=\"border: solid 1px black;",
								"font-weight: bold; ",
								"background-color: yellow \">"
				PRINT COLUMN 1, pv_dbspace CLIPPED 
				PRINT COLUMN 1, " extents in Chunk ", pc_chunk CLIPPED
				PRINT COLUMN 1, "</span><br>"
				LET rv_count = 1
			END IF
			PRINT COLUMN 1, pv_style
			LET rv_count = rv_count + 1
			IF rv_count > 25 THEN
				PRINT COLUMN 1, "<br>"
				LET rv_count = 1
			END IF
			LET rc_chunk = pc_chunk

		ON LAST ROW
			PRINT COLUMN 1, "</body>"
			PRINT COLUMN 1, "</html>"
			
END REPORT # r_styles()
		
