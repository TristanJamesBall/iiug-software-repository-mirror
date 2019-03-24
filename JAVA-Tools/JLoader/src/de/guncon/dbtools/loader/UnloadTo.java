package de.guncon.dbtools.loader;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.StringTokenizer;
import de.guncon.util.StringTool;
import de.guncon.dbtools.loader.io.TokenFileWriter;
import de.guncon.dbtools.loader.vendorapi.VendorFuncManager;
import de.guncon.dbtools.loader.vendorapi.VendorFunctions;
import de.guncon.dbtools.loader.CommandObject;


/**
 * Unload data from a database into an Informix compatible unload file.
 * @version 1.0 (Informix), release-date 16.02.2005
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public class UnloadTo {
   /**
    * This will try to find a corresponding VendorFunctions class  for the given jdbc 
    * connection and parse & execute the command line.
    * @param con java.sql.Connection to use.
    * @param command commandline to interpret.
    * @param debug switch to debug-mode (or not).
    * @throws java.sql.SQLException thrown if anything happens. ;-)
    */
   public static void doUnLoad (Connection con, String command, boolean debug) throws SQLException {
      try {
         CommandObject lcmd = parseCommand (command,debug);
         lcmd.dbmd = con.getMetaData ();
         if (debug) {
            System.out.println ("[DEBUG]Command: ");
            if (lcmd.dumpFile != null)
               System.out.println ("[DEBUG]File "+lcmd.dumpFile.getName ());
            System.out.println ("[DEBUG]Delimiter "+lcmd.delimiter);
            System.out.println ("[DEBUG]Select "+lcmd.query);
         }
         if (lcmd.dumpFile == null) throw new SQLException ("No file, can not write");
         else if (lcmd.dumpFile.exists ()) {
            if (lcmd.dumpFile.length () > 0) throw new SQLException ("File exists and length>0");
            else if (!lcmd.dumpFile.canWrite ()) throw new SQLException ("File not writeable");
         } else if (lcmd.dumpFile.createNewFile ()) {
            if (!lcmd.dumpFile.canWrite ()) throw new SQLException ("File not writeable");
         } else throw new SQLException ("Could not create file");
         
         
         VendorFunctions vFunc = VendorFuncManager.getDbsDependendFunctions (lcmd, debug);
         TokenFileWriter unloadFileW = new TokenFileWriter (new FileWriter (lcmd.dumpFile),lcmd.getDelimiterChar ());
         int countcount = vFunc.doUnload (unloadFileW, con);
         if (debug) System.out.println ("[DEBUG] closing all");
         unloadFileW.flush ();
         unloadFileW.close ();
         System.out.println ("UnLoaded "+countcount+" lines to "+lcmd.dumpFile.getName ());
      } catch (IOException ix) {
         throw new SQLException (ix.getMessage ());
      }
   }
   
   /**
    * Parses given command line and returns a de.guncon.dbtools.loader.CommandObject.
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
         if (temp.equalsIgnoreCase ("UNLOAD")) continue;
         else if (temp.equalsIgnoreCase ("TO")) continue;
         else if (temp.equalsIgnoreCase ("DELIMITER")) continue;
         else if (temp.equalsIgnoreCase ("SELECT")) {
            int selectIdx = command.indexOf (temp);
            lcmd.query = command.substring (selectIdx);
            if (lcmd.delimiter == null) lcmd.setDelimiter (CommandObject.STANDARD_DELIMITER);
            continue;
         } else {
            if (lcmd.dumpFile == null) lcmd.dumpFile = new File (ignoreQuotes (temp));
            else if (lcmd.delimiter == null) lcmd.setDelimiter (ignoreQuotes (temp));
         }
      }
      return lcmd;
   }
   
   /**
    * Convenience, ignores singel and double quotes.
    * Uses de.guncon.util.StringTool.
    * @param str parseable String.
    * @return parsed (and possibly corrected) String
    */
   private static String ignoreQuotes (String str) {
      return StringTool.ignoreQuotes ("\"",StringTool.ignoreQuotes ("'",str));
   }
}
