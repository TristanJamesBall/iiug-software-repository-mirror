# lschunks.awk - awk script to maintain a database of chunks used by
#   ALL instances of OnLine on the current machine.  The file name is
#   fixed as ~informix/.chunkList and uses the following format:
# inodeNum trueInum offset k_length pathName informixdir configFile
# inodeNum:     I-Node number of the file/device containing the chunk
# trueInum:     The i-node number after chasing down symbolic links
# offset:       Offset, in K, of the chunk
# length:       Length, in K, of the chunk
# mirror:       P/M - Primary chunk or a mirror?
# pathname:     Kinda obvious, IMO ;-)
# configfile:   The value of $ONCONFIG or $TBCONFIG for the instance
#               using that chunk
# servername:   The value of INFORMIXSERVER, if appropriate
# informixdir:  The value of $INFORMIXDIR for the instance using that
#               chunk
#
# The fields <trueinum, offset, length>, as a set, must be unique
# within the file but this is not enough - I will be checking for
# overlap as I build the array.
#
# The path parameters are what you would use to enter one of the
# following commands:
# tbspaces to add a dbspace or chunk
# onspaces to add a dbspace or chunk
# 
# Command options:
#   -AA Adds All of the current chunk definitions to the chunk list,
#       provided that no chunk inthe current instance conflicts with
#       any existing chunks.
#   -AC dbspace path offset length [m-path m-offset]
#       Adds a Chunk (and it's mirror) to the list, as well as running
#       the appropriate tbspaces/onspaces command, provided there is
#       no conflict.
#   -AD dbspace path offset length [m-path m-offset]
#       Creates a dbspace - its primary chunk [& mirror].  Otherwise,
#       identical to AC
#   -AT dbspace path offset length [m-path m-offset]
#       Creates a TEMP dbspace - primary chunk [& mirror].  Otherwise,
#       identical to AC
#   -AB blobspace pg_unit path offset length [m-path m-offset]
#       Creates a blobspace - its primary chunk [& mirror]. Otherwise
#       identical to -AC and AD.
#   -CC path offfset length
#       Checks if the proposed chunk would conflict with anything
#       already in the chunks list.
#   -CI path offset length Mirror
#       Performs same check as -CC, then inserts parms into chunk list
#       without adding chunk to system.  Use this to register chunks
#       already in the OnLine system.
#   -CV 
#       Just verify the current list and update inodes and/or major/minor 
#       numbers if needed.
#
BEGIN {
    # Initialize the necesary environment
    #
    awkkfile = "lschunks.awk";
    if (ARGC < 2)
    {
        usage();
        exit (1);
    }
    lfname = infxhome = idir = icfg = iserv = spcmd = stcmd = "";
    page_size = "";

    if ((lc = init_params()) < 0)
    {
        usage();                    # Remind user how to do it
        exit 1;                     # Bad operation - get out
    }
    if ((lc = init_env()) < 0)      # Initialize variables with env info
        exit 1;                     # Hope it worked!

    list_size = init_list();        # Gather up the chunks list, as is

    # validate parameters and get to work!

    if (parm_optype == "-AA")
        chunks_added = add_current();   # validate current system
    else
    if (parm_optype == "-AC")
        chunks_added = generate_one("C"); # Validate params, add to list
    else
    if (parm_optype == "-AD")
        chunks_added = generate_one("D"); # Validate params, add to list
    else
    if (parm_optype == "-AB")
        chunks_added = generate_one("B"); # Validate params, add to list
    else if (parm_optype == "-AT")
        chunks_added = generate_one("T"); # Validate params, add to list
    else if (parm_optype == "-CC")
        chunks_valid = check_chunk(parm_path, parm_offset, parm_length);
                                    # Validate params, don't add
    else if (parm_optype == "-CI")
        chunks_valid = insert_chunk(parm_path, parm_offset,
                                    parm_length, parm_mirror);
                                    # Validate, add, don't run tbspaces
    else if (parm_optype == "-CV")
        print "Verify complete.";
        chunks_valid = 0;
    exit 0;
}
#
#=====================================================================
# init_params() - Initialize a set of global variables according to the
#                 parameter list on the line.
# Parameters: None, but implicitly uses the ARGV[] array
# Local variables:
#   rval - Just a return value for validity. 0 if valid, -1 of bad op
# Sets global variables:
# parm_optype   Type of operation
# parm_dbspace  Name of dbspace to add/expand
# parm_path     Path name of device
# parm_offset   Offset into device
# parm_length   Length of chunk
# parm_mpath    Path of mirror for chunk
# parm_moffset  offset of mirror for chunk
# parm_pgunit   page unit for adding a blobspace
# parm_mirror   Set only for CI - P or M for mirror status of a chunk
#=====================================================================
function init_params(rval){
    rval = 0;                   # Start optimistic;
    parm_optype = ARGV[1];      # Operation type
    #
    # Note - no special processing for -AA. Just checking on valid
    # operation
    #
    if (parm_optype == "-AA")   # Wants to generate/append to list
        rval = 0;               # Dummy operation for the IF
    else
    if (parm_optype ~ "-A[CDT]") # if adding chunk, creating dbspace
    {                           # or creating a temp space
        parm_dbspace = ARGV[2]; # name of dbspace
        parm_path    = ARGV[3]; # Name of device/file
        parm_offset  = ARGV[4]; # Offset into the device
        parm_length  = ARGV[5]; # Kinda obvious!
        parm_mpath   = ARGV[6]; # Mirror, null if not specified
        parm_moffset = ARGV[7]; # Mirror as well. Null if not specified
    }
    else
    if (parm_optype == "-AB")   # If creating a blob space, params are
    {                           # slightly different.
        parm_dbspace = ARGV[2]; # name of dbspace
        parm_pgunit  = ARGV[3]; # Page unit of the blob space
        parm_path    = ARGV[4]; # Name of device/file
        parm_offset  = ARGV[5]; # Offset into the device
        parm_length  = ARGV[6]; # Kinda obvious!
        parm_mpath   = ARGV[7]; # Mirror, null if not specified
        parm_moffset = ARGV[8]; # Mirror as well. Null if not specified
    }
    else
#
# Function init_params() - Continued

    if (parm_optype ~ "-C[CI]") # Just want to check on a proposed chunk
    {                           # or register (insert) a chunk in list
        parm_path    = ARGV[2]; # Name of device/file
        parm_offset  = ARGV[3]; # Offset into the device
        parm_length  = ARGV[4]; # Kinda obvious!
        parm_mirror  = ARGV[5]; # Copy the mirror status (May be null)
        if (parm_mirror !~ "[PM]")  # If not P or M
            parm_mirror = "?";  # Leave unknown; not all that important
    }
    else
    if (parm_optype == "-CV")
    {
        rval = 0
    }
    else
    {
        rval = -1;              # No valid operation.
    }
    
    return (rval);              # Inform caller of status
}
#
#=====================================================================
# init_env() - Function to get vital info about the current environment.
#              Obtains such vitals such as:
#              - Full path name of the list file
#              - Environment variables INFORMIXDIR, TBCONFIG/ONCONFIG,
#                INFORMIXSERVER (if appropriate)
#
# Parameters: None.
# Local Variables:
#   cmdl - Command line string
#   ifxsub - String representing a subdirectory
#   lc - loop counter or other spare variable
# Sets global variables:
#   lfname - List File name
#   infxhome - Home directory for user informix
#   idir - Value of INFORMIXDIR
#   icfg - Value of ONCONFIG or TBCONFIG
#   iserv - Value of INFORMIXSERVER (if relevant)
#   spcmd - Command to use - onspaces or tbspaces
#   stcmd - Command to use - onstat or tbstat
#   page_size - Size of a page in this system, in K.
#   list_file - Name of file that holds the list of chunks
#=====================================================================
function init_env(cmdl, ifxsub, lc) {
    # To locate the list file, I need informix's home directory
    #
    cmdl = "grep informix /etc/passwd|cut -f6 -d:" # informix's home
    lc = cmdl | getline infxhome;   # dir; Execute, capture output
    close(cmdl);                    # Close command line pipeline
    if (lc < 1)                     # If getline failed or EOF
    {
        printf("init_env(): <%s | getline> Failed; Error <%d>\n",
               cmdl, lc);
        return -1;                  # indicate failure
    }
    ifxsub = "etc";                 # Help piece together path names
                                    # of ON/TB-config file
    lfname = ".chunkList";          # Naked file name, w/no directory
    list_file = infxhome "/" lfname; # *This* is the name of list file
#
# init_env() _ Continued

    #
    # To help maintain the .chunkList file, I need the values of
    # INFORMIXDIR and ONCONFIG (TBCONFIG for 5* systems).
    #
    config_env = "ONCONFIG";        # Assume DSA for the nonce
    idir = getenv("INFORMIXDIR");   # Get these environment variables
    icfg = getenv("ONCONFIG");      # ONCONFIG overrides TBCONFIG
    if (icfg == "")                 # but if no ONCONFIG
    {
        config_env = "TBCONFIG";    # DSA assumption was wrong
        icfg = getenv("TBCONFIG");  # then get value of TBCONFIG
        iserv = "(Pre-DSA)";        # make sure it looks "NON-DSA"
    }
    if (iserv == "")                # If I have not set this above
        iserv = getenv("INFORMIXSERVER"); # Should be blank for 5.0 env
    if ((idir == "") || icfg == "") # If vital vars are not set
    {
        print "INFORMIXDIR and TB/ON-CONFIG must be set" ;
        return (-2);                # Complain and get out
    }
    cfgpath = idir "/" ifxsub "/" icfg; # Full path of config file
    cmdl = "test -f '" cfgpath "'"; # Test if the config file exists
    if ((not_there = system(cmdl)) != 0)    # using test -f
    {
        print "Cannot access file: <" cfgpath ">" ;
        exit 2;
    }
    if (config_env == "ONCONFIG")   # If we are in a DSA environment
    {
        spcmd = "onspaces";         # Set up to use these commands
        stcmd = "onstat";
    }
    else                            # Pre-DSA - Use tb-version
    {
        spcmd = "tbspaces";
        stcmd = "tbstat";
    }
    # Piece together command to find the buffer size
    cmdl = "grep BUFFSIZE " cfgpath "| awk '{print $2}' "
    lc = cmdl | getline page_size;
    close (cmdl)
    if (lc != 1)
    {
        printf("init_env(): <%s | getline> failed: Error <%d>\n",
                cmdl, lc);
        return (-3);
    }

    if ((page_size != 2048) && (page_size != 4096))
    {
    page_size = 2048;
    printf("Defaulting to pagesize %d\n", page_size);
    } else printf("Using pagesize %d\n", page_size);

    page_size /= 1024;          # I only want number of K in a page
}
#
#=====================================================================
# init_list() - Function to read the list file into an array (really a
#               set of arrays - awk is not kind to structures.)
#               Also sets up an array of major & minor device numners
#               indexed on inode numbers.
# Parameters: None
# Local Variables:
#   base_inum   Inode number of the a path in the chunks list
#   trueinum    True i-node number of that path, after chasing symbolic
#               links.
#   koffset     The offset of that chunk onto the path name - in K
#   klength     The length of that chunk
#   k_combine   The "key" value for this chunk-list entry
#   lc          Loop counter and overall useful variable
#   current_tin True inumber of the path in current loop round
#=====================================================================
function init_list(base_inum, trueinum, koffset, klength, k_combine,
                   lc, current_tin)
{
    changes = 0;

    lc = 0;                         # Use as entry counter
    while ((getline < list_file) > 0) # Read existing file, if present
    {
        base_inum = $1;
        trueinum = $2;
        koffset = $3;
        klength = $4;
        k_combine = trueinum "-" koffset "-" klength;   # Key for list
        list_inum[k_combine] = base_inum;
        list_tinum[k_combine] = trueinum;
        list_offset[k_combine] = koffset;
        list_length[k_combine] = klength;
        list_end[k_combine] = koffset + klength - page_size;
                        # Offset, in K, of the last page of the chunk
        list_mirror[k_combine] = $5;    # Mirror status
        list_path[k_combine] = $6;
        list_icfg[k_combine] = $7;
        list_server[k_combine] = $8;
        list_idir[k_combine] = $9;
        current_tin = get_tinode(list_path[k_combine]);
                                        # Get true inode value
#
# Function init_list() - Continued

        # Note that someone may have re-linked a device/file
        #
        if (current_tin != list_tinum[k_combine])
        {                           # If it has been re-linked
            printf("Warning: Path <%s> link or device has been changed\n",
                    list_path[k_combine]);
            printf("\t from <%s> to <%s>\n",
                    list_tinum[k_combine], current_tin);
            list_tinum[k_combine] = current_tin;   # Copy new true value
            list_inum[k_combine]  = get_inode(list_path[k_combine]);
                                    # and refresh the direct inumber
	    changes++;
        }
        lc++;                       # Count up number of entries
    }
    close(list_file);
    if (changes) 
    {
	output_all();
        changes = 0;
    }
    return (lc);                    # Let caller know how many chunks
                                    # (List file may not exist yet)
}
#
#=====================================================================
# add_current - Function to add the current instances chunks to the
#               list.  Of course, each chunk will be checked against
#               the existing list.
# Parameters: None
# Local Variables:
# lc            Local counter
# getspace_cmd  The completed tbstat or onstat command
# chunk_flag    indicates that the command is returning chunk data now
# ovlstat       Indicates we found an overlap in the current row
# ovl_whoops    Indicates we found an overlap somewehere
# rval          Return value
# 
# Returns:
# - If no overlap, the number of chunks in current instance
# - If overlap, -(number of overlaps detected)
#=====================================================================
function add_current(lc, getspace_cmd, chunk_flag, ovlstat, ovl_whoops)
{
    getspace_cmd = stcmd " -d";     # tbstat or onstat -d
    chunk_flag = 0;
    lc = ovl_whoops =0;             # Initialize counters
    while (getspace_cmd | getline)  # loop to get onstat output
    {
        if ($1 == "Chunks")     # Reached the line that says "Chunks"
        {
            chunk_flag = 1;     # Indicate that we are now entertaining
            continue;           # Skip the chunk list columns heading
        }
        if (chunk_flag == 1)    # Previous line said "Chunks"
        {
            chunk_flag = 2;     # Indicate we're past that as well
            continue;           # skip heading line for list of chunks
        }
        if (chunk_flag != 2)    # If we're not yet up to the chunk list
            continue;           # then don't bother with this line.

        # Still here: We're into the chunk list in the onstat output
        #
        # Note that getline sets NF.  Last data on line is path of chunk
        #
        if (NF < 8)             # On "totals" line @ end of chunks list
            continue;           # quit this final round
        cur_path = $NF;         # Get path name
        flag_field_num = NF - 1; # as well as field num for chunk flags
        cur_offset = $4 * page_size;    # and offset, in K
        cur_length = $5 * page_size;    # and size, in K
	cur_flag = $flag_field_num;
#
# Function add_current() - Continued

        cur_inode = get_inode(cur_path);    # Get inumber; reference
        cur_tinode = get_tinode(cur_path);  # & true inumber
        cur_combine = cur_tinode "-" cur_offset "-" cur_length
        # Above is the key to the entry in the table.  
        if ((scan_overlap(cur_path, cur_offset, cur_length)) != 0)
        {
            ovl_whoops++; continue;     # Tally & go for the next record
        }
        # Still here in this round of the loop: The chunk does not
        # overlap anything in the chunks list. Sooo....
        #
        list_inum[cur_combine] = cur_inode;     # add this entry to the
        list_tinum[cur_combine] = cur_tinode;   # internal chunk list
        list_offset[cur_combine] = cur_offset;  # array
        list_length[cur_combine] = cur_length;
        list_end[cur_combine] = list_offset[cur_combine]
                              + list_length[cur_combine]
                              - page_size;  # Calculate end for overlap
        # Primary or mirror
        list_mirror[cur_combine] = substr( cur_flag, 1, 1 );
        list_path[cur_combine] = cur_path;
        list_icfg[cur_combine] = icfg;      # These 3 items are not
        list_server[cur_combine] = iserv;   # really needed but will
        list_idir[cur_combine] = idir;      # ease I/O later.
        #
        lc++;                   # Count how many legit chunks we found
    }
    close (getspace_cmd);       # Conserve file descriptors
    #
    # OK, list has been built.  Note that if the current instance
    # already has overlapping chunks (screw-up with links), they will be
    # detected above.
    #
    # Now, about a return value: I'd like to return the number of legit
    # chunks.  But if there was ANY overlap, even internal, I don't
    # want to add this instance to the chunks list. So here's the deal:
    # If no overlaps, return the number of chunks in this instance.
    # Otherwise, return negative(number of overlaps detected).
    #
    if (ovl_whoops > 0)             # Any overlaps detected?
        rval = - ovl_whoops;        # Yes - Whoops!
    else
    {
        rval = lc;                  # No - set for count of chunks
        output_all();               # and [re]write out entire array
    }
    return (rval)
}
#
#=====================================================================
# generate_one() - Generate one or two entries in the chunks list.
#                  This function also generates the tbspaces/onspaces
#                  command to actually insert the entries into the list.
# Parameters:
#   gen_type: D for creating a DBspace,
#             B to generate a BLOBspace,
#             T to generate a TEMP space,
#             C for adding a chunk to a DBspace.
#             In all cases, mirror parameters are handled.
# Local Variables:
#   space_cmd   String that actually generates the add chunk or create
#               dbspace command.
#   lc          Loop counter.
#   rval        A return value - 0, 1 or 2 _ Number of chunk entries
#               added tothe list.
# Globals Used: The parm_* variables initialized in init_params
#=====================================================================
function generate_one(gen_type,   lc, space_cmd, rval)
{
    rval = 0;                       # Set this now - pessimistically
    if (gen_type ~ "[CTD]")
    {   # tb/onspaces -c to create [temp] dbspace or add a chunk
                                    # Piece together onspaces command
        if (gen_type == "C")        # If just adding a chunk to an
        {                           # existing dbspapce/BLOBspace
            space_cmd = spcmd " -a " parm_dbspace;
        }
        else
        {                           # Creating dbspace - maybe TEMP
            space_cmd = spcmd " -c -d " parm_dbspace;
            if (gen_type == "T")    # If it happens to be a TEMP space
                space_cmd = space_cmd " -t";    # att TEMP flag
                                    # Resume composing onspaces command
        }
        # Above took care of minor differences in onspaces command for
        # creating DBspace or adding a chunk to it.  Rest of command
        # is same for all 3 possibilities: Dbspace, TempSpace, AddChunk
        #
        space_cmd = space_cmd " -p " parm_path " -o " parm_offset \
                              " -s " parm_length
        if (parm_mpath != "")       # If mirroring is involved
        {
            space_cmd = space_cmd " -m " parm_mpath " " parm_moffset
        }
    }
#
# Function generate_one() - Continued

    else if (gen_type == "B")
    {                               # Creating a blob space
        space_cmd = spcmd " -c -b "; # Start piecing command together
        space_cmd = space_cmd parm_dbspace  " -g " parm_pgunit \
                          " -p " parm_path " -o " parm_offset \
                          " -s " parm_length
        if (parm_mpath != "")       # If mirroring is involved
        {
            space_cmd = space_cmd " -m " parm_mpath " " parm_moffset
        }
    }
    else
    {
        printf ("generate_one(%s) - Bad parameter\n", gen_type);
        usage();
    }
    # onspaces command has been generated.  But before I use it
    # I want to check if primary or mirror chunk pass muster.
    #
    lc = scan_overlap(parm_path, parm_offset, parm_length);
    if (lc > 0)                     # If we have overlap
        return (rval);              # no chunks will be added
    if (parm_mpath != "")           # If a mirror chunk is involved
    {
        lc = scan_overlap(parm_mpath, parm_moffset, parm_length);
        if (lc > 0)                 # If we have overlap
            return (rval);          # no chunks will be added
    }
    # At this point, the tb/onspaces command is ready to run.
    #
    lc = system(space_cmd);         # Execute the command
    if (lc == 0)                    # If command worked - space added!
    {
        rval += append_one(parm_path, parm_offset, parm_length, "P");
        if  (parm_mpath != "")      # If mirrors are involved
        {
            rval += append_one(parm_mpath, parm_moffset, parm_length,
                               "M");
        }
    }
    # rval has counted the number of chunks added
    output_all();                   # Rewrite the chunks list file
    return (rval);
}
#
#=====================================================================
# check_chunk() - Simply check if a proposed chunk would overlap
#                 anything in the current list.
# Parameters:
#   p_path
#   p_offset
#   p_length
#
# Returns: negative number if it would overlap, 0 if no overlap
# Local Variables:
#   rval    return value
#=====================================================================
function check_chunk(p_path, p_offset, p_length,  rval)
{
    rval = 0;                   # Start optimistic
    rval = - scan_overlap(p_path, p_offset, p_length);
    return (rval);              # All messages are taken care of.
}
#
#
#=====================================================================
# insert_chunk() - Insert the given parameters into the list, provided
#                  they don't overlap other chunks.
# This function is used for registering a chunk already in an OnLine
# instance.
# Parameters:
#   p_path
#   p_offset
#   p_length
#   p_mirror    P or M
#
# Returns: negative number if it would overlap, 0 if no overlap
# Local Variables:
#   rval    return value
#=====================================================================
function insert_chunk(p_path, p_offset, p_length, p_mirror,  rval)
{
    rval = check_chunk(p_path, p_offset, p_length);
    if (rval == 0)
    {
        rval = append_one(p_path, p_offset, p_length, p_mirror);
        output_all();
    }
    return (rval) ;
}
#
#=====================================================================
# append_one() - Place the given parameters in the list, in memory only 
# Parameters:
#   path    Name of the file/device
#   offset  C'mon already! Ain't this obvious?  Anyway, this is in K.
#   length
#   pm      "P" for primary, "M" for mirror
# Local variables:
#   loc_inum    Local I-node numbers
#   loc_tinum   Local true inode number
#   loc_key     Norse god of mischief (OK, local key value)
# Globals used:
#   list_size   Number of entries in the list - may be 0
#=====================================================================

