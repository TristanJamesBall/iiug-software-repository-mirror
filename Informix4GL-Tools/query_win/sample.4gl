DATABASE eunice   #<<<<------ You'll need to change this
MAIN
DEFINE l_text    CHAR(500),
       l_table   CHAR(20),
       l_column  CHAR(20)

   LET l_text = "First we'll list all the columns in 'syscolumns' ",
                "and return the column name selected"

   CALL message_prompt(l_text,"")
   LET l_text = "SELECT colname{0}, colno{0}, tabname{k15}, colname{k20} ",
                 " FROM systables, syscolumns ",
                " WHERE tabname = 'syscolumns' ",
                  " AND systables.tabid = syscolumns.tabid ",
                 "ORDER BY colno"
   LET l_column = query_window(l_text, "Table,Column", 1, "")

   LET l_text = "You selected ",l_column CLIPPED,". ",
                "Now I'll force you to do a Query by example first, ",
                "and will return 2 values to the calling function."
   CALL message_prompt(l_text,"")

   LET l_text = "SELECT tabname{k15}, colname{k20}, colno{6.1} ",
                 " FROM systables, syscolumns ",
                " WHERE systables.tabid = syscolumns.tabid ",
                 "ORDER BY tabname, colno"
   CALL query_window(l_text, "Table,Column,ColNo", 2, "FQ") RETURNING l_table, 
                                                                      l_column

   LET l_text = "You selected column ",l_column CLIPPED," from table ",
                l_table CLIPPED,". Now I'm really going to show off with ",
                "a list of tables and their average column length (not ",
                "that it means anything)."
   CALL message_prompt(l_text,"")

   LET l_text = "SELECT tabname{k15}, AVG(collength){10.2} ",
                 " FROM systables, syscolumns ",
                " WHERE systables.tabid = syscolumns.tabid ",
                " GROUP BY tabname",
                " ORDER BY tabname"
   CALL query_window(l_text, "Table,AvgColsize", 1, "") RETURNING l_table

   LET l_text = "You selected '",l_table CLIPPED,"'.<",
                "Detailed instructions on how to use ",
                "the 'query_window' function are included in coxxq01.4gl. ",
                "Feel free to perform your own tests. I'd appreciate hearing ",
                "about any bugs or comments ASAP!<Thanks for your time,<",
                "kerry@kcbbs.gen.nz"
   CALL message_prompt(l_text, "")
END MAIN

