/*
 * jselect.java
 * 
 * This provides a user-interface to an Informix database for
 * executing SELECTs using the Informix JDBC driver interface.
 *
 * Author: Sujit Pal              Date Written: May 15 1999
 *
 */

import java.util.*;
import java.io.*;
import java.sql.*;

public class jselect
{
	// Environment Variables
	private static String envHost;
	private static String envAuth;
	private static String envTitle;
	private static String envStyle;
	private static String envQuery;
	private static String envFile;

	private static Properties configFile;
	private static int argCount;
	private static String hostName;
	private static String portNumber;
	private static String dbName;
	private static String serverName;
	private static String userName;
	private static String passWord;
	private static String sqlQuery;

	private static Connection conn;
	private static Statement stmt;

	/*
	 * The main method calls the parseArgs() method to scan for
	 * command line args and the parseConfig() method to load up
	 * arguments from the command file. It then passes off the 
	 * SQL to the select() method which processes the query on 
	 * the database and returns the results.
	*/
	public static void main(String [] args)
	{
		// Read arguments off the command line
		parseArgs(args);
		parseConfig();
		try
		{
			select(envQuery, envTitle, envStyle);
		}
		catch (SQLException sqle)
		{
			System.out.println(sqle.getErrorCode() + ": " 
			  + sqle.getMessage());
			// sqle.printStackTrace();
		}
	
	} // main()

	/*
	 * This method picks up the arguments specified on the
	 * command line.
	*/
	private static void parseArgs(String [] args)
	{
		int argCount;

		for (argCount=0; argCount < args.length; argCount++)
		{
			if ((args[argCount].indexOf("--host=") == 0) ||
				(args[argCount].indexOf("-h=") == 0))
			{
				envHost = args[argCount];
				envHost = envHost.substring(envHost.indexOf("=") + 1,
				  envHost.length());
			}
			if ((args[argCount].indexOf("--auth=") == 0) ||
				(args[argCount].indexOf("-a=") == 0))
			{
				envAuth = args[argCount];
				envAuth = envAuth.substring(envAuth.indexOf("=") + 1,
				  envAuth.length());
			}
			if ((args[argCount].indexOf("--title=") == 0) ||
				(args[argCount].indexOf("-t=") == 0))
			{
				envTitle = args[argCount];
				envTitle = envTitle.substring(envTitle.indexOf("=") + 1,
				  envTitle.length());
			}
			if ((args[argCount].indexOf("--style=") == 0) ||
				(args[argCount].indexOf("-s=") == 0))
			{
				envStyle = args[argCount];
				envStyle = envStyle.substring(envStyle.indexOf("=") + 1,
				  envStyle.length());
			}
			if ((args[argCount].indexOf("--query=") == 0) ||
				(args[argCount].indexOf("-q=") == 0))
			{
				envQuery = args[argCount];
				envQuery = envQuery.substring(envQuery.indexOf("=") + 1,
				  envQuery.length());
			}
			if ((args[argCount].indexOf("--file=") == 0) ||
				(args[argCount].indexOf("-f=") == 0))
			{
				envFile = args[argCount];
				envFile = envFile.substring(envFile.indexOf("=") + 1,
				  envFile.length());
			}
		}

	} // parseArgs()

