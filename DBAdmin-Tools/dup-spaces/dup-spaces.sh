#!/usr/bin/ksh
# dup-spaces.sh - Produces onspaces commands to replicate all dbspaces,
#                 chunks, temp spaces and blob spaces as on current
#                 system.
# Author:        Jacob Salomon
#                JakeSalomon@yahoo.com
# First Release: 2000-03-15
#
# Based on copy-spaces.sh
#    by Peter Stiglich, DBA at ProMark One Marketing Services
#       stiglich@promarkone.com
#  Web: http://www.promarkone.com
#
# This is complete revision of copy-spaces.sh. Unlike copy-spaces.sh,
# dup-spaces.sh is mostly a wrapped AWK script, working with an
# internal array rather than with temp files.
#
# My primary motivation for this rewrite was my need for BLOBspace
# support.
#
# Revision: 2003-09-23
# Made a small change in the awk one-liner to determine page size from
# the last line of onstat -b. This is to accomodate a small difference
# in onstat -b output introduced in IDS 9.x.
# Thanks to Rajesh Kapur (E-mail omitted) for bringig this to my
# attention.
#
# Possible Bug:
# On one of my HP-UX system, the AWK script completes its job but then
# seems to hang.  All output is complete so no harm done if you are
# using this script to help replicate your system. Just CTRL-C out.
#
# Revision 2004-12-08
# Attempt to work around above bug: Instead of piping onstat -d directly
# into stdin of the awk script, explicitly send it to a temp file and #
# have the awk script operate on the file.
#
# Revision 2006-05-22
# Release 10 of IDS gives the DBA the ability to create a dbspace whose
# page size is different from the system default. For these, my method
# of determining the page size is useless; onstat -b shows the page
# sizes for all buffer pools. Hence, for release 10 and up I must use
# the page-size given in the dbspace description section of onstat -d.
#
# Preliminaries:
#
# Calculate page size for informix on this machine. Takes advantage of
# the little message on the last printed line of onstat -b.
#
PGSIZE=$(( $(onstat -b|tail -2|head -1|awk '{print $(NF-2)}') / 1024 ))
# Note: In light of Revision 2006-05-22, the above value becomes useless
# for IDS 10 and above because each dbspace can have a different page
# size. Hence, the awk script may decide to ignore the passed PGSIZE
# setting for Informix rel 10 and above.
#
TEMP_OUT=/tmp/dup-spaces.onstat-d-$$.out
#
# Program really begins executing here:
#
onstat -d >${TEMP_OUT}
gawk -v pg_size=$PGSIZE '
BEGIN {
  in_chunks = 0
  in_dbspaces = 0
  max_chunk_nnum = 0    # For use as loop limit
  alt_pgsizes = 0       # Assume all pages are fixed size, as in
                        # Informix below release 10.
}

/Dbspaces/  {       # Dbspace info will start after next line
  in_dbspaces = 1   # Indicate rediness for heading line
  next              # No more processing this line
}

in_dbspaces == 1 {  # Have passed the first dbspaces heading line.
                    # My current line is the dbspaces column headings
  if (NF > 8)       # If there are more than 8 columns, this is rel 10+
  {                 # with a pgsize column in dbspace section
    alt_pgsizes = 1 # Flag to set pg_size for each dbspace
    mflag_pos = 65  # Mirror status flag will be in position 65 on line
  }
  else
  {                 # If using rlease <= 9, use familiar settings
    alt_pgsizes = 0 # Flag to not set pg_size for each dbspace
    mflag_pos = 56  # Mirror status flag will be in position 56 on line
  }
  rflag_pos = mflag_pos + 1 # Recovery status flag is after mirror flag
  tflag_pos = rflag_pos + 1 # Temp/Blobspace status flag is next
  gflag_pos = tflog_pos + 1 # Big-chunk status flag is next
  in_dbspaces = 2   # Set stage for processing dbspace data
  next              # no more work here
}

