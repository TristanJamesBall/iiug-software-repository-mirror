package de.guncon.dbtools.loader.io;

import de.guncon.util.StringTool;
import java.io.BufferedReader;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.Reader;

/**
 * Reads Tokens from an underlying character stream (java.io.Reader).
 * @version 1.0, release-date 16.02.2005
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public class TokenFileReader {
   /**
    * input buffer
    */
   private BufferedReader inBuff=null;
   /**
    * Current delimiter character
    */
   private char delimiter;
   /**
    * State of the Reader:
    * 
    * TokenFileReader.READY
    * TokenFileReader.CLOSED
    * TokenFileReader.EOL
    * TokenFileReader.EOF
    */
   private int state = 0;
   /**
    * Length of the last read binary token
    */
   private int lastBinLength=0;
   
   /**
    * Stream READY
    */
   public static final int READY=0;
   /**
    * Stream EOL (End of line)
    */
   public static final int EOL=-1;
   /**
    * Stream EOF (End of file)
    */
   public static final int EOF=-2;
   /**
    * Stream CLOSED
    */
   public static final int CLOSED=-3;
   
   /**
    * Current newline delimiter character(s)
    */
   private static char[] newLine = System.getProperty ("line.separator").toCharArray ();
   
   /**
    * Creates a new instance of TokenFileReader
    * @param inRead underlying java.io.Reader Object
    * @param tokenSeparator delimiter character
    * @throws java.io.IOException Exception thrown or cascaded in case of an Exception on the underlying Reader
    */
   public TokenFileReader (Reader inRead, char tokenSeparator) throws IOException {
      if (inRead !=null && BufferedReader.class.isInstance (inRead))
         this.inBuff = (BufferedReader)inRead;
      else
         this.inBuff = new BufferedReader (inRead);
      this.delimiter = tokenSeparator;
   }
   
   /**
    * Creates a new instance of TokenFileReader
    * @param inFile Dump / unload file to read
    * @param tokenSeparator delimiter character
    * @throws java.io.IOException Exception thrown or cascaded in case of an Exception on the underlying Reader
    */
   public TokenFileReader (File inFile, char tokenSeparator) throws IOException {
      if (inFile !=null)
         this.inBuff = new BufferedReader (new FileReader (inFile));
      this.delimiter = tokenSeparator;
   }
   
   /**
    * Report current state of this character stream
    * @return current state 
    */
   public int state () {
      return this.state;
   }
   
   /**
    * Close this stream
    * @throws java.io.IOException if there is an error while closing the file/stream
    */
   public void close () throws IOException {
      this.inBuff.close ();
      this.state = TokenFileReader.CLOSED;
   }
   
   /**
    * Reads a complete line without tokenizing it
    * @throws java.io.IOException if there occurs an error while reading the file/stream
    * @return complete line as string
    */
   public String readLine () throws IOException {
      return inBuff.readLine ();
   }
   
   /**
    * skips the current newline characters (if found)
    * @throws java.io.IOException if there occurs an error while reading the file/stream
    */
   public void skipNewline() throws IOException {
      char[] cbuf = new char[this.newLine.length+1];
      boolean nextTokenNotfound = true;
      this.inBuff.mark (1024);
      int rCode = 0;
      do {
         rCode = inBuff.read (cbuf);
         if (rCode == -1 || rCode < this.newLine.length+1){
            this.state = this.EOF;
            break;
         }
         for (int i=0;i<this.newLine.length+1;i++) {
            if (i<this.newLine.length && cbuf[i] == this.newLine[i]) {
               continue;
            } else {
               nextTokenNotfound = false;
               this.inBuff.reset ();
               this.inBuff.skip (i);
               break;
            } 
         }
      } while (nextTokenNotfound);
   }
           
   
   /**
    * Reads the next token on this stream
    * @throws java.io.IOException if there occurs an error while reading the file/stream
    * @return token
    */
   public String readToken () throws IOException {
      StringBuffer strBuff = new StringBuffer ();
      char[] cbuf = new char[1024];
      boolean delimNotfound = true;
      this.inBuff.mark (1024);
      int rCode = 0;
      do {
         rCode = inBuff.read (cbuf);
         if (rCode == -1) break;
         boolean isEscape = false;
         for (int i=0;i<rCode;i++) {
            if (isEscape) {
               strBuff.append (cbuf[i]);
               isEscape = false;
               continue;
            } else if (cbuf[i] == '\\') {
               isEscape = true;
               continue;
            } else if (cbuf[i] == this.delimiter) {
               delimNotfound = false;
               this.inBuff.reset ();
               this.inBuff.skip (i+1);
               break;
            } else if (cbuf[i] == '\n' || cbuf[i] == '\r') {
               continue;
            } else
               strBuff.append (cbuf[i]);
         }
         this.inBuff.mark (1024);
      } while (delimNotfound);
      if (rCode == -1) this.state = this.EOF;
      if (strBuff.length () == 0) return null;
      return strBuff.toString ();
   }
   
   /**
    * Reads the next binary token as hex stream and decodes it into a ByteArrayInputStream
    * @throws java.io.IOException if there occurs an error while reading the file/stream
    * @return ByteArrayInputStream containing this token
    */
   public InputStream readHexStreamToken () throws IOException {
      ByteArrayOutputStream bAOS = new ByteArrayOutputStream ();
      char[] cbuf = new char[1024];
      boolean delimNotfound = true;
      this.inBuff.mark (1024);
      int rCode = 0;
      do {
         rCode = inBuff.read (cbuf);
         if (rCode == -1) break;
         boolean isEscape = false;
         int xdelim = -6;
         for (int i=0;i<rCode;i++) {
            if (cbuf[i] == this.delimiter)  {
               delimNotfound = false;
               xdelim = i;
               this.inBuff.reset ();
               this.inBuff.skip (i+1);
               break;
            }
         }
         if (xdelim == -6) {
            byte[] b = StringTool.fromHexString (cbuf, 1024);
            bAOS.write (b);
         } else { //if (xdelim > 1) {
            byte[] b = StringTool.fromHexString (cbuf, xdelim);
            bAOS.write (b);
         }
         this.inBuff.mark (1024);
      } while (delimNotfound);
      bAOS.flush ();
      bAOS.close ();
      lastBinLength = bAOS.size ();
      if (rCode == -1) this.state = this.EOF;
      ByteArrayInputStream baIS = new ByteArrayInputStream (bAOS.toByteArray ());
      return baIS;
   }
   
   
   /**
    * Gives the length in byte of teh last read binary token
    * @return length
    */
   public int getLastBinaryLength () {
      return this.lastBinLength;
   }
}
