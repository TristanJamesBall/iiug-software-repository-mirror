package de.guncon.jloader;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.sql.Connection;
import java.sql.Driver;
import java.sql.DriverManager;
import java.util.Vector;
import de.guncon.dbtools.loader.LoadFrom;
import de.guncon.dbtools.loader.UnloadTo;

/**
 * Commandshell utility for batch loading and unloading similar to the informix load/unload commands via jdbc.<br>
 * Usage:<br><pre>
 * java de.guncon.jloader.JLoader [Driver] [URL] [BatchFile] {'-c'} {'DEBUG'}<br>
 * [Driver]   : Fully qualified package/class name of the JDBC driver.<br>
 * [URL]      : JDBC Url using the driver.<br>
 * [BatchFile]: Batchfile with executable SQL-statements separated by linefeed/newline.<br>
 * {'-c'}     : Tells the program to continue on non fatal errors in command loop.(optional)<br>
 * {'DEBUG'}  : *VERY* verbose output.(optional)</pre>
 * @version 1.0 (Informix), release-date 16.02.2005  
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public class JLoader {
   
   /**
    * [URL]      : JDBC Url for the driver.
    */
   private String jdbcURL=null;
   /**
    * [BatchFile]: Batchfile with executable SQL-statements separated by linefeed/newline.
    */
   private File batchFile=null;
   /**
    * Continue on ERROR.
    * Continues on Exception in command loop/list.
    */
   private boolean contOnError=false;
   /**
    * Switch to debugmode.
    * Debugmode (very verbose reporting) is activated through the command line parameter 'debug' (added as last parameter).
    */
   private boolean debugMode=false;
   /**
    * Vector containing the parsed commands contained within the batch file.
    */
   private Vector commandLines=new Vector ();
   
   /**
    * Creates a new instance of JLoader.
    * @param args the command line arguments
    */
   public JLoader (String[] args) {
      if (!this.initParams (args) || !this.parseCommand ()) {
         showUsage ();
         exit (1);
      }
      System.out.print ("Executing "+this.commandLines.size ()+" commands");
      if (this.debugMode) System.out.print ("[DEBUG] on "+this.jdbcURL);
      System.out.println ();
      try {
         Connection con = DriverManager.getConnection (this.jdbcURL);
         if (this.debugMode) System.out.println ("[DEBUG]Connected to database.");
         for (int i=0;i<this.commandLines.size ();i++) {
            String command=null;
            try {
               command = (String)this.commandLines.get (i);
               if (command == null) {
                  System.err.println ("Error executing command "+i+"|"+command+"");
                  continue;
               } else if (command.trim ().startsWith ("--")) {
                  System.out.println ("SQL comment ignored. "+command.trim ());
               } else if (command.trim ().startsWith ("LOAD") || (command.trim ().length()>3 && command.trim ().substring (0,4).equalsIgnoreCase ("LOAD"))) {
                  System.out.println ("Calling LoadFrom. "+command.trim ());
                  LoadFrom.doLoad (con, command.trim (), this.debugMode);
               } else if (command.trim ().startsWith ("UNLOAD")|| (command.trim ().length()>5 && command.trim ().substring (0,6).equalsIgnoreCase ("UNLOAD"))) {
                  System.out.println ("Calling UnloadTo. "+command.trim ());
                  UnloadTo.doUnLoad (con, command.trim (), this.debugMode);
               } else {
                  System.out.println ("Execute SQL statement. "+command.trim ());
                  con.createStatement ().execute (command.trim ());
               }
            } catch (Exception n) {
               System.err.println ("Error executing command "+i+"|"+command+"");
               System.err.println ("Exception: "+n.getMessage ());
               if (!this.contOnError) break;
            }
         }
      } catch (Exception m) {
         System.err.println ("Exception in cmd-loop: "+m.getMessage ());
      }
   }
   
   /**
    * Parsing the given command line parameters.
    * @param args the command line arguments
    * @return true if parsing worked out, else false
    */
   private boolean initParams (String[] args) {
      if (args.length >= 4 && args[args.length-1].equalsIgnoreCase ("debug"))debugMode=true;
      if (args[0] == null || args[0].trim ().length () == 0) {
         System.err.println ("Parameter error: No JDBC Driver given!");
         return false;
      } else {
         try {
            if (this.debugMode) System.out.println ("[DEBUG]Trying to load Driver '"+args[0]+"'");
            DriverManager.registerDriver ((Driver)Class.forName (args[0]).newInstance ());
            if (this.debugMode) System.out.println ("[DEBUG]Driver loaded.");
         } catch (Exception e) {
            System.err.println ("Parameter error: Wrong Driver or Driver not found! Exception: "+e.getMessage ());
            return false;
         }
      }
      if (args[1] == null || args[1].trim ().length () == 0) {
         System.err.println ("Parameter error: No JDBC Url given!");
         return false;
      } else {
         this.jdbcURL = args[1];
         if (this.debugMode) System.out.println ("[DEBUG]JDBC Url: '"+this.jdbcURL+"'");
      }
      if (args[2] == null || args[2].trim ().length () == 0) {
         System.err.println ("Parameter error: No Batchfile given!");
         return false;
      } else {
         this.batchFile = new File (args[2]);
         if (this.debugMode) System.out.println ("[DEBUG]Batchfile: '"+this.batchFile.getAbsolutePath ()+"'");
      }
      if (args.length >= 4 && args[3] != null) {
         this.contOnError = (args[3].equalsIgnoreCase ("-c"));
         if (this.debugMode) System.out.println ("[DEBUG]Continue on error: '"+this.contOnError+"'");
      }
      return true;
   }
   
   /**
    * Parsing the given batchfile.
    * @return true if parsing worked out, else false
    */
   private boolean parseCommand () {
      if (this.batchFile == null || !this.batchFile.canRead () || !this.batchFile.isFile ()) {
         System.err.println ("Parameter error: Cannot parse batchfile!");
         return false;
      } else {
         try {
            if (this.debugMode) System.out.println ("[DEBUG]Trying to read batchfile.");
            BufferedReader cmdBR = new BufferedReader (new FileReader (this.batchFile));
            String temp;
            while ((temp=cmdBR.readLine ()) != null) {
               if (temp.trim ().length ()>0) {
                  this.commandLines.add (temp);
                  if (this.debugMode) System.out.println ("[DEBUG]added: "+temp);
               } else if (this.debugMode) System.out.println ("[DEBUG]empty line!");
            }
            if (this.debugMode) System.out.println ("[DEBUG]batchfile read.");
         } catch (Exception e) {
            System.err.println ("Parameter error: Error reading batchfile! Exception: "+e.getMessage ());
            return false;
         }
      }
      return true;
   }
   
   /**
    * Show usage notice.
    */
   public static void showUsage () {
      System.out.println ("Usage:");
      System.out.println ("java de.guncon.jloader.JLoader <Driver> <URL> <BatchFile>");
      System.out.println ("<Driver>   : Fully qualified package/class name of the JDBC driver.");
      System.out.println ("<URL>      : JDBC Url using the driver.");
      System.out.println ("<BatchFile>: Batchfile with executable SQL-statements separated by");
      System.out.println ("             linefeed/newline.");
      System.out.println ("{'-c'}     : Tells the program to continue on non fatal errors in command loop.");
      System.out.println ("             (optional)");
   }
   
   /**
    * Exit application (and JVM).
    * @param returncode Returncode for shell batches.
    */
   public static void exit (int returncode) {
      System.exit (returncode);
   }
   
   /**
    * Main routine, usage:
    * @param args command line parameters.
    */
   public static void main (String[] args) {
      System.out.println ("JLoader Un/Load-Tool Version 1.0 (c) 2005 GunCon IT-Systemanalyse");
      if (args == null || args.length < 3) {
         if (args.length == 0)
            System.err.println ("Parameter error: No Parameters given at all!");
         else
            System.err.println ("Parameter error: Not enough Parameters given! ["+args.length+"]");
         showUsage ();
         exit (0);
      } else
         new JLoader (args);
   }
   
}