function append_one(path, offset, llength, pm,
                    loc_inum, loc_tinum, loc_key)
{
    loc_inum = get_inode(path);     # Get the simple i-node number
    loc_tinum = get_tinode(path);   # and true inode number
    loc_key = loc_tinum "-" offset "-" llength
    list_inum[loc_key] = loc_inum;
    list_tinum[loc_key] = loc_tinum;
    list_offset[loc_key] = offset;
    list_length[loc_key] = llength;
    list_mirror[loc_key] = pm;
    list_path[loc_key] = path
    list_icfg[loc_key] = icfg;          # Remember the ON/TBCONFIG param
    list_server[loc_key] = iserv;       # the $INFORMIXSERVER name
    list_idir[loc_key] = idir;          # and $INFOMRIXDIR

    list_size++;                        # Bump to next possible entry

    return (list_size);                 # Return new size of list
}
#
#=====================================================================
# output_all() - copy entire array to the list file
# Local variables:
#   l_path, l_cgf, l_server, l_idir
#       All these are integers - length of the longest instance of
#       each of these fields.  Used for formatting.
#   bu_file  - Name of backup file for the chunks list
#   cmdl     - Spare variable for shell commands
#   sort_cmd - A sort command line to output the data in the desired
#              order.
#   ix - Loop counter & space variable
#=====================================================================
function output_all(l_path, l_icgf, l_server, l_idir,
                    bu_file, cmdl, sort_cmd, ix)
{
    # OK, here's the plan - I will scan the list to get the widest
    # value for each entry in the list.  I will use this value to format
    # the list on the way out.
    # Note also - I will sort the list on the way out as well - by
    # true-inode, offset, length
    #
    l_path = l_icfg = l_server = l_idir = 0;

    sort_cmd = "sort +1 -4 -n  > " list_file;

    cmdl = "test -f '" list_file "'"; # Before I backup list file, is
                                    # there a list file to back up?
    if ((ix = system(cmdl)) == 0)
    {                               # If there is a list file to back up
        # Get date, time as  yyyy mm dd hh mm ss
        "date +'%Y %m %d %H %M %S'" | getline;
        bu_file = list_file ".bu." \
                  $1 "-" $2 "-" $3 "-" $4 ":" $5 ":" $6;
        # We have the name of the backup chunks-list file.
        cmdl = "mv " list_file " " bu_file;
        if ((ix = system(cmdl)) != 0)
        {                           # If backup command has failed
            printf ("Unable to create backup file <%s>; error %d\n",
                     bu_file, ix);
            printf("Output operation aborted\n")
            exit (lc);              # Give up now
        }
    }
    # OK, preliminaries are taken care of.
#
# Function output_all() - Continued
#
    # Scan for longest strings for nice formatting.
    for (ix in list_tinum)
    {
        if (length(list_path[ix]) > l_path)
            l_path = length(list_path[ix]);
        if (length(list_icfg[ix]) > l_icfg)
            l_icfg = length(list_icfg[ix]);
        if (length(list_server[ix]) > l_server)
            l_server = length(list_server[ix]);
        if (length(list_idir[ix]) > l_idir)
            l_idir = length(list_idir[ix]);

    }
    for (ix in list_tinum)
    {
        printf("%10d %10s %10d %10d %c %*s %*s %*s %*s\n",
               list_inum[ix], list_tinum[ix],
               list_offset[ix], list_length[ix],
               list_mirror[ix],
               l_path, list_path[ix],
               l_icfg, list_icfg[ix],
               l_server, list_server[ix],
               l_idir, list_idir[ix]) | sort_cmd ;
    }
    close(sort_cmd);
}
#
#=====================================================================
# scan_overlap() -  See if a proposed chunk overlaps the existing items
#                   in the list.
# Parameters:
#   path:   Path name of the file/device
#   offset: Offset, in K, into the file/device
#   length: Length (K) of the proposed chunk
# Local Variables:
#   lc - Loop counter
#   tn - true inode number
#   whoops - Number of overlaps detected
# Globals:
#   The arrays of list items.
#   cfgpath - The full path name of the operating tb/onconfig file
#   idir    - The operating $INFORMIXDIR
#   (Not iserv - this can change between runs - Aliasing, y'know)
# Returns: The number of overlaps
#=====================================================================
function scan_overlap(path, offset, llength, 
                      lc, tn, whoops)
{
    whoops = 0;
    tn = get_tinode(path);          # Get true inode number of path
    for (lc in list_tinum)
    {
        # Before we complain of an overlap, make sure the chunk being
        # proposed is not already in the list in the operating instance.
        # If I don't check for this, then I will be complaining about
        # every existing chunk in the operating environment whenever I
        # run the -AA function.  In order to ascertain (loooove those
        # fancy words! ;) that I'm looking at a chunk in my current
        # operating environment, it has to pass some stringent tests:
        #
        if (   (idir == list_idir[lc])      \
            && (icfg == list_icfg[lc])      \
            && (path == list_path[lc])      \
            && (offset == list_offset[lc])  \
            && (llength == list_length[lc]) )
            continue;               # Comparing a chunk against itself;
                                    # don't test for overlap.
        if (overlap(list_tinum[lc], list_offset[lc], list_length[lc],
                   tn, offset, llength))
        {
            ovl_msg_e(list_path[lc], list_offset[lc], list_length[lc], list_tinum[lc],
                      path, offset, llength, tn,
                      cfgpath, list_server[lc])
            whoops++;
        }
    }
    return whoops;
}
#
# scan_overlap() - Additional notes
#
# Note: Regarding the test for same-chunk/instance that I performed
# before checking for overlap:  I checked for identical:
# - $INFORMIXDIR
# - $TB/ONCONFIG
# - pathname, offset and length.
#
# This leave one minor loophole in the lschunks script:
# Someone trying to add a chunk in the current instance that exactly
# overlays an existing chunk.  I did not want to make this function
# dependent on whether the command was AA or AC.  I am leaving this
# hole in the code because when we execute the onspaces command to add
# this exact-overlay chunk, the command will fail with the message that
# "chunk exists".  We won't add it to the list anyway becuase onspaces
# will return a non-0 value to us.
#
#=====================================================================
# overlap - Function to determine if set of chunk parameters overlaps
#           the specified chunk.
# Issues error message for every incident of overlap
# Parameters:
#   ck_inum:    I-number of the existing chunk device
#   ck_offs:    Offset of existing chunk
#   ck_len:     Length of existing chunk
#   p_inum:     I-number of the proposed chunk device
#   p_offs:     Offset of proposed chunk
#   p_len:      Length of proposed chunk
# Local variables:
#   ck_end:     Offset of end of tested chunk
#   p_end:      End of proposed chunk
# Global Variables:
#   inod_mmnums[] - Array of major & minor numbers, indexed on true
#                   inode numbers.
#
# Returns:
#   1 if they overlap, 0 if they don't
#=====================================================================