	/*
	 * This method reads arguments off the config file if specified
	 * with a --file= option.
	*/
	private static void parseConfig()
	{

		// Read arguments from config file, if they exist. Note
		// that command line args will override the ones in the
		// config file, so if a command line argument already 
		// exists, then do not read from the config file.
		if (envFile != null)
		{
			try
			{
				configFile = new Properties();
				configFile.load(new FileInputStream(envFile));
			}
			catch (FileNotFoundException fnfe)
			{
				System.out.println("File not found: " + envFile);
				usage();
				// fnfe.printStackTrace();
				System.exit(1);
			}
			catch (IOException ioe)
			{
				System.out.println("IO Exception: " + envFile);
				usage();
				// ioe.printStackTrace();
				System.exit(1);
			}
			if (envHost == null)
			{
				envHost = (String) configFile.get("--host");
			}
			if (envAuth == null)
			{
				envAuth = (String) configFile.get("--auth");
			}
			if (envTitle == null)
			{
				envTitle = (String) configFile.get("--title");
			}
			if (envStyle == null)
			{
				envStyle = (String) configFile.get("--style");
			}
			if (envQuery == null)
			{
				envQuery = (String) configFile.get("--query");
			}
		}

		// Check if any arguments are still empty. If so, print
		// usage and exit.
		if ((envHost == null) || (envAuth == null) || 
		  (envQuery == null))
		{
			usage();
			System.exit(1);
		}

		// Parse the arguments
		hostName = envHost.substring(0, envHost.indexOf(":"));
		envHost = envHost.substring(envHost.indexOf(":") + 1, 
		  envHost.length());
		portNumber = envHost.substring(0, envHost.indexOf("/"));
		envHost = envHost.substring(envHost.indexOf("/") + 1, 
		  envHost.length());
		dbName = envHost.substring(0, envHost.indexOf("@"));
		serverName = envHost.substring(envHost.indexOf("@") + 1,
		  envHost.length());
		// Check if envHost parsed OK. If not print usage and exit.
		if ((hostName == null) || (portNumber == null) ||
			(dbName == null) || (serverName == null))
		{
			usage();
			System.exit(1);
		}

		userName = envAuth.substring(0, envAuth.indexOf("/"));
		passWord = envAuth.substring(envAuth.indexOf("/") + 1, 
		  envAuth.length());
		// Check if envAuth parsed OK. If not print usage and exit.
		if ((userName == null) || (passWord == null))
		{
			usage();
			System.exit(1);
		}

		if (envTitle == null)
		{
			envTitle = "no";
		}

		if (envStyle == null)
		{
			envStyle = "tab";
		}

	} // parseConfig()

