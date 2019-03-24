import java.io.*;
import java.sql.*;
import java.util.*;
import javax.servlet.*;

/**
 * This class represents the request that is made from the applet
 * to the servlet. All it contains is an operation indicator that
 * specifies what the server needs to do with the data passed to
 * it and a Hashtable object that contains name value pairs that
 * will be used by the servlet to complete the operation requested.
 * It implements java.io.Serializable because we want the servlet
 * to be able to recreate the request object from the byte stream 
 * that the applet sends it.
 *
 * @author: Sujit Pal <pal_sujit@hotmail.com>
 */
public class VRequest implements Serializable
{
	public static final String[] validOps = {
		"getdbnames", "getqnames", "getqtext", "putqtext", 
		"getqresult"};
	private int op;
	private Hashtable nv;

	/**
	 * Constructor.
	 *
	 * @param in_command A text string which must match validOps.
	 * @param in_h A Hashtable object that contains name-value pairs.
	 * @throws java.lang.Exception
	 */
	public VRequest (String in_command, Hashtable in_h)
		throws Exception
	{
		nv = new Hashtable ();
		for (Enumeration e = in_h.keys (); e.hasMoreElements (); )
		{
			String n = e.nextElement ().toString ();
			String v = in_h.get (n).toString ();
			nv.put (n, v);
		}
		op = 0;
		for (int i = 0; i < validOps.length; i++)
		{
			if (in_command.equals (validOps[i]))
			{
				op = i + 1;
				break;
			}
		}
		if (op == 0)
		{
			throw new Exception ("Invalid Operation specified");
		}
	}

	/**
	 * Alternate constructor, where name-value pairs dont need 
	 * to be passed in.
	 *
	 * @param in_command A text string which must match validOps.
	 * @throws java.lang.Exception
	 */
	public VRequest (String in_command) throws Exception
	{
		this (in_command, new Hashtable ());
	}

	/**
	 * Accessor to return the operation requested in this object.
	 * 
	 * @return The operation requested.
	 */
	public int getOperation ()
	{
		return op;
	}

	/**
	 * Accessor to return the name of the query requested in this
	 * object.
	 *
	 * @return The name of the query requested.
	 * @throws java.lang.Exception
	 */
	public String getSQLName () throws Exception
	{
		String sqlname = nv.get ("queryname").toString ();
		if (sqlname == null)
		{
			throw new Exception ("Queryname not found in hashtable");
		}
		return sqlname;
	}

	/**
	 * Accessor to return the query text requested in this object
	 * as a Vector.
	 *
	 * @return A Vector object containing the query.
	 * @throws java.lang.Exception
	 */
	public Vector getSQLText () throws Exception
	{
		String sqltext = nv.get ("querytext").toString ();
		if (sqltext == null)
		{
			throw new Exception ("Querytext not found in hashtable");
		}
		Vector v = new Vector ();
		StringTokenizer st = new StringTokenizer (
			sqltext, "\n", false);
		while (st.hasMoreElements ())
		{
			v.addElement (st.nextElement ());
		}
		return v;
	}

	/**
	 * Accessor to return the database name requested in this object.
	 *
	 * @return The database name in this object.
	 * @throws java.lang.Exception
	 */
	public String getDBName () throws Exception
	{
		String dbname = nv.get ("dbname").toString ();
		if (dbname == null)
		{
			throw new Exception ("dbname not specified");
		}
		return dbname;
	}

	/**
	 * Returns a stringified representation of this object.
	 *
	 * @return A string representation of this object.
	 */
	public String toString ()
	{
		String str = new String ();
		str += "Operation = " + validOps[op - 1] + "(" + op + ")\n";
		for (Enumeration e = nv.keys (); e.hasMoreElements (); )
		{
			String key = e.nextElement ().toString ();
			String value = nv.get (key).toString ();
			str += key + " = " + value + "\n";
		}
		return str;
	}
}
