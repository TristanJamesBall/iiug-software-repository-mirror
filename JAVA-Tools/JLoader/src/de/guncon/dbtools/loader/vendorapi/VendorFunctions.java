package de.guncon.dbtools.loader.vendorapi;

import de.guncon.dbtools.loader.io.TokenFileReader;
import de.guncon.dbtools.loader.io.TokenFileWriter;
import java.io.Reader;
import java.io.Writer;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;

/**
 * Interface containing the relevant functions to implement database dependent code.
 * @version 1.0 (Informix), release-date 16.02.2005  
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public interface VendorFunctions {
   /**
    * Format a field according to it's SQL type.
    * @param idx index of that field
    * @throws java.sql.SQLException if an error occurs while formatting 
    * @return formatted string
    */
   abstract public String formatField (int idx) throws SQLException;
   /**
    * set the java.sql.ResultSet to work on
    * @param rs ResultSet
    */
   abstract public void setResultSet (ResultSet rs);
   /**
    * set the java.sql.ResultSetMetaData to work on
    * @param rsmd ResultSetMetaData
    */
   abstract public void setResultSetMetaData (ResultSetMetaData rsmd);
   /**
    * load data from the TokeFileReader into the jdbc connection
    * @param tfr the Reader to read from
    * @param con jdbc connection to write to
    * @throws java.sql.SQLException if an error while reading or writing occurs
    * @return loaded rows
    */
   abstract public int doLoad (TokenFileReader tfr, Connection con) throws SQLException;
   /**
    * unload data from the jdbc connection and write into the TokeFileWriter
    * @param tfw TokelFileWriter to write to
    * @param con jdbc connection to read from
    * @throws java.sql.SQLException if an error while reading or writing occurs
    * @return unloaded rows
    */
   abstract public int doUnload (TokenFileWriter tfw, Connection con) throws SQLException;
}
