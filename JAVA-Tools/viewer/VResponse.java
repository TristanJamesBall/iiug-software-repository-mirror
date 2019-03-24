import java.io.*;
import java.util.*;

/**
 * This class represents a response object. Its really a Vector
 * object as described in java.util.Vector, but it implements
 * the java.io.Serializable in order for the applet to be able
 * to recreate the bytestream sent by the servlet in response
 * the applet's request.
 *
 * @author: Sujit Pal <pal_sujit@hotmail.com>
 */
public class VResponse extends Vector implements Serializable
{
	/**
	 * Constructor: simply runs the parent's constructor.
	 */
	public VResponse ()
	{
		super ();
	}
}
