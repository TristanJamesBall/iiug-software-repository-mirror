/*
 * BlobTool.java
 *
 * A class to upload and download blob data (TEXT/BLOB) to and
 * from an Informix database.
 *
 * Copyleft (c) Sujit Pal, 2000 <spal@geocities.com>
 */
import java.io.*;
import java.util.*;
import java.sql.*;

public class BlobTool
{
	private final static int OP_INSERT = 0;
	private final static int OP_UPDATE = 1;
	private final static int OP_SELECT = 2;
	private final static int BUFSIZE = 1024;

	/**
	 * Constructor.
	 *
	 */
	public BlobTool (String in_op, String in_filename, 
		String in_userstr, String in_dbstr, String in_tablename, 
		String in_colname, Hashtable in_keys) throws Exception
	{
		Hashtable keys = in_keys;
		try
		{
			Connection conn = getConnection (in_dbstr, in_userstr);
			int op = -1;
			if (in_op.equals ("-i"))
			{
				op = OP_INSERT;
			}
			else if (in_op.equals ("-u"))
			{
				op = OP_UPDATE;
			}
			else if (in_op.equals ("-s"))
			{
				op = OP_SELECT;
			}
			else
			{
				throw new IllegalArgumentException (
					"operation = " + in_op);
			}
			String sqlstr = getSQLString (op, in_tablename, 
				in_colname, keys);
			PreparedStatement p = conn.prepareStatement (sqlstr);
			ResultSet rs;
			switch (op)
			{
				case OP_INSERT:
				case OP_UPDATE:
				{
					DataInputStream bis = getBlobInputStream (
						op, in_filename);
					File infile = new File (in_filename);
					int size = (int) infile.length ();
					p.setBinaryStream (1, bis, size);
					p.executeUpdate ();
					bis.close ();
					p.close ();
					break;
				}
				case OP_SELECT:
				{
					OutputStream bos = getBlobOutputStream (
						op, in_filename);
					rs = p.executeQuery ();
					while (rs.next ())
					{
						InputStream ris = rs.getBinaryStream (1);
						int len = 0;
						byte[] buffer = new byte[BUFSIZE];
						while ((len = ris.read (buffer)) != -1)
						{
							bos.write (buffer, 0, len);
						}
						ris.close ();
					}
					bos.close ();
					rs.close ();
					break;
				}
			}
			p.close ();
			conn.close ();
		}
		catch (IllegalArgumentException iae)
		{
			usage ();
			throw new Exception ("Illegal Arg: " + iae.getMessage ());
		}
		catch (SQLException sqle)
		{
			throw new Exception ("SQLException: " +
				sqle.getMessage () + "[SQLCODE = " +
				Integer.toString (sqle.getErrorCode ()) + "]");
		}
	}

	/**
	 * Alternate constructor (without the condition).
	 */
	public BlobTool (String in_op, String in_filename, 
		String in_userstr, String in_dbstr, String in_tablename, 
		String in_colname) throws Exception
	{
		this (in_op, in_filename, in_userstr, in_dbstr, in_tablename,
			in_colname, null);
	}

	/**
	 * Get the database connection handle to use.
	 *
	 * @param in_dbstr Database connect string as 
	 *        host:port/database_name@informixserver.
	 * @param in_userstr User string as user/pass.
	 * @throws java.lang.Exception
	 */
	private Connection getConnection (String dbstr, String userstr)
		throws Exception
	{
		try
		{
			Class.forName ("com.informix.jdbc.IfxDriver");
		}
		catch (ClassNotFoundException cnfe)
		{
			throw new Exception (
				"Class Not Found: " + cnfe.getMessage ());
		}
		StringTokenizer std = new StringTokenizer (
			dbstr, ":/@", false);
		String token = null;
		String[] tokens = new String[4];
		int token_num = 0;
		while (std.hasMoreTokens ())
		{
			try
			{
				token = std.nextToken ();
			}
			catch (NoSuchElementException nsee) {}
			tokens[token_num++] = token;
		}
		String jdbc_url = new String ();
		jdbc_url = "jdbc:informix-sqli://" +
			tokens[0] + ":" + tokens[1] + "/" + tokens[2] + ":" +
			"informixserver=" + tokens[3];
		std = null;
		StringTokenizer stu = new StringTokenizer (
			userstr, "/", false);
		token_num = 0;
		while (stu.hasMoreTokens ())
		{
			try
			{
				token = stu.nextToken ();
			}
			catch (NoSuchElementException nsee) {}
			tokens[token_num++] = token;
		}
		jdbc_url += ";user=" + tokens[0] + ";password=" + tokens[1];
		stu = null;
		Connection conn = null;
		try
		{
			conn = DriverManager.getConnection (jdbc_url);
		}
		catch (SQLException sqle)
		{
			throw new Exception ("SQLException: " +
				sqle.getMessage () + "[SQLCODE = " +
				Integer.toString (sqle.getErrorCode ()) + "]");
		}
		return conn;
	}

	/**
	 * Return the SQL string to run based on user inputs.
	 *
	 * @return The sql string.
	 * @param operation OP_INSERT, OP_UPDATE or OP_SELECT.
	 * @param tablename Name of the table.
	 * @param colname Name of the BLOB column.
	 * @param keys Hashtable of key value pairs.
	 * @throws java.lang.Exception
	 */
	public String getSQLString (int op, String tablename,
		String colname, Hashtable keys)
	{
		String sql = new String ();
		switch (op)
		{
			case OP_INSERT:
			{
				String insertcols = getKeys (keys);
				String insertvals = getValues (keys);
				sql = "INSERT INTO " + tablename + "(" +
					colname + insertcols + ") VALUES (?" + 
					insertvals + ")";
				break;
			}
			case OP_UPDATE:
			{
				String condition = getCondition (keys);
				sql = "UPDATE " + tablename + " SET " +
					colname + " = ? " + condition;
				break;
			}
			case OP_SELECT:
			{
				String condition = getCondition (keys);
				sql = "SELECT " + colname + " FROM " + 
					tablename + condition;
				break;
			}
		}
		return sql;
	}