function overlap(ck_inum, ck_offs, ck_len,
                 p_inum, p_offs, p_len,
                 ck_end, p_end, rval) {
    ck_end = ck_offs + ck_len - page_size;  # End-offset; existing chunk
    p_end = p_offs + p_len - page_size;     # End offset; proposed chunk

    # I now have start/end for chunk.  I can test if the proposed
    # chunk coincides with the chunk currently being examined
    # Test: If either the beginning or end of the proposed chunk
    # lies between the extrema of another chunk with the same
    # inode number, we have an overlap.  If the inode numbers are not
    # the same, perhaps the major & minor numbers of the inodes are the
    # same, so we check for that as well.

    rval = 0;                   # Start optimistic! Assume no overlap

    # if (   (  (p_inum == ck_inum)  \
            # || (inod_mmnums[p_inum] == inod_mmnums[ck_inum]) ) \
    if (   p_inum == ck_inum \
        && (  (p_offs >= ck_offs && p_offs <= ck_end)   \
            ||(p_end  >= ck_offs && p_end  <= ck_end) ) \
       )
    {
        rval = 1;               # Yup - there is an overlap
    }
    return rval;
}
#
#=====================================================================
# getenv(): Function to mimic the same-named C function
# Parameter:    Name of an environment variable
# Local:        lcmd - String to form a command
#               rval - value to be returned to caller
#=====================================================================
function getenv(envname,  lcmd, rval){
    lcmd = "echo $" envname ;       # Let shell echo the value
    lcmd | getline rval;            # capture in local variable
    close(lcmd);                    # Close the pipe
    return rval;
}
#
#
#=====================================================================
# ovl_msg_e() - Function to output an error message regarding an
#               overlap.
# Parameters:   The paths, offsets, and lengths of the proposed and
#               existing chunks.
#=====================================================================
function ovl_msg_e(e_path, e_off, e_len, e_ti, p_path, p_off, p_len, p_ti,
                   cfg, srv){
    errmg1 = sprintf("Overlap: Current chunk: <%s-%d-%d>[%s]",
                      p_path, p_off, p_len, p_ti);
    errmg2 = sprintf("\t Versus registered chunk: <%s-%d-%d>[%s]",
                      e_path, e_off, e_len, e_ti);
    errmg3 = sprintf("In instance TBCONFIG: %s, INFORMIXSERVER: %s",
                      cfg, srv);
    print errmg1 ;
    print errmg2 ;
    print errmg3 ; 
}
#
#=====================================================================
#
# get_inode() - Get the inode number of a named file
# Parameters:
#   - fname:    Name of the file
# Local variables:
#   - lcmd:     Command string
#   - rval;     Return value
#=====================================================================
function get_inode(fname, itype,     lcmd, rval){
    lcmd = "ls -i " fname " | awk '{print $1}'"
    lcmd | getline rval;            # Capture inumber
    close(lcmd);
    return rval;
}
#
#=====================================================================
# get_tinode() - Get the true inode number and update/augment the
#                inod_mmnums[] and inod_tpath[] arrays with the
#                major/minor numbers and the true path name (after
# Parameters:
#   path:   This should be obvious
# Returns:  The true inode number of the file, after chasing all
#           possible symbolic links.
# Side effects:
#   Arrays inod_mmnums[] and inod_tpath[] have been augmented.
#   Note that a repeat call with the same path name results in a
#   harmless (if a bit inefficient) rewrite of the same entries in
#   the arrays.
#
# Local variables:
#   rval        Return Value
#   cur_devtyp  Device type character of the current file
#   savedFS     A saved copy of the special variable FS, because this
#               function requires its own exotic field separator.
#   lscmd       A string to contain the ls command
# Globals used:
#   inod_mmnums Array: Major,minor numbers of the device
#   inod_tpath  Array: True path name correcponding to a device/file
#=====================================================================
function get_tinode(path,    rval, cur_devtyp, savedFS, lscmd)
{
    rval = "";              # Start with no return value
    savedFS=FS;             # Save the field separator
    FS="[, ]*";             # Be delimited by either blank or comma
    #
    # The * is to combine spaces as 1 delimiter.  It would also combine
    # multiple commas as a single delimiter but for the ls command, I
    # don't have to worry about multiple commas.  I'm also not really
    # concerened about commas embedded in the file name.  However, such
    # wierd device names do call into question the usefulness of the
    # inod_tpath array.
    #
    lscmd = "ls -ilL " path; # Command line to get info, chase links
    lscmd = lscmd "|sed -e s/\"^[ ]*\"//g";
    lscmd | getline;        # Capture necessary file info

    rval = $1;              # True inode number to return to caller
    cur_devtyp = substr($2, 1, 1);  # Get first letter of perm mask
#
# Function get_tinode() - Continued
    if (cur_devtyp ~ "[bc]")        # Is it block or char device?
    {
        inod_mmnums[rval] = sprintf("%d-%d", $6, $7);
        # Special device: string is major-num,minor-num
        inod_tpath[rval] = $11; # Get true path name 
	rval = inod_mmnums[rval];
    }
    else
    {
        inod_mmnums[rval] = rval;   # non-device - just repeat inumber
        inod_tpath[rval] = $10; # Get true path name 
    }
    close(lscmd);
    FS = savedFS;           # Restore field separator

    return rval;
}
#
#=====================================================================
# usage() - function to output help text
# Parameters: None
# Local Variables:
#   msg: Array of string variables to hold message text
#   lc, lcc:  Loop counters
#   cmfile: Assumed name of this awk script
#=====================================================================
function usage(msg, lc, cmfile) {
    lc = 0;                     # Start low
    cmfile = "[n]awk -f lschunks.awk -- "
    msg[++lc] = "Usage";
    msg[++lc] = cmfile " -AA (Adds current chunks to list)";
    msg[++lc] = cmfile " -AC dbspace path offset length " \
                             " [mpath moffset]";
    msg[++lc] = "\t  (Adds 1 chunk [and mirror] to the list)";
    msg[++lc] = cmfile " -AD dbspace path offset length" \
                             " [mpath moffset]";
    msg[++lc] = "\t  (Adds a dbspace with appropriate parameters)";
    msg[++lc] = cmfile " -AT dbspace path offset length" \
                             " [mpath moffset]";
    msg[++lc] = "\t  (Adds temp dbspace with appropriate parameters)";
    msg[++lc] = cmfile " -AB blobspace page-unit" \
                             " path offset length [mpath moffset]";
    msg[++lc] = "\t  (Adds a BLOBspace with appropriate parameters)";
    msg[++lc] = cmfile " -CC  path offset length";
    msg[++lc] = "\t  (Checks proposed chunk parameters for conflict" \
                " but does not add to list)";
    msg[++lc] = cmfile " -CI  path offset length {P|M}";
    msg[++lc] = "\t  (Checks proposed chunk parameters for conflict," \
                " and adds it to list."; 
    msg[++lc] = "\t   This command does not run tbspaces/onspaces)";
    msg[++lc] = cmfile " -CV";
    msg[++lc] = "\t  (Validate current chunk list for changes in inode & major/minor";
    msg[++lc] = "\t   device numbers due to reboot and update.";
    msg[++lc] = "\t   This command does not run tbspaces/onspaces)";
    for (lcc =1; lcc < lc; lcc++)
        printf ("%s\n", msg[lcc]);
}
