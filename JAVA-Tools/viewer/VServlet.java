import java.io.*;
import java.net.*;
import java.sql.*;
import java.util.*;
import java.util.Date;
import java.text.SimpleDateFormat;
import javax.servlet.*;
import javax.servlet.http.*;

/**
 * This class is the servlet which is run by Sun's ServletRunner
 * program. This reads serialized VRequest objects sent in by
 * the VApplet applet front end program, and responds with 
 * serialized VResponse objects by querying the bppweb database.
 *
 * @author: Sujit Pal <pal_sujit@hotmail.com>
 */
public class VServlet extends HttpServlet implements SingleThreadModel
{ 
	Connection conn;
	String remoteUser;

	/**
	 * Startup the servlet. All this does is to create a connection
	 * to the database. This merely overrides the HttpServlet method.
	 * 
	 * @param ServletConfig object, here the servlet.properties file.
	 * @throws javax.servlet.ServletException
	 */
	public void init (ServletConfig in_cfg) throws ServletException
	{
		super.init (in_cfg);
		String dburl = getInitParameter ("DBURL");
		if (dburl == null)
		{
			throw new ServletException ("Parameter DBURL undeclared");
		}
		try
		{
			Class.forName ("com.informix.jdbc.IfxDriver");
			conn = DriverManager.getConnection (dburl);
		}
		catch (SQLException sqle)
		{
			throw new ServletException ("SQL Error: " + 
				sqle.getMessage () + "[" + sqle.getErrorCode () + "]");
		}
		catch (ClassNotFoundException cnfe)
		{
			throw new ServletException ("Class Not found: " +
				cnfe.getMessage ());
		}
	}

	/**
	 * Terminates the servlet. Actions included here is to terminate
	 * the database connection. This merely overrides the HttpServlet 
	 * method.
	 */
	public void destroy ()
	{
		try
		{
			conn.close ();
		}
		catch (SQLException sqle) { }
	}

	/**
	 * Writes trace messages to STDOUT. Useful for debugging to
	 * see where the problem is. Overrides the log () method in
	 * javax.servlet.GenericServlet.
	 *
	 * @param in_message The trace message to write.
	 */
	public void log (String in_message)
	{
		Date now = new Date ();
		SimpleDateFormat sdf = new SimpleDateFormat (
			"yyyy-MM-dd HH:mm:ss");
		System.err.println ("[" + sdf.format (now) + "][" +
			remoteUser + "]" + in_message);
	}

	/**
	 * The method which responds to GET requests from the applet.
	 * This merely overrides the HttpServlet method.
	 *
	 * @param HttpServletRequest from the applet.
	 * @param HttpServletResponse to the applet.
	 * @throws javax.servlet.ServletException, java.io.IOException
	 */
	public void doGet (HttpServletRequest in_req,
		HttpServletResponse in_res) 
		throws ServletException, IOException
	{
		remoteUser = in_req.getRemoteUser () + "@" +
			in_req.getRemoteAddr ();
		log ("Handling a request from the applet");
		in_res.setContentType ("application/x-java-serialized-object");
		ObjectInputStream iastream = new ObjectInputStream (
			in_req.getInputStream ());
		ObjectOutputStream oastream = new ObjectOutputStream (
			in_res.getOutputStream ());
		VResponse vres = new VResponse ();
		try
		{
			VRequest vreq = (VRequest) iastream.readObject ();
			int op = vreq.getOperation ();
			log ("Handling requested operation = " + op);
			switch (op)
			{
				case 1: // get database environment list
				{
					vres = getDBNamesList ();
					break;
				}
				case 2:	// get sql query names list
				{
					vres = getQueryNamesList ();
					break;
				}
				case 3: // get sql query text
				{
					vres = getQueryText (vreq.getSQLName ());
					break;
				}
				case 4: // save sql query text in database
				{
					vres = putQueryText (vreq.getSQLName (), 
						vreq.getSQLText ());
					break;
				}
				case 5: // get sql results
				{
					vres = getQueryResults (vreq.getDBName (),
						vreq.getSQLText ());
					break;
				}
				default:
				{
					log ("Unknown operation selected");
				}
			}
		}
		catch (SQLException sqle)
		{
			log ("SQL Exception: " + sqle.getMessage () + "[CODE=" +
				sqle.getErrorCode () + "]");
			throw new ServletException ("SQL Exception: " +
				sqle.getMessage () + "[" + sqle.getErrorCode () + "]");
		}
		catch (ClassNotFoundException cnfe)
		{
			log ("Class not found: " + cnfe.getMessage ());
			throw new ServletException ("Class not found: " +
				cnfe.getMessage ());
		}
		catch (Exception e)
		{
			log ("Exception: " + e.getMessage ());
			throw new ServletException ("Exception: " + 
				e.getMessage ());
		}
		oastream.writeObject (vres);
		iastream.close ();
		oastream.close ();
	}

