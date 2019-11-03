#!/usr/bin/perl
# read_tpc_results.pl: this scripts parses tpcc transaction log files and gets results
# Author Eric Vercelletto
# (C) 2006-2012 BeGoodenIT Consulting
# "@(#)$Id: read_results.pl 77 2013-02-21 17:29:27Z  $:                                              last commit revision number"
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

read_tpc_results () ;

sub show_doc {
	pod2text($0);
}

sub read_tpc_results {
if ( ! GetOptions(
	"version"=>\$Version,
	"detail"=>\$DoPrintDetail,
	"after=s"=>\$After,
	"around=s"=>\$AroundTime,		# filters timestamp at timestamp +- mn or sec ex: -around "10:25#10mn" -> between
	"at=s"=>\$AtTime,					# filters timestamp at upper time unity
	"before=s"=>\$Before,
	"between=s"=>\$BetweenTime,		# between TS1 and TS2  ex: -between "10:25-10:28" -> between
	"all"=>\$MeasureAll,		# between TS1 and TS2  ex: -between "10:25-10:28" -> between
	"greater=s"=>\$GreaterThan,		# between TS1 and TS2  ex: -between "10:25-10:28" -> between
	"less=s"=>\$LessThan,		# between TS1 and TS2  ex: -between "10:25-10:28" -> between
	"help"=>\$ShowDocumentation,
	"logfiles=s"=>\$TpcLogFile,			# expression to select the input files
	"out=s"=>\$OutFile,				# outfile
	"view=s"=>\$Viewer,				# View output with program
	"where=s"=>\$Where,				# directory where the input files have to be searched
	) ) {
		show_doc() ;
		exit(1) ;
	}

$includefile="../include/tpcc.h" ;
open INCLUDE,$includefile or die "Cannot open measure file " . $includefile ;
@IncludeFileLine= grep (/#define\s+TR90th/,<INCLUDE> ) ;
%TR90th = () ;
for ( $idx=0;$idx<=$#IncludeFileLine;$idx++ ) {
	if ( $IncludeFileLine[$idx] =~ /\s+TR90th(\w+)\s+(\d+)/ ) {
		$t=$1;
		$val=$2;
		if ( $t eq "NO" ) {
			$TR90th{3}=$val;
		} elsif ( $t eq "P" ) {
			$TR90th{4}=$val;
		} elsif ( $t eq "SL" ) {
			$TR90th{7}=$val;
		} elsif ( $t eq "OS" ) {
			$TR90th{5}=$val;
		} elsif ( $t eq "D" ) {
			$TR90th{6}=$val;
		}
	}
}

close $includefile ;

open DB_LAYOUT,"ifmx_db_layout.dat" or die "Cannot open measure file " . $includefile ;
if (!defined($Where) ) {
	@WhereDirLine=grep (/VARDIR/,<DB_LAYOUT> ) ;
	if ($WhereDirLine[0] =~ /VARDIR=(.*)\n/ ) {
		$Where=$1;
	}
}
close "ifmx_db_layout.dat" ;
if ( !defined($silent)) {
	if ( defined(OS_win)) {
		system("cls");
	} else {
		system("clear");
	}
}

if ( !defined($TpcLogFile) && defined($Where) ) {
	opendir ( WHEREDIR, $Where ) or die "Cannot read directory " . $Where ;
	@FilesList = grep (/F_\d+_\d+\.log\Z/,readdir (WHEREDIR));
	@LogFilesList=map { s/^/$Where\//g; $_ } @FilesList ;
} elsif ( defined($TpcLogFile) ) {
	$LogFilesList[0] = $TpcLogFile ;
} else {
	die "Please specify log directory or log full path name";
}
# Measurement interval start timestamp: 1330956807 3 .
# Measurement interval end timestamp: 1330960407 3 .

$measurefile=sprintf "%s/medida.log",$Where ;
open MEDIDA,$measurefile or die "Cannot open measure file " . $measurefile ;
while (<MEDIDA>) {
	if ( /^Number of warehouses:\s+(\d+)/) { 
		$NumOfWarehouses=$1;
	} elsif (/Number of terminals for each warehouse:\s+(\d+)/) {
		$NumOfTerminals=$1;
	} elsif ( /Test start timestamp:\s+(\d+)\s+(\d+)/ ) {
		$StartTS=sprintf "%d.$2",$1,$2;
	} elsif ( /Measurement interval start timestamp:\s+(\d+)\s+(\d+)/ ) {
		$TestTS=sprintf "%d.%d",$1,$2;
	} elsif ( /Measurement interval end timestamp:\s+(\d+)\s+(\d+)/ ) {
		$EndTS=sprintf "%d.%d",$1;$2;
	}
}
close (MEDIDA) ;

#
if ( defined($GreaterThan) ) {
	$Greater=$GreaterThan+0;
}
if ( defined($LessThan) ) {
	$Less=$LessThan+0;
}
	
OPENLOGFILE: foreach $TpcLogFile ( @LogFilesList ) {
	if ( $TpcLogFile =~ /F_(\d+)_(\d+)/ ) {
		$WareHouse=$1;
		$Term=$2;
		if ( $WareHouse > $NumOfWarehouses || $Term > $NumOfTerminals ) {
			next OPENLOGFILE  ;
		}
	}		
	if ( -r $TpcLogFile ) {
		open TPCLOGFILE,$TpcLogFile or die "Cannot open TPCLOGFILE file, exiting";
READLOGLINE:		while ( <TPCLOGFILE> ) {
			next if ( ! /^\*\d+>/ ) ;
			if (/\*(\d+)>\s(\d+)\s(\d+)\s(\d+)\s(\d+)\s(\d+\.\d+)\s(\d+)\s(\d+)\s(\d+)\s(\d+)\s(\d+)\s(\d+)/ ) {
				( $tipo, $seg1, $mseg1, $seg_encl, $mseg_encl, $tr, $tp, $resul, $cont1, $cont2, $seg2, $mseg2) = ( $1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12) ;
				
				$CountAll{$tipo}++;
				$MsStartTs=sprintf "%d.%d",$seg1,$mseg1 ;
				$MsEndTs=sprintf "%d.%d",$seg2,$mseg2 ;
				if ( !defined($MeasureAll) && $MsEndTs < $TestTS ) {
					next READLOGLINE;
				}
				if ( !defined($MeasureAll) && $MsEndTs >= $EndTS ) {
					last READLOGLINE ;
					#next READLOGLINE ;
				}
				if ( !defined($MeasureAll) && $MsStartTs > $EndTS ) {
					last READLOGLINE ;
					#next READLOGLINE ;
				}
				if ( defined($Greater) && $tr - $Greater > 0 ) {
					next;
				}
				if ( defined($Less) && $tr+0 <= $Less ) {
					next;
				}
				$TxTime=format_TIS($seg2,"yyyy-mm-dd H:M:S") ;
				$Stats{$tipo}->{count}++;
				$Stats{$tipo}->{totaltime} += $tr ;
				if ( !defined($Stats{$tipo}->{MinTR}) ) {
					$Stats{$tipo}->{MinTR} = 999999 ;
					$Stats{$tipo}->{MaxTR} = 0 ;
				}
				$Stats{$tipo}->{MinTR} = ($tr < $Stats{$tipo}->{MinTR} ) ? $tr : $Stats{$tipo}->{MinTR} ;
				$Stats{$tipo}->{MaxTR} = ($tr > $Stats{$tipo}->{MaxTR} ) ? $tr : $Stats{$tipo}->{MaxTR} ;
				# Calculate 90tile for each transaction
				
				if ( $tr+0 < $TR90th{$tipo}+0 ) {
					$Stats{$tipo}->{TR90thCnt} += 1 ;
					$Stats{$tipo}->{TR90thTotal} += $tr ;
				}
				if ( $tr < 2 ) {
					$Stats{$tipo}->{Inf02}++ ;
				} elsif ( $tr < 5 ) {
					$Stats{$tipo}->{Inf05}++ ;
				} elsif ( $tr < 10 ) {
					$Stats{$tipo}->{Inf10}++ ;
				} elsif ( $tr < 20 ) {
					$Stats{$tipo}->{Inf20}++ ;
				} elsif ( $tr < 40 ) {
					$Stats{$tipo}->{Inf40}++ ;
				} elsif ( $tr < 80 ) {
					$Stats{$tipo}->{Inf80}++ ;
				} elsif ( $tr < 150 ) {
					$Stats{$tipo}->{Inf150}++ ;
				} else {
					$Stats{$tipo}->{Sup150}++ ;
				}
				if ( defined($DoPrintDetail) ) {
					printf "%s\t%s\t%s\t%s\t%.3f\n",$TxTime,$tipo,$WareHouse,$Term,$tr ;
				}

			}
		}
		close TPCLOGFILE ;
	}
}
$a=1 ;
	printf "Transaction\t  Count\t MinRT\t  AvgRT\t  MaxRT\t90%%\t90thAvg\t<2s\t<5s\t<10s\t<20s\t<40s\t<80s\t<150s\t>150s\n";
	foreach $tipo ( keys %Stats ) {
		if ( $tipo == 3 ) {
			$TxType="New Order";
		} elsif ( $tipo == 4 ) {
			$TxType="Payment";
		} elsif ( $tipo == 7 ) {
			$TxType="Stock Level";
		} elsif ( $tipo == 5 ) {
			$TxType="Order Status";
		} elsif ( $tipo == 6 ) {
			$TxType="Delivery";
		} else {
			$TxType=$tipo ;
		}
      $TR90thAvg=$Stats{$tipo}->{TR90thTotal}/$Stats{$tipo}->{TR90thCnt};
		printf "%-12s\t%8d\t%.3f\t%.3f\t%.3f\t%.2f\t%.3f\t%6d\t%6d\t%6d\t%6d\t%6d\t%6d\t%6d\t%6d\n",$TxType,$Stats{$tipo}->{count},$Stats{$tipo}->{MinTR},
		( $Stats{$tipo}->{totaltime}/$Stats{$tipo}->{count}), $Stats{$tipo}->{MaxTR},($Stats{$tipo}->{TR90thCnt}/$Stats{$tipo}->{count})*100,$TR90thAvg,
		$Stats{$tipo}->{Inf02},$Stats{$tipo}->{Inf05},$Stats{$tipo}->{Inf10},$Stats{$tipo}->{Inf20},$Stats{$tipo}->{Inf40},$Stats{$tipo}->{Inf80},
		$Stats{$tipo}->{Inf150},$Stats{$tipo}->{Sup150} ;
	}
	if (defined($MeasureAll) ) { $Start=$StartTS } else { $Start = $TestTS } ;
	printf "Period measure is from %s to %s ( %.2f minutes )\n",format_TIS($Start,"yyyy-mm-dd H:M:S"),format_TIS($EndTS,"yyyy-mm-dd H:M:S"),($EndTS-$Start)/60 ;

	printf "TPC thoughput for period %.3f tpmC\n",($Stats{3}->{count}/($EndTS-$Start)*60);
}
