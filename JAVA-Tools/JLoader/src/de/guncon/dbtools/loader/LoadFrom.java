
package de.guncon.dbtools.loader;

import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.util.StringTokenizer;
import java.util.Vector;
import de.guncon.util.StringTool;
import de.guncon.dbtools.loader.io.TokenFileReader;

import de.guncon.dbtools.loader.vendorapi.VendorFuncManager;
import de.guncon.dbtools.loader.vendorapi.VendorFunctions;
import de.guncon.dbtools.loader.CommandObject;

/**
 * Load data from an Informix compatible unload file (dbexport/unload to) into a database.
 * @version 1.0 (Informix), release-date 16.02.2005  
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public class LoadFrom {
   /**
    * This will try to find a corresponding VendorFunctions class  for the given jdbc 
    * connection and parse & execute the command line.
    * @param con java.sql.Connection to use.
    * @param command commandline to interpret.
    * @param debug switch to debug-mode (or not).
    * @throws java.sql.SQLException thrown if anything happens. ;-)
    */
   public static void doLoad (Connection con, String command, boolean debug) throws SQLException {
      try {
         CommandObject lcmd = parseCommand (command,debug);
         lcmd.dbmd = con.getMetaData ();
         if (debug) {
            System.out.println ("[DEBUG]Command: ");
            if (lcmd.dumpFile != null)
               System.out.println ("[DEBUG]File "+lcmd.dumpFile.getName ());
            System.out.println ("[DEBUG]Delimiter "+lcmd.delimiter);
            System.out.println ("[DEBUG]Schema "+lcmd.schema);
            System.out.println ("[DEBUG]Table "+lcmd.table);
            System.out.println ("[DEBUG]Schema.Table "+lcmd.tableRAW);
            if (lcmd.columnNames != null && lcmd.columnNames.length > 0) {
               System.out.print ("[DEBUG]Columns "+lcmd.columnNames[0]);
               for (int j=1;j<lcmd.columnNames.length;j++){
                  System.out.print (","+lcmd.columnNames[j]);
               }
               System.out.print ("\n");
               findColumnTypes (con, lcmd, debug);
            }
         }
         if (lcmd.columnNames == null) {
            findColumnNames (con, lcmd, debug);
            if (debug) {
               System.out.print ("[DEBUG]Columns (from DBS) ");
               if (lcmd.columnNames != null && lcmd.columnNames.length > 0) {
                  System.out.print (lcmd.columnNames[0]);
                  for (int j=1;j<lcmd.columnNames.length;j++){
                     System.out.print (","+lcmd.columnNames[j]);
                  }
                  System.out.print ("\n");
               }
            }
         }
         if (lcmd.columnNames == null || lcmd.columnNames.length == 0) throw new SQLException ("No columns to insert or table not found. Check statement and/or schema");
         VendorFunctions vFunc = VendorFuncManager.getDbsDependendFunctions (lcmd, debug);
         TokenFileReader loadFileR = new TokenFileReader (new FileReader (lcmd.dumpFile),lcmd.getDelimiterChar ());
         if (debug) System.out.println ("[DEBUG] LoadFile opened");
         int countcount=vFunc.doLoad (loadFileR,con);
         if (debug) System.out.println ("[DEBUG] closing LoadFile");
         loadFileR.close ();
         System.out.println ("Loaded "+countcount+" lines from "+lcmd.dumpFile.getName ());
      } catch (IOException ix) {
         throw new SQLException (ix.getMessage ());
      }
   }
   
   /**
    * method finds column names and SQL types for the requested table.
    * @param con java.sql.Connection to use.
    * @param commandObject parsed command line.
    * @param debug switch to debug-mode (or not).
    * @throws java.sql.SQLException thrown if anything happens. ;-)
    */
   protected static void findColumnNames (Connection con, CommandObject commandObject, boolean debug) throws SQLException {
      try {
         System.out.println ("boo");
         DatabaseMetaData dbmd = con.getMetaData ();
         if (debug) System.out.println ("[DEBUG]ColNames:DBSMeta "+dbmd.getDatabaseProductName ()+" "+dbmd.getDatabaseProductVersion ());
         ResultSet rs = dbmd.getColumns (con.getCatalog (),commandObject.schema,commandObject.table,null);//dbmd.getSchemas ();
         ResultSetMetaData rsmd = rs.getMetaData ();
         Vector vecTmp = new Vector ();
         Vector vecTTmp = new Vector ();
         if (debug) System.out.print ("[DEBUG]SQL ColName,Type\t");
         while (rs.next ()) {
            if (debug) System.out.print (rs.getString ("column_name")+","+rs.getInt ("data_type")+"\t");
            vecTmp.add (rs.getString ("column_name"));
            vecTTmp.add (new Integer(rs.getInt ("data_type")));
         }
         if (debug) System.out.println ();
         if (vecTmp != null && vecTmp.size () > 0) {
            commandObject.columnNames = new String[vecTmp.size ()];
            commandObject.sqlTypes = new int[vecTTmp.size ()];
            for (int i=0;i<commandObject.columnNames.length;i++) {
               commandObject.columnNames[i] = (String)vecTmp.get (i);
               commandObject.sqlTypes[i] = ((Integer)vecTTmp.get (i)).intValue ();
            }
         }
      } catch (Exception e) {
         throw new SQLException ("findColumnNames:" + e.getMessage ());
      }
   }

   /**
    * method finds SQL types for the requested columns.
    * @param con java.sql.Connection to use.
    * @param commandObject parsed command line.
    * @param debug switch to debug-mode (or not).
    * @throws java.sql.SQLException thrown if anything happens. ;-)
    */
   protected static void findColumnTypes (Connection con, CommandObject commandObject, boolean debug) throws SQLException {
      try {
         ResultSet rs=null;
         DatabaseMetaData dbmd = commandObject.dbmd;
         if (debug) System.out.println ("[DEBUG]ColTypes:DBSMeta "+dbmd.getDatabaseProductName ()+" "+dbmd.getDatabaseProductVersion ());
         commandObject.sqlTypes = new int[commandObject.columnNames.length];
         if (debug) System.out.print ("[DEBUG]SQL Types\t");
         for (int i=0;i<commandObject.columnNames.length;i++){
            rs = dbmd.getColumns (con.getCatalog (),commandObject.schema,commandObject.table,commandObject.columnNames[i]);
            if (rs.next ())
               commandObject.sqlTypes[i] = rs.getInt ("data_type");
            if (debug) System.out.print (commandObject.sqlTypes[i]+"\t");
         }
         if (debug) System.out.println ();
      } catch (Exception e) {
         throw new SQLException ("findColumnTypes:" + e.getMessage ());
      }
   }

   /**
    * Parses given command line and returns as de.guncon.dbtools.loader.CommandObject.
    * @param command command line.
    * @param debug switch to debug-mode (or not).
    * @return parsed command line as de.guncon.dbtools.loader.CommandObject.
    */
   protected static CommandObject parseCommand (String command, boolean debug) {
      if (debug) System.out.println ("[DEBUG]Parse "+command);
      CommandObject lcmd = new CommandObject ();
      String tmp_cmd = new String(command);
      int idxc = command.indexOf (';');
      if (idxc == 0) 
         return null;
      else if (idxc > 0) 
         tmp_cmd = command.substring (0,idxc);
      
      if (debug) System.out.println ("[DEBUG]ParseClean "+tmp_cmd);
      StringTokenizer strTok = new StringTokenizer (tmp_cmd);
      while (strTok.hasMoreTokens ()) {
         String temp = strTok.nextToken ();
         if (temp.equalsIgnoreCase ("LOAD")) continue;
         else if (temp.equalsIgnoreCase ("FROM")) continue;
         else if (temp.equalsIgnoreCase ("DELIMITER")) continue;
         else if (temp.equalsIgnoreCase ("INSERT")) {
            if (lcmd.delimiter == null) lcmd.setDelimiter (CommandObject.STANDARD_DELIMITER);
            continue;
         } else if (temp.equalsIgnoreCase ("INTO")) continue;
         else {
            if (lcmd.dumpFile == null) lcmd.dumpFile = new File (ignoreQuotes (temp));
            else if (lcmd.delimiter == null) lcmd.setDelimiter (ignoreQuotes (temp));
            else if (lcmd.table == null) {
               String m00Tmp = ignoreQuotes (temp);
               int schemaIdx = m00Tmp.indexOf ('.');
               if (schemaIdx > 0) {
                  lcmd.tableRAW = m00Tmp;
                  lcmd.schema = m00Tmp.substring (0, schemaIdx);
                  lcmd.table = m00Tmp.substring (schemaIdx+1);
               } else {
                  lcmd.table = m00Tmp;
                  lcmd.tableRAW = m00Tmp;
               }
            } else if (lcmd.columnNames == null) {
               StringTokenizer strTokF = new StringTokenizer (StringTool.ignoreBraces ("(",")",temp),",");
               lcmd.columnNames = new String[strTokF.countTokens ()];
               int i = 0;
               while (strTokF.hasMoreTokens ()) {
                  lcmd.columnNames[i] = strTokF.nextToken ();
                  if (debug) System.err.println ("columnToken: "+lcmd.columnNames[i]+"!");
                  i++;
               }
            }
         }
      }
      return lcmd;
   }
   
   /**
    * Convenience, ignores single and double quotes.
    * Uses de.guncon.util.StringTool.
    * @param str parseable String.
    * @return parsed (and possibly corrected) String
    */
   private static String ignoreQuotes (String str) {
      return StringTool.ignoreQuotes ("\"",StringTool.ignoreQuotes ("'",str));
   }
   
}