	/**
	 * Method which responds to POST requests from the applet.
	 * This is overriden to be the doGet method, since they are
	 * really the same. This merely overrides the HttpServlet 
	 * method.
	 *
	 * @param HttpServletRequest from the applet.
	 * @param HttpServletResponse to the applet.
	 * @throws javax.servlet.ServletException, java.io.IOException
	 */
	public void doPost (HttpServletRequest in_req, 
		HttpServletResponse in_res)
		throws ServletException, IOException
	{
		doGet (in_req, in_res);
	}

	/**
	 * Makes a database call to the underlying database to 
	 * generate a serialized VResponse object containing the
	 * list of database names.
	 *
	 * @return serialized VResponse object
	 * @throws java.sql.SQLException
	 */
	private VResponse getDBNamesList () throws SQLException
	{
		log ("running VServlet::getDBNamesList");
		VResponse v = new VResponse ();
		Statement s = conn.createStatement ();
		ResultSet rs = s.executeQuery (
			"SELECT dbname FROM vdburl ORDER BY 1");
		while (rs.next ())
		{
			v.addElement (rs.getString (1));
		}
		rs.close ();
		s.close ();
		return v;
	}

	/**
	 * Makes a database call to get the list of query names
	 * stored in the database. Returns a serialized VResponse
	 * object to the caller.
	 *
	 * @return serialized VResponse Object.
	 * @throws java.sql.SQLException
	 */
	private VResponse getQueryNamesList () throws SQLException
	{
		log ("running VServlet::getQueryNamesList()");
		VResponse v = new VResponse ();
		Statement s = conn.createStatement ();
		ResultSet rs = s.executeQuery (
			"SELECT queryname FROM vsqlstore ORDER BY 1");
		while (rs.next ())
		{
			v.addElement (rs.getString (1));
		}
		rs.close ();
		s.close ();
		return v;
	}

	/**
	 * Makes a call to the database and retrieves the TEXT column
	 * containing the SQL query text as a serialized VResponse
	 * object.
	 *
	 * @param in_qname The query name for which the text is required.
	 * @return serialized VResponse object.
	 * @throws java.sql.SQLException, java.io.IOException
	 */
	private VResponse getQueryText (String in_qname) 
		throws SQLException, IOException
	{
		log ("running VServlet::getQueryText(" + in_qname + ")");
		VResponse v = new VResponse ();
		Statement s = conn.createStatement ();
		ResultSet rs = s.executeQuery (
			"SELECT querytext FROM vsqlstore WHERE queryname = '" +
			in_qname + "'");
		while (rs.next ())
		{
			InputStream irstream = rs.getBinaryStream (1);
			byte[] buffer = new byte[80];
			int len = 0;
			while ((len = irstream.read (buffer)) != -1)
			{
				v.addElement (new String (buffer));
			}
			irstream.close ();
			break;
		}
		rs.close ();
		s.close ();
		return v;
	}

	/**
	 * Saves the query text into the database. If the query already
	 * exists, then it updates the text, else it creates a fresh
	 * query record.
	 *
	 * @param in_qname The name of the query to save.
	 * @param in_qtext A vector object containing the text of the SQL.
	 * @return serialized VResponse object.
	 * @throws java.sql.SQLException, java.io.IOException
	 */
	private VResponse putQueryText (String in_qname, Vector in_qtext) 
		throws SQLException, IOException
	{
		log ("running VServlet::putQueryText(" + in_qname + ",...)");
		VResponse v = new VResponse ();
		String sqlstmt = new String ();
		if (queryExists (in_qname))
		{
			sqlstmt = "UPDATE vsqlstore SET querytext = ? " +
				"WHERE queryname = ?";
		}
		else
		{
			sqlstmt = "INSERT INTO vsqlstore (querytext, queryname) " +
				"VALUES (?, ?)";
		}
		PreparedStatement ps = conn.prepareStatement (sqlstmt);
		String qryStr = new String ();
		for (int i = 0; i < in_qtext.size (); i++)
		{
			qryStr += in_qtext.elementAt (i) + " ";
		}
		int len = qryStr.length ();
		InputStream itstream = new ByteArrayInputStream (
			qryStr.getBytes ());
		ps.setBinaryStream (1, itstream, len);
		ps.setString (2, in_qname);
		try
		{
			ps.executeUpdate ();
		}
		catch (SQLException sqle)
		{
			v.addElement ("Save failed with SQLCODE = " +
				sqle.getErrorCode () + "!");
			throw sqle;
		}
		v.addElement ("Query saved!");
		itstream.close ();
		ps.close ();
		return v;
	}

