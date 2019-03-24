package de.guncon.dbtools.loader.vendorapi;

import de.guncon.dbtools.loader.CommandObject;
import de.guncon.util.StringTool;
import de.guncon.dbtools.loader.io.TokenFileReader;
import de.guncon.dbtools.loader.io.TokenFileWriter;
import java.io.IOException;
import java.io.InputStream;
import java.io.Reader;
import java.io.Writer;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Types;

/**
 * Generalized Functions for almost any database system<br>
 * (e.g. the SQL-Server jdbc Driver from Microsoft is not capable of handling binary content)
 * @version 1.0 (Informix), release-date 16.02.2005  
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public class UnknownRDBMS implements VendorFunctions {
   
   /**
    * Current java.sql.ResultSetMetaData
    */
   protected ResultSetMetaData rsmd;
   /**
    * Current java.sql.ResultSet
    */
   protected ResultSet rs;
   /**
    * Current CommandObject
    */
   protected CommandObject lcmd;
   /**
    * Switch to debugmode.
    * Debugmode (very verbose reporting)
    */
   protected boolean debug;
      
   /**
    * Creates a new instance of VendorFunctions for an UnknownRDBMS
    * @param lcmd CommandObject to work on
    * @param debug switch to debug state (or not)
    */
   public UnknownRDBMS (CommandObject lcmd, boolean debug) {
      this.lcmd = lcmd;
      this.debug = debug;
   }
   /**
    * set the java.sql.ResultSet to work on
    * @param rs ResultSet
    */
   public void setResultSet (ResultSet rs) {
      this.rs = rs;
   }
   /**
    * set the java.sql.ResultSetMetaData to work on
    * @param rsmd ResultSetMetaData
    */
   public void setResultSetMetaData (ResultSetMetaData rsmd) {
      this.rsmd = rsmd;
   }
   
   /**
    * Format a field according to it's SQL type.
    * @param idx index of that field
    * @throws java.sql.SQLException if an error occurs while formatting 
    * @return formatted string
    */
   public String formatField (int idx) throws SQLException {
      if (rs == null || rsmd == null)
         return null;

      Object temp = null;
      switch (rsmd.getColumnType (idx)) {
         case Types.FLOAT:
            temp = new Float (rs.getFloat (idx));
            if (rs.wasNull ()) temp = null;
            break;
         case Types.DOUBLE:
         case Types.REAL:
            temp = new Double (rs.getDouble (idx));
            if (rs.wasNull ()) temp = null;
            break;
         case Types.TINYINT:
         case Types.SMALLINT:
            temp = new Short (rs.getShort (idx));
            if (rs.wasNull ()) temp = null;
            break;
         case Types.INTEGER:
            temp = new Integer (rs.getInt (idx));
            if (rs.wasNull ()) temp = null;
            break;
         case Types.BIGINT:
            temp = new Long (rs.getLong (idx));
            if (rs.wasNull ()) temp = null;
            break;
         case Types.CHAR:
         case Types.DATE:
         case Types.TIME:
         case Types.TIMESTAMP:
         case Types.VARCHAR:
            temp = StringTool.trimRight (StringTool.escSpecialChar (this.lcmd.getDelimiterString (),rs.getString (idx)));
            break;
         case Types.DECIMAL:
         case Types.NUMERIC:
            temp = StringTool.removeTrailingZero (StringTool.trimRight (rs.getString (idx)));
            break;
         case Types.NULL:
            temp = null;
            break;
         case Types.ARRAY:
         case Types.BINARY:
         case Types.BIT:
         case Types.BLOB:
         case Types.BOOLEAN:
         case Types.CLOB:
         case Types.DATALINK:
         case Types.DISTINCT:
         case Types.JAVA_OBJECT:
         case Types.OTHER:
         case Types.REF:
         case Types.STRUCT:
         case Types.VARBINARY:
         case Types.LONGVARCHAR:
         default:
            throw new SQLException ("columntype not supported.");
      }
      if (temp != null)
         return temp.toString ();
      else
         return null;
   }   

   /**
    * load data from the TokeFileReader into the jdbc connection
    * @param tfr the Reader to read from
    * @param con jdbc connection to write to
    * @throws java.sql.SQLException if an error while reading or writing occurs
    * @return loaded rows
    */
   public int doLoad (TokenFileReader tfr, Connection con) throws SQLException {
      String SQLINSERT = "INSERT INTO " + this.lcmd.tableRAW;
      String fields="(",values="(";
      fields+=this.lcmd.columnNames[0];values+="?";
      for (int i=1;i<this.lcmd.columnNames.length;i++) {
         fields+=","+this.lcmd.columnNames[i];values+=",?";
      }
      fields+=")";values+=")";
      SQLINSERT += " " + fields + " VALUES " + values;
      if (debug) System.out.println ("[DEBUG]Prepare "+SQLINSERT);
      PreparedStatement prepSt = con.prepareStatement (SQLINSERT);
      
      int countcount = 0;
      try{
         while (tfr.state () != TokenFileReader.EOF) {
            if (this.debug) System.out.print ("[DEBUG]");
            int j;
            for (j=1;j<lcmd.columnNames.length+1;j++) {
               switch (lcmd.sqlTypes[j-1]) {
                  case Types.BLOB:
                  case Types.CLOB:
                  case Types.LONGVARBINARY:
                  case Types.LONGVARCHAR:
                  case Types.VARBINARY:
                     InputStream iS = tfr.readHexStreamToken ();
                     prepSt.setBinaryStream (j,iS,tfr.getLastBinaryLength ());
                     if (this.debug) System.out.print ("BINARY("+tfr.getLastBinaryLength ()+")|");
                     break;
                  default:
                     String tElement = tfr.readToken ();
                     prepSt.setString (j,tElement);
                     if (this.debug) System.out.print (tElement+"|");
               }
               if (tfr.state () == TokenFileReader.EOF) break;
            }
            if (j != lcmd.columnNames.length) {
               break;
            }
            tfr.skipNewline ();
            prepSt.executeUpdate ();
            countcount++;
            if (this.debug) System.out.println (" line "+countcount+" added.");
         }
         if (this.debug) System.out.println ("[DEBUG]End of LoadFile.");
         prepSt.close ();
      } catch(IOException i) {
         throw new SQLException (i.getMessage ());
      }
      return countcount;
   }
   
   /**
    * unload data from the jdbc connection and write into the TokeFileWriter
    * @param tfw TokelFileWriter to write to
    * @param con jdbc connection to read from
    * @throws java.sql.SQLException if an error while reading or writing occurs
    * @return unloaded rows
    */
   public int doUnload (TokenFileWriter tfw, Connection con) throws SQLException {
      PreparedStatement prepSt = con.prepareStatement (lcmd.query,ResultSet.TYPE_FORWARD_ONLY,ResultSet.CONCUR_READ_ONLY);
      if (debug) System.out.println ("[DEBUG] execute Query now");
      this.setResultSet (prepSt.executeQuery ());
      this.setResultSetMetaData (this.rs.getMetaData ());
      if (debug) System.out.println ("[DEBUG] # of columns "+this.rsmd.getColumnCount ());
      int countcount=0;
      try{
         while (this.rs.next ()) {
            if (this.debug) System.out.print ("[DEBUG]");
            for (int j=1;j<this.rsmd.getColumnCount ()+1;j++) {
               switch (this.rsmd.getColumnType (j)) {
                  case Types.CLOB:
                  case Types.LONGVARCHAR:
                  case Types.BLOB:
                  case Types.VARBINARY:
                  case Types.LONGVARBINARY:
                     int lengthB = tfw.writeHexStreamToken (this.rs.getBinaryStream (j));
                     if (this.debug) System.out.print ("BINARY("+lengthB+")|");
                     break;
                  default:
                     String temp = this.formatField (j);
                     if (debug) {
                        if (temp != null) System.out.print (temp.toString ()+"|");
                        else System.out.print (temp+"|");
                     }
                     tfw.writeToken (temp);
               }
            }
            tfw.newLine ();
            tfw.flush ();
            countcount++;
            if (this.debug) System.out.println (" line "+countcount+" added.");
         }
         prepSt.close ();
         tfw.flush ();
      } catch(IOException i) {
         throw new SQLException (i.getMessage ());
      }
      return countcount;
   }
}
