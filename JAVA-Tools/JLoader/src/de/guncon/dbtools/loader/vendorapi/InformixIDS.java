/*
 * InformixIDS.java
 *
 * Created on 28. Februar 2005, 10:44
 */

package de.guncon.dbtools.loader.vendorapi;

import com.informix.jdbc.IfmxResultSet;
import com.informix.jdbc.IfmxResultSetMetaData;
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
import java.sql.Timestamp;
import java.sql.Types;
import java.util.StringTokenizer;

/**
 * Specialized Functions for InformixIDS<br>
 * (e.g. handling of the incoherent DateTime behaiour)<br>
 * @version 1.0 (Informix), release-date 16.02.2005  
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public class InformixIDS extends UnknownRDBMS {
   /**
    * Current com.informix.jdbc.IfmxResultSetMetaData
    */
   protected IfmxResultSetMetaData rsmd;
   /**
    * Current com.informix.jdbc.IfmxResultSet
    */
   protected IfmxResultSet rs;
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
    * private final statics for Informix DateTime resolving
    */
   private final static String YEAR="year";
   /**
    * private final statics for Informix DateTime resolving
    */
   private final static String MONTH="month";
   /**
    * private final statics for Informix DateTime resolving
    */
   private final static String DAY="day";
   /**
    * private final statics for Informix DateTime resolving
    */
   private final static String HOUR="hour";
   /**
    * private final statics for Informix DateTime resolving
    */
   private final static String MINUTE="minute";
   /**
    * private final statics for Informix DateTime resolving
    */
   private final static String SECOND="second";
   /**
    * private final statics for Informix DateTime resolving
    */
   private final static String FRACTION="fraction";
   
   
   /**
    * Creates a new instance of VendorFunctions for an Informix IDS
    * @param lcmd CommandObject to work on
    * @param debug switch to debug state (or not)
    */
   public InformixIDS (CommandObject lcmd, boolean debug) {
      super(lcmd,debug);
   }
   /**
    * set the java.sql.ResultSet to work on
    * @param rs ResultSet
    * @throws java.lang.ClassCastException if it is not a com.informix.jdbc.IfmxResultSet
    * which is requiered for some dependecy resolving
    */
   public void setResultSet (ResultSet rs) throws ClassCastException {
      this.rs = (IfmxResultSet)rs;
   }
   /**
    * set the java.sql.ResultSetMetaData to work on
    * @param rsmd ResultSetMetaData
    * @throws java.lang.ClassCastException if it is not a com.informix.jdbc.IfmxResultSetMetaData
    * which is requiered for some dependecy resolving
    */
   public void setResultSetMetaData (ResultSetMetaData rsmd) throws ClassCastException {
      this.rsmd = (IfmxResultSetMetaData)rsmd;
   }
   
   /**
    * Format a field according to it's SQL type, being aware of some 
    * Informix treats like incoherent behaviour of DateTime, etc.
    * @param idx index of that field
    * @throws java.sql.SQLException if an error occurs while formatting 
    * @return formatted string
    */
   public String formatField (int idx) throws SQLException {
      if (rs == null || rsmd == null)
         return null;
      int start=0,end=0;
      String type=null,from=null,crap=null,to=null;
      StringTokenizer strTok = new StringTokenizer (rsmd.getColumnTypeName (idx));
      if (strTok.countTokens () == 4) {
         type = strTok.nextToken ();
         from = strTok.nextToken ();
         crap = strTok.nextToken ();
         to = strTok.nextToken ();
      }
      Object temp = null;
      switch (rsmd.getColumnType (idx)) {
         case Types.REAL:
            temp = Float.toString (rs.getFloat (idx));
            if (rs.wasNull ()) {
               temp = null;
               break;
            }
            if (temp != null && temp.toString ().trim ().length ()>9)
               temp = temp.toString ().trim ().substring (0, 9);
            break;
         case Types.FLOAT:
            temp = Float.toString (rs.getFloat (idx));
            if (rs.wasNull ()) temp = null;
            break;
         case Types.DOUBLE:
            temp = Double.toString (rs.getDouble (idx));
            if (rs.wasNull ()) temp = null;
            break;
         case Types.TIME:
         case Types.TIMESTAMP:
            Timestamp tsX = rs.getTimestamp (idx);
            if (from == null || to == null || tsX == null) {
               temp = null;
               break;
            } else
               temp = tsX.toString ();
            // Startwert
            if (from.equalsIgnoreCase (InformixIDS.YEAR))
               start = 0;
            else if (from.equalsIgnoreCase (InformixIDS.MONTH))
               start = 5;
            else if (from.equalsIgnoreCase (InformixIDS.DAY))
               start = 8;
            else if (from.equalsIgnoreCase (InformixIDS.HOUR))
               start = 11;
            else if (from.equalsIgnoreCase (InformixIDS.MINUTE))
               start = 14;
            else if (from.equalsIgnoreCase (InformixIDS.SECOND))
               start = 17;
            else if (from.startsWith (InformixIDS.FRACTION))
               start = 20;
            // Endwert, wenn ueberhaupt.
            if (to.equalsIgnoreCase (InformixIDS.YEAR))
               end = 2;
            else if (to.equalsIgnoreCase (InformixIDS.MONTH))
               end = 7;
            else if (to.equalsIgnoreCase (InformixIDS.DAY))
               end = 10;
            else if (to.equalsIgnoreCase (InformixIDS.HOUR))
               end = 13;
            else if (to.equalsIgnoreCase (InformixIDS.MINUTE))
               end = 16;
            else if (to.equalsIgnoreCase (InformixIDS.SECOND))
               end = 19;
            else if (to.startsWith (InformixIDS.FRACTION)) {
               //end = 20+Integer.valueOf (to.substring (9,10)).intValue ();
               end =-2; //  Kein Endwert, wg. Fraction
            }
            if (end != -2)
               temp = (StringTool.trimRight (rs.getTimestamp (idx).toString ())).substring (start,end); //  Endwert, KEINE Fraction!
            else
               temp = (StringTool.trimRight (rs.getTimestamp (idx).toString ())).substring (start); //  Kein Endwert, wg. Fraction
            // temp = (StringTool.trimRight (rs.getString (idx))).substring(rsmd.getColumnStartPosition (idx),rsmd.getColumnStartPosition (idx)+rsmd.getColumnDisplaySize (idx));
            break;
         case Types.DECIMAL:
            temp = StringTool.removeTrailingZero (StringTool.trimRight (rs.getString (idx)));
            break;
         case Types.NUMERIC:
            temp = StringTool.removeTrailingZero (StringTool.trimRight (rs.getString (idx)));
            break;
         case Types.BIGINT:
         case Types.DATE:
         case Types.INTEGER:
         case Types.LONGVARCHAR:
         case Types.SMALLINT:
         case Types.TINYINT:
            temp = StringTool.trimRight (rs.getString (idx));
            break;
         case Types.CHAR:
         case Types.VARCHAR:
            temp = StringTool.trimRight (StringTool.escSpecialChar (this.lcmd.getDelimiterString (),rs.getString (idx)));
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
         default:
            throw new SQLException ("columntype not supported.");
      }
      if (temp != null)
         return temp.toString ();
      else
         return null;
   }
}