	/**
	 * Returns a handle to the InputStream to read from, could
	 * be a file. STDIN is not supported.
	 *
	 * @return A handle to the file object from which data is read.
	 * @param op The operation, throws exception if it is a SELECT.
	 * @param filename The filename to read data from.
	 * @throws java.io.IOException, java.lang.IllegalArgumentException
	 */
	public DataInputStream getBlobInputStream (int op, String filename)
		throws IOException, IllegalArgumentException
	{
		if (op == OP_SELECT) 
		{
			throw new IllegalArgumentException ("operation = SELECT");
		}
		DataInputStream bis = null;
		if (filename.equals ("-"))
		{
			throw new IllegalArgumentException ("Cant read STDIN");
		}
		else
		{
			bis = new DataInputStream (new FileInputStream (filename));
		}
		return bis;
	}

	/**
	 * Returns a handle to the OutputStream to write to, could
	 * be a file or STDOUT.
	 *
	 * @return A handle to the OutputStream to which data is written.
	 * @param op The operation, throws exception if INSERT or UPDATE.
	 * @param filename The filename to write data to.
	 * @throws java.io.IOException, java.lang.IllegalArgumentException
	 */
	public DataOutputStream getBlobOutputStream (int op, 
		String filename) throws IOException, IllegalArgumentException
	{
		if (op != OP_SELECT)
		{
			throw new IllegalArgumentException ("operation != SELECT");
		}
		DataOutputStream bos = null;
		if (filename.equals ("-"))
		{
			bos = new DataOutputStream (
				new FileOutputStream (FileDescriptor.out));
		}
		else
		{
			bos = new DataOutputStream (
				new FileOutputStream (filename));
		}
		return bos;
	}

	/**
	 * Returns the list of keycol names separated by commas.
	 *
	 * @return comma-separated list of keycols.
	 * @param Hashtable of key value pairs of keycols=keyvalues.
	 */
	public String getKeys (Hashtable keypairs)
	{
		String keycols = new String ();
		for (Enumeration e = keypairs.keys (); e.hasMoreElements (); )
		{
			String keycol = (String) e.nextElement ();
			keycols += "," + keycol;
		}
		return keycols;
	}

	/**
	 * Returns the list of keyvalue names separated by commas.
	 *
	 * @return comma-separated list of keyvalues.
	 * @param Hashtable of key value pairs of keycols=keyvalues.
	 */
	public String getValues (Hashtable keypairs)
	{
		String keyvals = new String ();
		for (Enumeration e = keypairs.elements (); 
			e.hasMoreElements (); )
		{
			String keyval = (String) e.nextElement ();
			keyvals += ",\"" + keyval + "\"";
		}
		return keyvals;
	}

	/**
	 * Returns the condition from the Hashtable of key=value pairs.
	 *
	 * @return condition string for WHERE clause.
	 * @param Hashtable of key value pairs of keycols=keyvalues.
	 */
	public String getCondition (Hashtable keypairs)
	{
		String condition = new String ();
		int i = 0;
		for (Enumeration e = keypairs.keys (); e.hasMoreElements (); )
		{
			Object key = e.nextElement ();
			String keycol = key.toString ();
			String keyval = (String) keypairs.get (key);
			condition += (i == 0 ? " WHERE " : " AND ") +
				keycol + "=\"" + keyval + "\"";
			i++;
		}
		return condition;
	}

	/**
	 * Prints the usage on STDOUT.
	 */
	private static void usage ()
	{
		System.err.println ("Usage: java BlobTool -<i|u|s> filename " +
			"dbstring userstring table blobcol\\\n" +
			"\t[-k keycol keyval]\n" +
			"where\n" +
			"\t-[i|u|s]: Insert, Update or Select operation\n" +
			"\tfilename: Name of file to unload to or load from " +
			"(- = STDOUT for unload only.)\n" +
			"\tdbstring: host:port/database_name@informixserver\n" +
			"\tuserstring: db_user/db_pass\n" +
			"\ttable: Table name\n" +
			"\tblobcol: BLOB Column name\n" +
			"\t-k keycol keyval: can be specified 0 or more times\n" +
			"\t\tTranslates to WHERE keycol=keyval AND ...");
	}

	/**
	 * Main program.
	 */
	public static void main (String[] argv)
	{
		if (argv.length == 0 ||
			(argv.length != 6) && ((argv.length - 6) % 3 != 0))
		{
			usage ();
			System.exit (-1);
		}
		try
		{
			if (argv.length == 6)
			{
				BlobTool bt = new BlobTool (argv[0], argv[1],
					argv[2], argv[3], argv[4], argv[5]);
			}
			else
			{
				Hashtable keys = new Hashtable ();
				for (int i = 6; i < argv.length; i += 3)
				{
					if (! argv[i].equals("-k"))
					{
						usage ();
						System.exit (-1);
					}
					String keycol = argv[i+1];
					String keyval = argv[i+2];
					keys.put (keycol, keyval);
				}
				BlobTool bt = new BlobTool (argv[0], argv[1],
					argv[2], argv[3], argv[4], argv[5], keys);
			}
		}
		catch (Exception e)
		{
			System.err.println (e.getMessage ());
			e.printStackTrace ();
		}
	}
}