	/**
	 * Runs the query text against the selected database.
	 *
	 * @param in_dbname The database name against which query to be run
	 * @param in_qtext A vector containing the text of the query.
	 * @return serialized VResponse object.
	 * @throws java.sql.SQLException, java.io.IOException,
	 *         java.lang.ClassNotFoundException
	 */
	private VResponse getQueryResults (String in_dbname, 
		Vector in_qtext) throws SQLException, IOException, 
		ClassNotFoundException
	{
		log ("running VServlet::getQueryResults(" + in_dbname +
			",...)");
		VResponse v = new VResponse ();
		String ddburl = getURL (in_dbname);
		Connection dbconn = DriverManager.getConnection (ddburl);
		String sqlQry = new String ();
		for (int i = 0; i < in_qtext.size (); i++)
		{
			sqlQry += in_qtext.elementAt (i).toString () + " ";
		}
		Statement s = dbconn.createStatement ();
		ResultSet rs = s.executeQuery (sqlQry);
		ResultSetMetaData rsmd = rs.getMetaData ();
		int cols = rsmd.getColumnCount ();
		int pos = 0;
		int [] dispsize = new int[cols];
		int totdispsize = 0;
		int rowcount = 0;
		String rslt = new String ();
		for (pos = 1; pos <= cols; pos++)
		{
			String colname = rsmd.getColumnName (pos);
			int hdrsize = colname.length ();
			int dspsize = rsmd.getColumnDisplaySize (pos);
			dispsize[pos - 1] = (hdrsize > dspsize ? 
				hdrsize : dspsize);
			rslt += pad (colname, dispsize[pos - 1]) + " ";
			totdispsize += dispsize[pos - 1] + 1;
		}
		v.addElement (rslt);
		v.addElement (repl ('=', totdispsize));
		while (rs.next ())
		{
			rslt = "";
			for (pos = 1; pos <= cols; pos++)
			{
				String colval = rs.getString (pos);
				colval = (colval == null ? " " : colval);
				rslt += pad (colval, dispsize[pos - 1]) + " ";
			}
			v.addElement (rslt);
			rowcount++;
		}
		v.addElement (rowcount + " records selected");
		rs.close ();
		s.close ();
		dbconn.close ();
		return v;
	}

	/**
	 * Returns true or false depending on whether a query with 
	 * the same name exists in the database.
	 *
	 * @param in_qname The name of the query.
	 * @return True if query exists, false otherwise
	 * @throws java.sql.SQLException
	 */
	private boolean queryExists (String in_qname) throws SQLException
	{
		boolean qe = false;
		Statement s = conn.createStatement ();
		ResultSet rs = s.executeQuery (
			"SELECT queryname FROM vsqlstore where queryname = '" +
			in_qname + "'");
		while (rs.next ())
		{
			qe = true;
			break;
		}
		rs.close ();
		s.close ();
		return qe;
	}

	/**
	 * Gets the database's JDBC URL from the database.
	 *
	 * @param in_dbname The name of the database.
	 * @return The JDBC URL for the database.
	 * @throws java.sql.SQLException
	 */
	private String getURL (String in_dbname) throws SQLException
	{
		String dburl = new String ();
		Statement s = conn.createStatement ();
		ResultSet rs = s.executeQuery (
			"SELECT dburl FROM vdburl WHERE dbname = '" +
			in_dbname + "'");
		while (rs.next ())
		{
			dburl = rs.getString (1);
			break;
		}
		rs.close ();
		s.close ();
		return dburl;
	}

	/**
	 * Pads the string passed to the desired length with spaces.
	 *
	 * @param in_str The string to pad with spaces.
	 * @param in_len The length to pad the string to.
	 * @return The padded string.
	 */
	private String pad (String in_str, int in_len)
	{
		String padded = new String (in_str.trim ());
		int origlen = padded.length ();
		for (int i = origlen; i < in_len; i++)
		{
			padded += " ";
		}
		return padded;
	}

	/**
	 * Replicates a given character to the desired length.
	 *
	 * @param in_ch The character to replicate.
	 * @param in_len The number of times to replicate.
	 * @return The replicated string.
	 */
	private String repl (char in_ch, int in_len)
	{
		String replicated = new String ();
		for (int i = 0; i < in_len; i++)
		{
			replicated += in_ch;
		}
		return replicated;
	}
}