	/*
	 * The select() method opens the connection to the database
	 * and executes the SQL statement passed in, and returns the
	 * result to STDOUT.
	*/
	private static void select(String sqlQuery, 
	  String envTitle, String envStyle) throws SQLException
	{
		String sqlResult = "";
		String url = " ";
		int cols = 0;
		int pos = 0;
		String colName, colValue;
		int colHeadSize, colDispSize, colRealSize;
		int pad = 0;

		try
		{
			Class.forName("com.informix.jdbc.IfxDriver");
			url = "jdbc:informix-sqli://" + hostName + 
			  ":" + portNumber + "/" + dbName + ":informixserver=" + 
			  serverName + ";user=" + userName + ";password=" + 
			  passWord;
			// System.out.println(url);
			conn = DriverManager.getConnection(url);
			stmt = conn.createStatement();
		}
		catch (SQLException sqle)
		{
			throw sqle;
		}
		catch (Exception e)
		{
			System.out.println("Error: " + e.getMessage());
			// e.printStackTrace();
		}

		try
		{
			if (envStyle.equals("tab"))
			{
				ResultSet rs = stmt.executeQuery(sqlQuery);
				ResultSetMetaData rsmd = rs.getMetaData();
				cols = rsmd.getColumnCount();
				for (pos = 1; pos <= cols; pos++)
				{
					colName = rsmd.getColumnName(pos);
					colHeadSize = rsmd.getColumnDisplaySize(pos);
					colRealSize = colName.length();
					colHeadSize = (colRealSize >= colHeadSize) ? 
				  	colRealSize : colHeadSize;
					for (pad = colRealSize; pad <= colHeadSize; pad++)
					{
						colName += " ";
					}
					sqlResult += colName;
				}
				if (envTitle.equals("yes"))
				{
					sqlResult += "\n";
					System.out.println(sqlResult);
					sqlResult = "";
				}
				else
				{
					sqlResult = "";
				}
				while (rs.next())
				{
					for (pos = 1; pos <= cols; pos++)
					{
						colValue = rs.getString(pos);
						if (colValue == null)
						{
							colValue = " ";
						}
						colHeadSize = rsmd.getColumnName(pos).length();
						colDispSize = rsmd.getColumnDisplaySize(pos);
						colRealSize = colValue.length();
						colDispSize = (colHeadSize >= colDispSize) ?
					  	colHeadSize : colDispSize;
						colDispSize = (colRealSize >= colDispSize) ? 
					  	colRealSize : colDispSize;
						for (pad = colRealSize; pad <= colDispSize; pad++)
						{
							colValue += " ";
						}
						sqlResult += colValue;
					}
					System.out.println(sqlResult);
					sqlResult = "";
				}
			}
			if (envStyle.equals("col"))
			{
				ResultSet rs = stmt.executeQuery(sqlQuery);
				ResultSetMetaData rsmd = rs.getMetaData();
				cols = rsmd.getColumnCount();
				while (rs.next())
				{
					for (pos = 1; pos <= cols; pos++)
					{
						colName = rsmd.getColumnName(pos);
						colHeadSize = colName.length();
						for (pad = colHeadSize; pad <= 18; pad++)
						{
							colName += " ";
						}
						colValue = rs.getString(pos);
						if (envTitle.equals("yes"))
						{
							sqlResult = colName + ":" + colValue;
						}
						else
						{	
							sqlResult = colValue;
						}
						System.out.println(sqlResult);
					}
					System.out.println(" ");
				}
			}
			if (envStyle.equals("pip"))
			{
				ResultSet rs = stmt.executeQuery(sqlQuery);
				ResultSetMetaData rsmd = rs.getMetaData();
				cols = rsmd.getColumnCount();
				for (pos = 1; pos <= cols; pos++)
				{
					colName = rsmd.getColumnName(pos);
					sqlResult += colName.trim() + "|";
				}
				if (envTitle.equals("yes"))
				{
					sqlResult += "\n";
					System.out.println(sqlResult);
					sqlResult = "";
				}
				else
				{
					sqlResult = "";
				}
				while (rs.next())
				{
					for (pos = 1; pos <= cols; pos++)
					{
						colValue = rs.getString(pos);
						if (colValue == null)
						{
							colValue = "";
						}
						sqlResult += colValue.trim() + "|";
					}
					System.out.println(sqlResult);
					sqlResult = "";
				}
			}
			stmt.close();
			conn.close();
		}
		catch (SQLException sqle)
		{
			throw sqle;
		}
		catch (Exception e)
		{
			System.out.println("Error: " + e.getMessage());
		}

	} // select()

	private static void usage()
	{
		System.out.println("Usage: java jselect [switch=value ...]");
		System.out.println("Switches:");
		System.out.println("--host|-h:\tHost String in the format " +
		  "hostname:port/database@server,"); 
		System.out.println("\t\twhere hostname = machine name, " + 
		  "port = TCP port-# for instance,");
		System.out.println("\t\tdatabase = database name, and " +
		  "server = value of INFORMIXSERVER");
		System.out.println("--auth|-a:	Authentication String in the " +
		  "format username/password,");
		System.out.println("\t\twhere username = Linux login name " +
		  "and password = password");
		System.out.println("\t\tfor the database user.");
		System.out.println("--style|-s:	Determines the output style. " +
		  "Valid values are col(umnar),");
		System.out.println("\t\ttab(ular) and pip(e-delimited).");
		System.out.println("--title|-t:	Determines if titles appear " +
		  "in the output. Valid values");
		System.out.println("\t\tare yes and no.");
		System.out.println("--query|-q:	SQL query to be executed. " +
		  "The program does not do any");
		System.out.println("\t\tsyntax checks, but behaves strangely " +
		  "on invalid SELECT syntax");
		System.out.println("--file|-f:	Full path name of a file " +
		  "that contains the rest of the");
		System.out.println("\t\tswitches in name=value format, " +
		  "just like the command");
		System.out.println("\t\tline arguments.");

	} // usage()

} // JSelect