/active,/ {         # Reached end of either dbspaces or chunks section
  in_dbspaces = 0   # Prevent anymore dbspace processing
  if (in_chunks > 0) # If I was processing chunks
    chunk_count = $1 # save counter for later loop limit
  in_chunks = 0     # In any case, no longer processing chunks either
  next
}

/Chunks/ {          # Beginning chunk information - first header line
  in_chunks = 1     # Prepare for next line
  next
}
#
in_chunks == 1 {    # On second header line of chunks section
  in_chunks = 2     # Set for handling chunk data
  next
}
#
in_dbspaces == 2 {  # Real dbspace data to work with.
  # Plan: Build an "structure" array of dbspace information
  #       Use this information when dealing with chunk data
  #
  dbs_num = $2      # dbspace number
  fchunk[dbs_num] = $4
  dbname[dbs_num] = $NF # Dbspace name is always last field on line
  if (alt_pgsizes == 1)
  {
    dbspace_pgsize[dbs_num] = $6/1024   # Page size is in the data row
  }
  else
  {
    dbspace_pgsize[dbs_num] = pg_size   # Page size is always same
  }

  is_mirrored[dbs_num] = substr($0, mflag_pos, 1) # Mirrored or Not?

  is_temp[dbs_num] = ""     # Start assuming it is an ordinary dbspace;
  is_blob[dbs_num] = ""     # neither TEMP nor BLOB space.
  is_sblob[dbs_num] = ""    # Not even a Smart blobspace
  blob_psize[dbs_num] = 0   # If blob space, calculate page size later
  tbflag = substr($0, tflag_pos, 1) # Get the temp/blob flag

  # tbflag may be blank, B (blobspace), S (Smart blobspace), T (temp)
  #
  #printf ("mflag_pos is %d and the flags are <%s>\n",
  #        mflag_pos, substr($0, mflag_pos, 4)) # %%% DEBUG
  # %%% DEBUG
  #printf ("For dbspace %s, tbflag = <%s>\n", dbname[dbs_num], tbflag)
  if (tbflag == "B") is_blob[dbs_num] = tbflag;
  if (tbflag == "S") is_sblob[dbs_num] = tbflag;
  if (tbflag == "T") is_temp[dbs_num] = tbflag;
}   # End processing line of dbspace information
#
in_chunks == 2 {    # Real chunk data to work with
  chunk_num = $2    # Identify the chunk number first
  if (chunk_num > max_chunk_num)
    max_chunk_num = chunk_num
  cflags = $(NF-1)  # Flags is next-to-last field on line
  cur_dbsnum = $3   # What dbspace does this chunk belong to?
  if (chunk_num == fchunk[cur_dbsnum])  # Is this chunk the first chunk
    is_first[chunk_num] = 1             # of its dbspace? Mark it so
  else                                  # If not first in its dbspace
    is_first[chunk_num] = 0             # then also mark it so

  if (substr(cflags,1,1) == "P")    # If it is primary chunk of a pair
  {
    chunk_offset = $4               # Offset of chunk, in pages
    chunk_pages = $5                # Size of chunk, in pages
    pchunk_dbsnum[chunk_num] = cur_dbsnum   # Save dbspace num of chunk
    pchunk_dbsname[chunk_num] = dbname[$3]  # and grab the dbspace name
    pchunk_path[chunk_num]   = $NF  # Path is last field on line
    pchunk_offset[chunk_num] = chunk_offset * dbspace_pgsize[cur_dbsnum]
    pchunk_size[chunk_num]   = chunk_pages * dbspace_pgsize[cur_dbsnum]

    # If this is first primary chunk of a blobspace, calculate size of
    # blob page in this space.
    #
    if (is_blob[cur_dbsnum] == "B" && is_first[chunk_num])
    {
      blob_pages = $7               # Size of chunk in blob pages
      blob_psize[cur_dbsnum] = chunk_pages / blob_pages
    }
  }
  else                          # i.e. (substr(clags,1,1) == "M")
  {
    mchunk_offset[chunk_num] = $4 * pg_size
    #mchunk_size[chunk_num]   = chunk_pages * pg_size
    mchunk_path[chunk_num]   = $NF  # Path is last field on line
  }

}   # End processing line of chunk information
#
END {   # Turn the array information into onspaces commands
# print "Entered END portion"   # %%%DEBUG
  sort_cmd = "sort -n"
  for (chunk_num = 1; chunk_num <= max_chunk_num; chunk_num++)
  { # Plan: Logically divide the command line into several sections
    #       piece together each portion. Then combine them all in string
    if (!(chunk_num in pchunk_dbsnum))  # If this index does not corres-
      continue                          # pond with a chunk number, skip

    dbs_num = pchunk_dbsnum[chunk_num]  # Get the dbspace number

    # command: The command part
    #
    command = "onspaces"
    if (chunk_num == 1)         # If first chunk, generate the command
      command = "#X " command   # but commented out

    # primary_part: Naming the dbspace with create or add-chunk option
    #               Also determine if regular, temp, blob or smart-blob
    # Note that the primary part is much simpler when adding a chunk
    # than when creating the dbspace.
    #
    if (is_first[chunk_num])    # First chunk in dbspace: CREATE command
    {                           # Create option for dbspace/blobspace
      d_t_type = ""             # First assume vanilla space, not temp
      d_k_type = ""             # Assume no special page-size param
      d_s_type = "-d"           # First assume dbspace, not blob space
      bp_size = ""              # If not blob space, no page size param
#     printf ("For dbspace %s, is_temp is <%s>\n",
#             dbname[dbs_num], is_temp[dbs_num]) #%%% DEBUG
      if (is_temp[dbs_num] == "T") # but these asumptions are flexible..
        d_t_type = "-t"
      if (is_blob[dbs_num] == "B")
      {
        d_s_type = "-b"         # Option to create blobspace
        bp_size = sprintf("-g %d",  # compose page-size part here
                          blob_psize[dbs_num])
      }
      if (is_sblob[dbs_num] == "S")
        d_s_type = "-S"         # Option to create smart-blobspace

      # For IDS 10+, duplicate the page size for this dbspace
      #
      if ( alt_pgsizes == 1 )
      {
        d_k_type = sprintf ("-k %d", dbspace_pgsize[dbs_num])
      }
#     printf("For dbspace %s, d_t_type is %s\n",
#            dbname[dbs_num], d_t_type) # %%% DEBUG %%%

      # Results:
      # For vanilla dbspace: d_s_type = "-d",
      #                      d_t_type & bp_size are both empty strings
      # For Temp dpspace:    d_s_type = "-d", d_t_type = "-t"
      # For BLOB space:      d_s_type = "-b", bp_size = "-g <size>"
      #                      d_t_type is empty string
      # For SmartBLOB space: d_s_type = "-S",
      #                      d_t_type & bp_size are both empty strings
#
      # Now put them all together for the primary part of the command
      #
      primary_part = sprintf("-c %s %s %s %s %s",
                             d_s_type, dbname[dbs_num],
                             d_k_type, d_t_type, bp_size)
    }
    else                        # Secondary chunk: ADD command
      primary_part = sprintf("-a %s", dbname[dbs_num])
#
    # pchunk_part: Location of the primary (not mirror) disk space
    #
    pchunk_part = sprintf("-p %s -o %d -s %d",
                          pchunk_path[chunk_num],
                          pchunk_offset[chunk_num],
                          pchunk_size[chunk_num])

    # mchunk_part: Mirror chunk section, if appropriate
    #
    mchunk_part = ""            # First assume no mirroring
    if (is_mirrored[dbs_num] == "M")
      mchunk_part = sprintf("-m %s %d",
                            mchunk_path[chunk_num],
                            mchunk_offset[chunk_num])

    # OK, we have all our components for the command line.
    #
    command_string = sprintf("%s %s %s %s",
                             command, primary_part,
                             pchunk_part, mchunk_part)

    print command_string
  } # END <for (chunk_num in pchunk_path)>
} ' $TEMP_OUT
rm $TEMP_OUT

