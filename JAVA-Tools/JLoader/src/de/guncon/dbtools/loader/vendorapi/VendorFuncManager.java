package de.guncon.dbtools.loader.vendorapi;

import de.guncon.dbtools.loader.CommandObject;
import java.sql.DatabaseMetaData;
import java.sql.SQLException;

/**
 * Identifies current connection and chooses appropriate VendorFunctions module.
 * @version 1.0 (Informix), release-date 16.02.2005  
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public class VendorFuncManager {
   
   /**
    * Creates a new instance of VendorFunctions (vendor specific code).
    * If no matching module is found returning UnknownVendorFunctions, 
    * which will work in some cases, but has limited (means: is probably 
    * going to fail) binary and datetime / date / time support.
    * @param lcmd parsed command line as de.guncon.dbtools.loader.CommandObject.
    * @param debug switch to debug-mode (or not).
    * @return instance of VendorFunctions
    */
   public static VendorFunctions getDbsDependendFunctions (CommandObject lcmd, boolean debug) {
      try {
         if (debug) System.out.println ("[DEBUG]RDBMS_Name: '"+lcmd.dbmd.getDatabaseProductName ()+"'");
         if (debug) System.out.println ("[DEBUG]RDBMS_Ver: '"+lcmd.dbmd.getDatabaseProductVersion ()+"'");
         if (debug) System.out.println ("[DEBUG]Driver_Name: '"+lcmd.dbmd.getDriverName ()+"'");
         if (debug) System.out.println ("[DEBUG]Driver_Ver: '"+lcmd.dbmd.getDriverVersion ()+"'");
         // Decide what to give...
         if (lcmd.dbmd.getDatabaseProductName () != null && lcmd.dbmd.getDatabaseProductName ().startsWith ("Informix")){
            System.out.println ("Using module for '"+lcmd.dbmd.getDatabaseProductName ()+"'.");
            return new InformixIDS (lcmd,debug);
         } else {
            System.out.println ("Using generic module.");
            return new UnknownRDBMS (lcmd, debug);
         }
      } catch (SQLException s) {
         return null;
      }
   }
   
}
