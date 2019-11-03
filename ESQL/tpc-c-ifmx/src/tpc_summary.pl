#!/usr/bin/perl
# tpc_summary.pl: this scripts parses tpcc result file and formats for excel
# Author Eric Vercelletto
# (C) 2006-2012 BeGoodenIT Consulting
# "@(#)$Id: tpc_summary.pl 77 2013-02-21 17:29:27Z  $:                                              last commit revision number"
# $Rev:  $:                                             last commit revision number
# $Author: $:                                          last commit author
# $Date: $: last commit date
BEGIN {
        $OS_win = ($^O eq "MSWin32") ? 1 : 0;
        $OS_aix = ($^O eq "aix") ? 1 : 0;
        $OS_solaris = ($^O eq "Solaris") ? 1 : 0;
        $OS_hpux = ($^O eq "hp-ux") ? 1 : 0;
        $OS_SCO = ($^O eq "sco") ? 1 : 0;
        #print "Perl version: $]\n";
        # print "OS   version: $^O\n";

            # This must be in a BEGIN in order for the 'use' to be conditiona
		
		$PublicLib=$ENV{"PUBLICLIB"};
		if ( length($PublicLib) == 0 ) {
			$PublicLib="/home/informix/incl";
		}
		eval "use lib \"$PublicLib\"";
		die "$@\n" if ($@);
        
} # End BEGIN

use PublicIfmx::Generic;
use Getopt::Long;
use File::stat;
use File::Find;
use File::Basename;
use Time::ParseDate;
use Pod::Text;
#use File::stat qw(:FIELDS);
##use Sys::Hostname;

tpc_summary () ;

sub show_doc {
	pod2text($0);
}

