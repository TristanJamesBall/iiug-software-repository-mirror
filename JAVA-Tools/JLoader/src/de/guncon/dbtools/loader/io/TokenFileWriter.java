package de.guncon.dbtools.loader.io;

import de.guncon.util.StringTool;
import java.io.BufferedWriter;
import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.io.InputStream;
import java.io.Writer;

/**
 * Writes tokens into an underlying character stream (java.io.Writer).
 * @version 1.0, release-date 16.02.2005
 * @author (c) 2005 GunCon IT-Systemanalyse, Dirk Gunsthövel<br>
 * http://www.GunCon.de, info@GunCon.de<br>
 * Till Wilde von Wildemann, till@GunCon.de
 */
public class TokenFileWriter {
   
   /**
    * output buffer
    */
   private BufferedWriter outBuff=null;
   /**
    * Current delimiter character
    */
   private char delimiter;
   /**
    * State of the Reader:
    * 
    * TokenFileWriter.READY
    * TokenFileWriter.CLOSED
    * TokenFileWriter.EOL
    * TokenFileWriter.EOF
    */
   private int state = 0;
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
    * Creates a new instance of TokenFileWriter
    * @param outWrite underlying java.io.Writer Object
    * @param tokenSeparator delimiter character
    * @throws java.io.IOException Exception thrown or cascaded in case of an Exception on the underlying Writer
    */
   public TokenFileWriter (Writer outWrite, char tokenSeparator) throws IOException {
      if (outWrite !=null && BufferedWriter.class.isInstance (outWrite))
         this.outBuff = (BufferedWriter)outWrite;
      else
         this.outBuff = new BufferedWriter (outWrite);
      this.delimiter = tokenSeparator;
   }
   /**
    * Creates a new instance of TokenFileWriter
    * @param outFile Dump / unload file to write
    * @param tokenSeparator delimiter character
    * @throws java.io.IOException Exception thrown or cascaded in case of an Exception on the underlying Writer
    */
   public TokenFileWriter (File outFile, char tokenSeparator) throws IOException {
      if (outFile !=null)
         this.outBuff = new BufferedWriter (new FileWriter (outFile));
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
      this.outBuff.flush ();
      this.outBuff.close ();
      this.state = this.CLOSED;
   }
   
   /**
    * Flush the current content of the buffer to the underlying file/stream
    * @throws java.io.IOException if there is an error while writing to the file/stream
    */
   public void flush () throws IOException {
      this.outBuff.flush ();
   }
   
   /**
    * Insert newline cahracter(s)
    * @throws java.io.IOException if there is an error while writing to the file/stream
    */
   public void newLine () throws IOException {
      outBuff.newLine ();
   }
   
   /**
    * Write a string token to the file/stream
    * @param token written to the output stream
    * @throws java.io.IOException if there is an error while writing to the file/stream
    */
   public void writeToken (String token) throws IOException {
      if (token != null) this.outBuff.write (token);
      this.outBuff.write (this.delimiter);
   }
   
   /**
    * Write a binary stream token to the file/stream
    * @param inStream written to the output stream
    * @throws java.io.IOException if there is an error while writing to the file/stream
    * @return length of the written byte stream
    */
   public int writeHexStreamToken (InputStream inStream) throws IOException {
      byte[] bbuf = new byte[1024];
      boolean delimNotfound = true;
      int rCode = 0,length = 0;
      
      if (inStream != null) {
         while ((rCode = inStream.read (bbuf)) != -1) {
            String s = StringTool.toHexString (bbuf, rCode);
            this.outBuff.write (s);
            length+=rCode;
         }
      } else System.err.println ("inStream is NULL!");
      this.outBuff.write (""+this.delimiter);
      this.outBuff.flush ();
      return length;
   }
   
}
