#! /usr/local/bin/perl
#	TEMPTAB : generate info on current temporary tables 
#	SCCS: temptab.pl 1.4 00/08/30 10:46:58
#
#	Author: Richard Thomas <ret@mac.com>
#
  $arg1 = $ARGV[0];
  $arg2 = $ARGV[1];

  $qtext =<<EOSTR ;
    SELECT n.dbsname, n.owner, n.tabname,
	ROUND(i.ti_created / 5),
	TRUNC(2020/i.ti_rowsize), COUNT(*),
	SUM(i.ti_nptotal), SUM(i.ti_nrows)
      FROM systabnames n, systabinfo i
      WHERE BITVAL(i.ti_flags, "0x0020") = 1
	AND i.ti_partnum = n.partnum
EOSTR

  $qtext = "$qtext AND n.owner = \"$arg2\"\n" if $arg1 eq "-u";
  $qtext = "$qtext AND n.dbsname = \"$arg2\"\n" if $arg1 eq "-d";
      
  $qtext = "$qtext GROUP BY 1,2,3,4,5\n";

  if($arg1 eq "-s")
  {
    $qtext = "$qtext ORDER BY 7 DESC\n";
  }
  else
  {
    $qtext = "$qtext ORDER BY 1,2,3\n";
  }

$qtext = "UNLOAD TO \"/tmp/temptab.$$\" DELIMITER \"|\"\n$qtext";
undef @ARGV;

  open(SQL, "echo '$qtext' | dbaccess -e sysmaster 2>/tmp/temptab_err_log.$$ |")
	|| die "Cannot open sysmaster! $!\n";

  close SQL;

open(STDIN, "/tmp/temptab.$$") || die "Cannot find DB output!\n$!\n";

while(<>){
  ($dbn, $own, $tab, $cdt, $rpp, $frg, $pgs, $rws) = split(/\|/);
  $mxr = " - ";
  $d_o_t = join(".", $dbn, $own, $tab);
  $mxr = $pgs * $rpp if ($rws == 0);
  write;
  }

print STDOUT "==================================== ===== =========== =========== ===========\n" if $dbn;

unlink ("/tmp/temptab.$$","/tmp/temptab_err_log.$$");

exit;

format STDOUT_TOP =

database.owner.tabname               frags    pages       rows       max rows
==================================== ===== =========== =========== ===========
.

format STDOUT =
@<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< @#### @########## @########## @>>>>>>>>>>
$d_o_t, $frg, $pgs, $rws, $mxr
.
