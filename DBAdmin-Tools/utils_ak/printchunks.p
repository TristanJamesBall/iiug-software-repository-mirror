#! /usr/bin/perl
eval "exec /usr/opt/gnu/bin/perl -S $0 $*"
    if $running_under_some_shell;
			# this emulates #! processing on NIH machines.
			# (remove #! line above if indigestible)

eval '$'.$1.'$2;' while $ARGV[0] =~ /^([A-Za-z_]+=)(.*)/ && shift;
			# process any FOO=bar switches

$cnfg = '    ';
$lines = 0;

while (<>) {
    ($Fld1,$Fld2,$Fld3,$Fld4,$Fld5,$Fld6,$Fld7,$Fld8,$Fld9) = split(' ', $_,
      999);
    if ($cnfg ne $Fld7) {	#???
	$cnfg = $Fld7;
	$srvr = $Fld8;
	$sdir = $Fld9;
	printf "\n\nServer: %s   Config: %s   INFORMIXDIR: %s\n\n", $srvr,
	  $cnfg, $sdir;
	printf "     INODE(TRUEIN)  TY   OFFSET     SIZE    PATHNAME\n";
	printf
	  "     -------------  --  --------  --------  -----------------------------\n";
    }

    $inod = $Fld1;
    $tnod = $Fld2;
    $offs = $Fld3;
    $size = $Fld4;
    $type = $Fld5;
    $path = $Fld6;

    $real = readlink $path;

    if ($inod eq $tnod) {
        printf "     %5.5d(%6.6s)  %-2.2s  %8d  %8d  %s\n",
           $inod, 
           $tnod, 
           $type, 
           $offs, 
           $size, 
           $path;
    } else {
        printf "     %5.5d(%6.6s)  %-2.2s  %8d  %8d  %s(%s)\n",
           $inod, 
           $tnod, 
           $type, 
           $offs, 
           $size, 
           $path,
	   $real;
    }
    $lines += 1;
}

if ($lines == 0) {
    printf "Chunk file not found or empty!\n";
}