sub tpc_summary {
if ( ! GetOptions(
	"version"=>\$Version,
	"noheader"=>\$NoHeader,
	"resultfile=s"=>\$TpcResultFile,			# expression to select the input files
	"out=s"=>\$OutFile,				# outfile
	"append=s"=>\$AppendFile,				# outfile
	"addnew=s"=>\$AddNewFiles,				# outfile
	"view=s"=>\$Viewer,				# View output with program
	) ) {
		show_doc() ;
		exit(1) ;
	}
	$Txnum=0;
	$HostName=`hostname` ;
	chomp($HostName) ;
	if (defined($OutFile) ) {
		open OUTFILE,">",$OutFile or die "Cannot open out file ";
		$NoHeader=0 ;
	} elsif (defined($AppendFile) or defined($AddNewFiles) ) {
		if (defined($AddNewFiles) ) {
			$AppendFile=$AddNewFiles;
		}
		open (OUTFILE,">>",$AppendFile) or die "Cannot open out file " . $AppendFile ;
		$NoHeader=1 ;
	} else {
		*OUTFILE = *STDOUT ;
		$NoHeader=0 ;
	}

	if ( !defined($Where) ) {
		$Where = "." ;
	}

	if ( opendir ( WHEREDIR , $Where ) ) {
		@FList= readdir(WHEREDIR);
		@ResultFiles = grep /^$TpcResultFile/,@FList ;
		@ResultFilesList=map { s/^/$Where\//;$_ } @ResultFiles ;
		#@UnloadFile=map { s/\|\n//;$_ } <UNLOADFILE> ;
	}

	$fnum=0;
	while ( defined($ResultFilesList[$fnum]) ) {
			open RESFILE,$ResultFilesList[$fnum] or die "Cannot open result file " . $ResultFilesList[$fnum] ;
			while (<RESFILE>) {
				next if (/^\s*$/ ) ;
				if (/performed on (\d\d\d\d\-\d\d\-\d\d) at (\d\d:\d\d:\d\d) using (\d+) warehouses, (\d+) terminals/ ) {
					$Date=$1;
					$Hour=$2;
					$RunTime=sprintf "%s %s",$Date,$Hour;
					$WareHousesNum=$3;
					$TerminalsNum=$4;
				} elsif (/Start of measurement interval:\s+(\d+\.\d+) m/ ) {
					$WarmUpDuration=$1;
				} elsif (/Performed against IBM Informix Dynamic Server Version\s+(.*)\n/ ) {
					$IfmxVersion = $1 ;
				} elsif (/End of measurement interval:\s+(\d+\.\d+) m/ ) {
					$MeasureDuration=$1-$WarmUpDuration;
				} elsif (/COMPUTED THROUGHPUT: (\d+\.\d+)\s+tpmC-uva using\s+\d+\s+warehouses/) {
					$ComputedTpmC=$1;
					$TpmCUser=$ComputedTpmC/($WareHousesNum*$TerminalsNum) ;
				} elsif (/^\s*(\d+)\s+Transactions commited/ ) {
					$TotalCommitted=$1;
				} elsif (/^([\w\-]+)\s+TRANSACTIONS:$/) {
					$TxName=$1;
					$Transactions{$TxName}->{TxNum} = $TxNum++ ;
				} elsif (/^\s+(\d+)\s+Transactions within measurement time.*Total/ ) {
					$Transactions{$TxName}->{Count}=$1;
				} elsif (/^\s+Percentage:\s+(\d+\.\d+)\%/) {
					$Transactions{$TxName}->{GlobPercent}=$1;
				} elsif (/\"well done\"\s+transactions:\s+(\d+\.\d+)\%/) {
					$Transactions{$TxName}->{WellDone}=$1;
				} elsif (/^\s+Response time \(min\/med\/max\/90th\):\s+(\d+\.\d+).*(\d+\.\d+).*(\d+\.\d+).*(\d+\.\d+)/) {
					$Transactions{$TxName}->{TxMin}=$1;
					$Transactions{$TxName}->{TxAvg}=$2;
					$Transactions{$TxName}->{TxMax}=$3;
					$Transactions{$TxName}->{Tx90th}=$4;
				} elsif (/^>> TEST (\w+)/ ) {
					$Result=$1;
					if ( $NoHeader == 0 && $fnum == 0 ) {
						printf OUTFILE "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t",
						"IfmxVersion","Hostname","RunTime","WarmUpMinutes","MeasureMinutes","WareHousesNum","ComputedTpmC","TpmC/User","TotalCommitted" ,"Result";
						foreach $XName (sort {$Transactions{$a}->{TxNum} <=> $Transactions{$b}->{TxNum}} keys %Transactions) {
							printf OUTFILE "%s-Count\t",$XName;
							printf OUTFILE "%s-WellDone\t",$XName;
							printf OUTFILE "%s-GlobPrc\t",$XName;
							printf OUTFILE "%s-Min\t",$XName;
							printf OUTFILE "%s-Avg\t",$XName;
							printf OUTFILE "%s-Max\t",$XName;
							printf OUTFILE "%s-90th\t",$XName;
						}
						printf OUTFILE "\n" ;
					}	
					printf OUTFILE "%s\t%s\t%s\t%.2f\t%.2f\t%d\t%s\t%.2f\t%s\t%d\t",
					$IfmxVersion,$HostName,$RunTime,$WarmUpDuration,$MeasureDuration,$WareHousesNum,$ComputedTpmC,$TpmCUser,$TotalCommitted ,$Result ;
					foreach $TxName (sort {$Transactions{$a}->{TxNum} <=> $Transactions{$b}->{TxNum}} keys %Transactions) {
						printf OUTFILE "%s\t%s\t%s\t%s\t%s\t%.3f\t%s\t%s\t",
						$Transactions{$TxName}->{Count},$Transactions{$TxName}->{WellDone},$Transactions{$TxName}->{GlobPercent},$Transactions{$TxName}->{TxMin},
						$Transactions{$TxName}->{TxAvg},$Transactions{$TxName}->{TxMax},$Transactions{$TxName}->{Tx90th} ;
					}
					printf OUTFILE "\n";
				}
			}
		$fnum++ ;
	}
}

