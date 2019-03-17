#!/usr/bin/ksh
# dbspace-pages.sh
#   Similar in purpose to dpspace-space.sh: Display the number of free
#   pages and the percentage used for each dbspace.  Since this uses
#   the output of onstat -d, it should execute far faster than
#   dbspace-space.sh.
#
# Author:   Jacob Salomon
#           JakeSalomon@netscape.net
# Date:     1999-Sep-09
# Release:  1.0
#
onstat -d |
awk '
BEGIN {
  hex_digit_pattern = "[0-9a-f]"
  hex_pattern=""
  for (lc=1; lc<=8; lc++)
    hex_pattern = hex_pattern hex_digit_pattern
}
$1 == "address" {next}      # Skip informational lines that might
/active,/       {next}      # otherwise sneak past other filters
/Dbspaces/  {
  dbspace_section = 1
  next
}
/Chunks/    {
  dbspace_section = 0
  chunk_section = 1
  next
}
dbspace_section == 1 {
  if (!($1 ~ hex_pattern))
    next                    # If not on a real data line, skip this
  dbspnum = $2              # dbspace number
  high_dbsnum = dbspnum     # Limit my looping at END
  dbspname[dbspnum] = $NF   # Keep the dbspace name as well
}
chunk_section == 1 {
  if (!($1 ~ hex_pattern))
    next                    # If not on a real data line, skip this
  dbspnum = $3              # Again, index by dbspace number
  chunk_count[dbspnum]++    # Tally number of chunks in this dbspace
  dbsp_pages[dbspnum] += $5
                            # Add up number of pages to this dbspace 
  chunk_freepg = $6         # Free page count for chunk. If blob, will
                            # be proceeded by a ~ ; get rid of it!
  if (substr(chunk_freepg,1,1) == "~")      # If this is the case,
    chunk_freepg = substr(chunk_freepg,2)   # then lose the tilde
  dbsp_freepg[dbspnum] += chunk_freepg
                            # NOW I can tally free pages in dbspace
}
END {
  out_format = "%s|%d|%d|%d|%d|%6.2f|\n"
  printf("DB-Space  |DBS-Num|NumChunks|TotPages|FreePages|%%-Full|\n")
  for (lc=1; lc<= high_dbsnum; lc++)
  {
    ratio_full = ((dbsp_pages[lc] - dbsp_freepg[lc])/dbsp_pages[lc])
    percent_full[lc] = ratio_full * 100
    printf(out_format,
           dbspname[lc], lc, chunk_count[lc],
           dbsp_pages[lc], dbsp_freepg[lc], percent_full[lc])
  }
}
' | beautify-unl.sh
