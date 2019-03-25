#!/usr/local/bin/perl -w

@results = ();
@pids = ();
$childpid = 0;
$count = -1;
$seed = "";
$iotype = "-io";
$paramsfile = "";
$naiovec = 10;

sub pusage {
  print "Usage: iotest -f [paramsfile] [-random seed]\n";
#  print "     : iotest -aio naiovec -f [paramsfile] [-random seed]\n";
  print "     : iotest -paramsformat\n";
  exit -1;
}

sub psamplefile {
  print "#\n";
  print "# NOTE: All sizes in kbytes, tests will run in parallel\n";
  print "#       Place '#' before any line you want to comment out\n";
  print "#\n";
  print "# partition-name     test-type   size       offset        blocksize\n";
  print "#\n";
  print "/dev/rdsk/c0t0d0s4   R           1024       0             4\n";
  print "/dev/rdsk/c0t1d0s4   W           1024       0             4\n";
  exit -2;     
}

sub procopts {
  my $cnt = 0;
  my $arg = "";
  while ($cnt <= $#ARGV) {
    $arg = $ARGV[$cnt];
    if ($arg eq "-paramsformat") {
	psamplefile;
    }
    elsif ($arg eq "-f") {
	$paramsfile = $ARGV[$cnt+1];
	$cnt += 2;
    }
    elsif ($arg eq "-random") {
	$seed = $ARGV[$cnt+1];
	$cnt += 2;
    }
    elsif ($arg eq "-io") {
	$iotype = $arg;
	$cnt += 1;
    }
    elsif ($arg eq "-aio") {
	$iotype = $arg;
	$naiovec = $ARGV[$cnt+1];
	$cnt += 2;
    }
  }
  if ($paramsfile eq "") {
    pusage;
  }
}

# single disk diskspeed test runner  
sub run_diskspeed {
my $disk = $_[0];
my $type = $_[1];
my $size = $_[2];
my $offset = $_[3];
my $blksz = $_[4];
my $count = $_[5];

#print "In run_diskspeed\n";

my $outfile = "/tmp/output.".$count;
open(OUTFILE, "> $outfile");

if ($iotype eq "-io") {
  $cmd = "./diskspeed -R $disk -s $size -o $offset -b $blksz -random $seed";
} 
elsif ($iotype eq "-aio") {
  print "not implemented yet\n";
  exit -1;
#  $cmd = "./aiospeed -R $disk -s $size -o $offset -b $blksz -V ".$naiovec;
}
else {
  print "Unknown io type \"$iotype\"\n";
  exit -2;
}

if ($seed ne "") {
  $cmd .= " -random $seed";
}

#print "Launching $cmd\n";

open(CMD, "$cmd |") or die("Couldn't open command\n");
while (<CMD>) {
  chop;
  print "$_\n";
  printf OUTFILE "$_\n";  
}
close(CMD);
close(OUTFILE);
}

# build results
sub buildresults {
my $outfile = "/tmp/output.".$_[0];
sleep 1;
#print "attempting to open outfile $outfile\n";
open(FH2, $outfile) or die("Couldn't open outfile in buildresults\n");
while (<FH2>) {
	 chop;
	 push(@results, $_);
}
close(FH2);
unlink $outfile;
}

# compute aggregate result
sub aggregate {
my $totalbytes = 0;
my $totaltime = 0.0;
my $totalios = 0.0;
for $i (0 .. $#results) {
 my @fields = split(' ',$results[$i],13);
 $totalbytes += $fields[2];
 if ($fields[5] > $totaltime) {
 	$totaltime = $fields[5];
 }
 $totalios += $fields[5]*$fields[11];
}
my $avgkbps = $totalbytes / $totaltime;
my $avgios = $totalios / $totaltime;
sleep 1;
printf "Aggregate:  %3d MB in %.3f secs, Rate: %.3f MB/sec, IO: %.3f ios/sec\n", $totalbytes, $totaltime, $avgkbps, $avgios;
}

sub main {

procopts;

# read disks and tests
open(PARAMS, $paramsfile) or die("Could not open file\n");
while (<PARAMS>) {
  chop;
  if ( /#(.*)/ ) {
    }
  elsif ( /[\/a-zA-Z0-9]+/ ) {
     $count++;
     ($disk, $type, $size, $offset, $blksize) = split(' ', $_, 5);
     #print "DISK = $disk\n";
	 #print "TEST = $type\n";
	 #print "SIZE = $size\n";
	 #print "OFFSET = $offset\n";
	 #print "BLKSZ = $blksize\n\n";
	 
	 if ($childpid = fork) {
	 	 push(@pids, $childpid);
	 } elsif (defined $childpid) {
	 	 run_diskspeed($disk, $type, $size, $offset, $blksize, $count);
		 exit 0;
	 }
   }
 }

# wait for children to get done
my $ret = 0;
for ($i=0; $i<$#pids && $ret!=-1; $i++) {
  $ret = waitpid($pids[$i], 0);
}

#build results list
for $j (0 .. $count) {
 buildresults($j);
}

# build aggregate
&aggregate;
}

&main;
