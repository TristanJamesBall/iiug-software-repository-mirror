/*
 * LoadCommand.java
 *
 * Created on 21. Februar 2005, 13:46
 */

package de.guncon.dbtools.loader;

import java.io.File;
import java.sql.DatabaseMetaData;

/**
 * Parameter object for 'load from'/'unload to' commands.
 * @version 1.0 (Informix), release-date 16.02.2005  
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public class CommandObject {
   
   /**
    * Standard delimiter for unload files '|'
    */
   public static final char STANDARD_DELIMITER='|';
   
   /**
    * Unload (a.k.a. dump) file
    */
   public File dumpFile=null;
   /**
    * Current delimiter character
    */
   public Character delimiter=null;
   /**
    * Current database schema
    */
   public String schema=null;
   /**
    * Current table
    */
   public String table=null;
   /**
    * Parsed raw value for table, commonly this is something like: {path.in.schema.}table
    */
   public String tableRAW=null;
   /**
    * List of the columns to include in the SQL-statement
    */
   public String[] columnNames=null;
   /**
    * Datatypes for the columnlist
    */
   public int[] sqlTypes=null;
   /**
    * SQL query string
    */
   public String query=null;
   /**
    * Database Meta Data for the selected jdbc connection
    */
   public DatabaseMetaData dbmd=null;
   
   /**
    * Get the current delimiter as char
    * @return delimiter
    */
   public char getDelimiterChar() {
      if (this.delimiter != null) return this.delimiter.charValue ();
      else return this.STANDARD_DELIMITER;
   }
   /**
    * Get the current delimiter as string (of length()==1)
    * @return delimiter
    */
   public String getDelimiterString() {
      if (this.delimiter != null) return this.delimiter.toString ();
      else return ""+this.STANDARD_DELIMITER;
   }
   /**
    * Set the current delimiter as string (must be of length()==1)
    * @param delim current delimiter
    */
   public void setDelimiter(String delim) {
      if (delim == null || delim.trim ().length () != 1) this.delimiter = new Character(this.STANDARD_DELIMITER);
      else this.delimiter = new Character(delim.trim ().charAt (0));
   }
   /**
    * Set the current delimiter as char
    * @param delim current delimiter
    */
   public void setDelimiter(char delim) {
      this.delimiter = new Character(delim);
   }
}
