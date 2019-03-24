import java.applet.Applet;
import java.awt.*;
import java.awt.event.*;
import java.net.*;
import java.io.*;
import java.util.*;

/**
 * This class represents the applet that will be deployed on 
 * the client's browser.
 *
 * @author: Sujit Pal <pal_sujit@hotmail.com>
 */
public class VApplet extends Applet 
	implements MouseListener, ItemListener
{
	Button saveButton = new Button ("Save");
	Button runButton = new Button ("Run");
	Button resetButton = new Button ("Reset");
	List envList = new List (1);
	List queryList = new List (1);
	TextField queryName = new TextField (50);
	TextArea queryArea = new TextArea (2, 80);
	TextArea resultArea = new TextArea (10, 80);
	String servletlocation;
	int servletport;

	/**
	 * The applet's initialization code. Overrides the parent's
	 * init() method. Reads the PARAMS tags off the calling HTML
	 * and sets up the screen for use.
	 */
	public void init ()
	{
		try
		{
			servletlocation = getParameter ("SERVLETLOCATION");
			servletport = Integer.parseInt (getParameter (
				"SERVLETPORT"));

			queryArea.setEditable (true);
			queryName.setEditable (true);
			resultArea.setEditable (false);
	
			GridBagLayout gridbag = new GridBagLayout ();
			GridBagConstraints constr = new GridBagConstraints ();
			setLayout (gridbag);
			setFont (new Font ("Helvetica", Font.PLAIN, 12));
			setBackground (Color.gray);
	
			constr.weightx = 1.0;
			constr.weighty = 0.5;
			constr.anchor = GridBagConstraints.CENTER;
			constr.fill = GridBagConstraints.NONE;
			constr.gridwidth = GridBagConstraints.REMAINDER;

			add (new Label ("Database:"));
			makeListEntries (envList, "dbname");
			gridbag.setConstraints (envList, constr);
			envList.select (0);
			add (envList);
			constr.gridwidth = GridBagConstraints.REMAINDER;

			add (new Label ("SQL Query:"));
			queryList.add ("New query");
			makeListEntries (queryList, "queryname");
			gridbag.setConstraints (queryList, constr);
			queryList.select (0);
			add (queryList);
			constr.gridwidth = GridBagConstraints.REMAINDER;
			queryList.addItemListener (this);
	
			add (new Label ("Query Name:"));
			gridbag.setConstraints (queryName, constr);
			queryName.setForeground (Color.black);
			queryName.setBackground (Color.white);
			add (queryName);
			constr.gridwidth = GridBagConstraints.REMAINDER;
	
			gridbag.setConstraints (queryArea, constr);
			queryArea.setForeground (Color.black);
			queryArea.setBackground (Color.white);
			add (queryArea);
			constr.gridwidth = GridBagConstraints.REMAINDER;
	
			Button[] aButtons = new Button[3];
			aButtons[0] = saveButton;
			aButtons[1] = runButton;
			aButtons[2] = resetButton;
			Panel buttonPanel = makeButtonPanel (aButtons);
			gridbag.setConstraints (buttonPanel, constr);
			add (buttonPanel);
			constr.gridwidth = GridBagConstraints.REMAINDER;

			saveButton.addMouseListener (this);
			runButton.addMouseListener (this);
			resetButton.addMouseListener (this);
	
			Label resultLabel = new Label ("Result");
			resultLabel.setFont (new Font ("Helvetica", Font.PLAIN, 16));
			resultLabel.setForeground (Color.blue);
			constr.anchor = GridBagConstraints.CENTER;
			gridbag.setConstraints (resultLabel, constr);
			constr.weighty = 1.0;
			add (resultLabel);
			constr.gridwidth = GridBagConstraints.REMAINDER;
	
			gridbag.setConstraints (resultArea, constr);
			resultArea.setForeground (Color.white);
			resultArea.setBackground (Color.black);
			resultArea.setFont (new Font ("Courier", Font.PLAIN, 10));
			add (resultArea);
			constr.gridwidth = GridBagConstraints.REMAINDER;
	
			setVisible (true);
		}
		catch (Exception e)
		{
			showStatus (e.getMessage () + " - Contact Administrator");
		}
	}

	/**
	 * Empty destroy () method overrides the parent's destroy ()
	 * method.
	 */
	public void destroy () {}

	/**
	 * Overrides the java.awt.MouseListener interface method for
	 * mouseClicked ().
	 *
	 * @param in_mevt A Mouse Event to trap.
	 */
	public void mouseClicked (MouseEvent in_mevt)
	{
		System.out.println ("in mouseClicked");
		try
		{
			if (in_mevt.getComponent () == saveButton)
			{
				Hashtable h = new Hashtable ();
				h.put ("queryname", queryName.getText ());
				h.put ("querytext", queryArea.getText ());
				VRequest vreq = new VRequest ("putqtext", h);
				VResponse vres = doPost (vreq);
				String result = new String ();
				for (int i = 0; i < vres.size (); i++)
				{
					result += vres.elementAt (i).toString () + "\n";
				}
				queryList.add (queryName.getText ());
				resultArea.setText (result);
			}
			if (in_mevt.getComponent () == runButton)
			{
				Hashtable h = new Hashtable ();
				h.put ("dbname", envList.getSelectedItem ());
				h.put ("querytext", queryArea.getText ());
				VRequest vreq = new VRequest ("getqresult", h);
				VResponse vres = doPost (vreq);
				String result = new String ();
				for (int i = 0; i < vres.size (); i++)
				{
					result += vres.elementAt (i).toString () + "\n";
				}
				resultArea.setText (result);
			}
			if (in_mevt.getComponent () == resetButton)
			{
				queryArea.setText ("");
				resultArea.setText ("");
				queryList.select (0);
				queryName.setText ("New query");
			}
		}
		catch (Exception e)
		{
			showStatus (e.getMessage () + " - Contact Administrator");
		}
	}

	/**
	 * Override other mouse event handlers.
	 */
	public void mouseEntered (MouseEvent in_mevt) { }
	public void mouseExited (MouseEvent in_mevt) { }
	public void mousePressed (MouseEvent in_mevt) { }
	public void mouseReleased (MouseEvent in_mevt) { }

	/**
	 * Overrides the java.awt.ItemListener interface method for
	 * itemStateChanged ().
	 *
	 * @param in_ievt An Item State change event to trap.
	 */
	public void itemStateChanged (ItemEvent in_ievt)
	{
		try
		{
			if (in_ievt.getItemSelectable () == queryList)
			{
				String qname = queryList.getSelectedItem ();
				Hashtable h = new Hashtable ();
				h.put ("queryname", qname);
				VRequest vreq = new VRequest ("getqtext", h);
				VResponse vres = doPost (vreq);
				String rslt = new String ();
				for (int i = 0; i < vres.size (); i++)
				{
					rslt += vres.elementAt (i).toString () + "\n";
				}
				queryName.setText (qname);
				queryArea.setText (rslt);
			}
		}
		catch (Exception e)
		{
			showStatus ("Exception: " + 
				e.getMessage () + " - Contact Administrator");
		}
	}

	/**
	 * Macro for creating a button panel.
	 *
	 * @param in_b Array of Button objects.
	 * @return Panel object containing the buttons.
	 */
	private Panel makeButtonPanel (Button[] in_b)
	{
		System.out.println ("in makeButtonPanel");
		Panel bp = new Panel ();
		bp.setLayout (new FlowLayout ());
		for (int i = 0; i < in_b.length; i++)
		{
			bp.add (in_b[i]);
		}
		return bp;
	}

	/**
	 * Populates a list object with values from the database
	 * by making a call to the servlet.
	 *
	 * @param in_l The list object to populate.
	 * @param in_s The query string.
	 * @throws java.lang.Exception
	 */
	private void makeListEntries (List in_l, String in_s)
		throws Exception
	{
		System.out.println ("in makeListEntries");
		VRequest vreq = new VRequest ((in_s.equals ("dbname") ?
			"getdbnames" : "getqnames"));
		VResponse vres = doPost (vreq);
		for (int i = 0; i < vres.size (); i++)
		{
			in_l.add (vres.elementAt (i).toString ());
		}
	}

	/**
	 * This method does the actual communication with the
	 * servlet. It opens a URL to the listening port and 
	 * invokes the servlet's services by sending the VRequest
	 * serialized object to it and reading the VResponse 
	 * serialized object from the servlet.
	 *
	 * @param in_vreq A serialized VRequest object.
	 * @return A serialized VResponse object.
	 */
	private VResponse doPost (VRequest in_vreq)
	{
		System.out.println ("in doPost");
		System.out.println (in_vreq.toString ());
		VResponse vres = new VResponse ();
		try
		{
			URL thisURL = getCodeBase ();
			String protocol = thisURL.getProtocol ();
			String host = thisURL.getHost ();
			int port = servletport;
			String suffix = servletlocation;
			URL vservlet = new URL (protocol, host, port, suffix);

			URLConnection vsconn = vservlet.openConnection ();
			System.out.println (vsconn.getURL ().toString ());

			vsconn.setDoInput (true);
			vsconn.setDoOutput (true);
			vsconn.setUseCaches (false);
			vsconn.setDefaultUseCaches (false);

			ObjectOutputStream osstream = new ObjectOutputStream (
				vsconn.getOutputStream ());
			vsconn.setRequestProperty ("Content-Type",
				"application/x-java-serialized-object");
			osstream.writeObject (in_vreq);
			osstream.flush ();
			osstream.close ();
			ObjectInputStream isstream = new ObjectInputStream (
				vsconn.getInputStream ());
			vres = (VResponse) isstream.readObject ();
			isstream.close ();
		}
		catch (ClassNotFoundException cnfe)
		{
			showStatus ("Class Not Found: " + cnfe.getMessage () +
				" - Contact Administrator");
		}
		catch (IOException ioe)
		{
			showStatus ("IO Exception: " + ioe.getMessage () +
				" - Contact Administrator");
		}
		return vres;
	}
}
