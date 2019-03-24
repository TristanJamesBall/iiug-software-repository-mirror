package de.guncon.util;

/**
 * Some static string manipulation tools.
 * @version 1.0, release-date 16.02.2005  
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public class StringTool {
   
   /**
    * Array of hex digits
    */
   private static final char[] hexChar = {'0' , '1' , '2' , '3' ,'4' , '5' , '6' , '7' ,'8' , '9' , 'a' , 'b' ,'c' , 'd' , 'e' , 'f'};
   
   /**
    * trimms only the right end of the given string
    * @param unTrimmed string
    * @return right trimmed string
    */
   public static String trimRight (String unTrimmed) {
      if (unTrimmed==null) return null;
      StringBuffer temp = new StringBuffer (unTrimmed);
      while (temp.length () > 0 && temp.charAt (temp.length ()-1) == ' ') {
         temp.deleteCharAt (temp.length ()-1);
      }
      return temp.toString ();
   }
   /**
    * trimms only the left end of the given string
    * @param unTrimmed string
    * @return left trimmed string
    */
   public static String trimleft (String unTrimmed) {
      if (unTrimmed==null) return null;
      StringBuffer temp = new StringBuffer (unTrimmed);
      while (temp.length () > 0 && temp.charAt (0) == ' ') {
         temp.deleteCharAt (0);
      }
      return temp.toString ();
   }
   /**
    * removes quotes from the given string
    * @param quote quoting character
    * @param quotedString string with quotes
    * @return string without quotes
    */
   public static String ignoreQuotes (String quote, String quotedString) {
      return ignoreBraces (quote,quote,quotedString);
   }
   /**
    * removes braces from the given string. variable opening / clossing braces
    * @param openBrace opening braces
    * @param closeBrace closing braces
    * @param bracedString string with braces
    * @return string without braces
    */
   public static String ignoreBraces (String openBrace, String closeBrace, String bracedString) {
      if (bracedString != null && (bracedString.startsWith (openBrace.trim ()) && bracedString.endsWith (closeBrace.trim ())))
         return bracedString.substring (openBrace.trim ().length (), bracedString.length ()-closeBrace.trim ().length ());
      else
         return bracedString;
   }
   /**
    * Escapes / masks a given special character in a string (with the standard escChar '\')
    * @param specialChar to mask
    * @param escapableString unescaped String value
    * @return escaped String
    */
   public static String escSpecialChar (String specialChar, String escapableString) {
      if (escapableString==null) return null;
      StringBuffer temp = new StringBuffer (escapableString);
      int idx =0,curr=-1;
      while ((curr = temp.indexOf ("\\",idx)) > -1) {
         temp.replace (curr, curr+1, "\\\\");
         if (curr+2 >= temp.length ()) break;
         idx = curr+2;
      }
      idx =0;
      curr=-1;
      while ((curr = temp.indexOf (specialChar,idx+1)) >=0) {
         temp.replace (curr, curr+1, '\\'+specialChar);
         if (curr+2 >= temp.length ()) break;
         idx = curr+2;
      }
      return temp.toString ();
   }
   /**
    * removes trailing zeroes from a string (representation of a numerical value)
    * @param trailingString to convert
    * @return converted String
    */
   public static String removeTrailingZero (String trailingString) {
      if (trailingString==null) return null;
      StringBuffer temp = new StringBuffer (trailingString);
      while (temp.charAt (temp.length ()-1) == '0') {
         temp = temp.deleteCharAt (temp.length ()-1);
      }
      return temp.toString ();
   }
   
   /**
    * Convert a hex string to a byte array.
    * Permits upper or lower case hex.
    * @param hexDigits String must have even number of characters.
    * and be formed only of digits 0-9 A-F or
    * a-f. No spaces, minus or plus signs.
    * @param stringLength (stringLength/2) = resulting byte array length
    * @return corresponding byte array.
    */
   public static byte[] fromHexString ( char[] hexDigits, int stringLength) {
      if ( (stringLength & 0x1) != 0 ) {
         throw new IllegalArgumentException ( "fromHexString requires an even number of hex characters" );
      }
      byte[] b = new byte[stringLength / 2];
      
      for ( int i=0,j=0; i<stringLength; i+=2,j++ ) {
         int high = charToBits ( hexDigits[i]  );
         int low = charToBits ( hexDigits[i+1] );
         b[j] = (byte)( ( high << 4 ) | low );
      }
      return b;
   }
   
   /**
    * convert a single char to corresponding 4 Bit value.
    *
    * @param demiHexChar char to convert. must be 0-9 a-f A-F, no
    * spaces, plus or minus signs.
    *
    * @return corresponding integer
    */
   private static int charToBits ( char demiHexChar ) {
      if ( '0' <= demiHexChar && demiHexChar <= '9' ) {
         return demiHexChar - '0';
      } else if ( 'a' <= demiHexChar && demiHexChar <= 'f' ) {
         return demiHexChar - 'a' + 0xa;
      } else if ( 'A' <= demiHexChar && demiHexChar <= 'F' ) {
         return demiHexChar - 'A' + 0xa;
      } else {
         throw new IllegalArgumentException ( "Invalid hex character: " + demiHexChar );
      }
   }
   
   /**
    * Converts a byte array into a hex string of (length * 2)
    * 
    * @param byteArray array to convert
    * @param stringLength of the resulting hex string 
    * (is expected to be < byteArray.length)
    * @return converted string
    */
   public static String toHexString ( byte[] byteArray, int stringLength ) {
      StringBuffer sb = new StringBuffer ( stringLength * 2 );
      for ( int i=0; i<stringLength; i++ ) {
         // look up high bits
         sb.append ( hexChar [( byteArray[i] & 0xf0 ) >>> 4] );
         // look up low bits
         sb.append ( hexChar [byteArray[i] & 0x0f] );
      }
      return sb.toString ();
   }
   
}
