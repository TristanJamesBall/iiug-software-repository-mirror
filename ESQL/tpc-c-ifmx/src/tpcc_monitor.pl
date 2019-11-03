#!/usr/bin/perl
# tpcc_monitor.pl: this scripts provide near real time TPCC results
# Author Eric Vercelletto
# (C) 2006-2012 BeGoodenIT Consulting
# "@(#)$Id: tpcc_monitor.pl 77 2013-02-21 17:29:27Z  $:                                              last commit revision number"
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
use Time::HiRes;
use Time::HiRes qw[gettimeofday tv_interval];
use Pod::Text;
#use File::stat qw(:FIELDS);
##use Sys::Hostname;

tpcc_monitor () ;

sub show_doc {
	pod2text($0);
}

sub tpcc_monitor {
if ( ! GetOptions(
	"version"=>\$Version,
	"interval=i"=>\$Interval,
	"at=s"=>\$AtTime,					# filters timestamp at upper time unity
	"before=s"=>\$Before,
	"until=s"=>\$Until,
	"during=s"=>\$During,
	"between=s"=>\$BetweenTime,		# between TS1 and TS2  ex: -between "10:25-10:28" -> between
	"out=s"=>\$OutFile,				# outfile
	) ) {
		show_doc() ;
		exit(1) ;
	}

if ( !defined($silent)) {
	if ( defined(OS_win)) {
		system("cls");
	} else {
		system("clear");
	}
}
if (!defined($ENV{"IFMXTOOLSTEMPDIR"})) {
	$IFMXTOOLSTEMPDIR="/tmp" ;
} else {
	$IFMXTOOLSTEMPDIR=$ENV{"IFMXTOOLSTEMPDIR"};
}

if ( defined($Until) || defined($During) ) {
	$UK = 1 ;
	( $BeforeTS,$BeforeString,$AfterTS,$AfterString) = 
	DetermineTimeCoverage ( $AtTime, $BetweenTime , $AroundTime, $Before, $After,$Until,$During ) ;
} else {

	$paramfile="ifmx_db_layout.dat";
	open PARAM,$paramfile or die "Cannot open measure file " . $paramfile ;
	if (!defined($Where) ) {
		@WhereDirLine=grep (/^VARDIR=/,<PARAM> ) ;
		if ($WhereDirLine[0] =~ /^VARDIR=(.*)\s+/ ) {
			$Where=$1;
		}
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
		} elsif ( /Test start timestamp:\s+(\d+)/ ) {
			$StartTS=$1;
		} elsif ( /Measurement interval start timestamp:\s+(\d+)/ ) {
			$TestTS=$1;
		} elsif ( /Measurement interval end timestamp:\s+(\d+)/ ) {
			$BeforeTS=$1;
		}
	}
	close (MEDIDA) ;
}


#my $Statement = "select value from sysprofile where name = \"iscommits\"";
#( $status, @CommitCount ) = execute_select_statement ("sysmaster",$Statement ) ;
#if ( $CommitCount[0] =~ /(\d+)/ ) {
	#$FormerTXCount=$1;
	#$StartTXCount=$FormerTXCount ;
#}
$Now=time() ;
$Start=time() ;
$NowString=format_TIS($Now,"yyyy-mm-dd H:M:S") ;
$Duration=0;
read_onstat_p () ;
MAINLOOP:
while ( $Now < $BeforeTS ) {
	$LoopStartMS=[gettimeofday()];
	if ( $Duration < $Interval*1000 ) {
		$SleepTime=(($Interval*1000) - $Duration)/1000 ;
		Time::HiRes::sleep($SleepTime ) ;
	}	

	#my $Statement = "select value from sysprofile where name = \"iscommits\"";
	#( $status, @CommitCount ) = execute_select_statement ("sysmaster",$Statement ) ;
	$milliseconds = tv_interval($LoopStartMS)*1000;
	$LastTS=$NowString ;
	$Duration = $milliseconds ;
	$DurationS = $Duration * 1000 ;
	if ( $Now > $Start ) {
		#$TXCount=$1;
		#$TXCount=$TXCount;
		#$TXNewCountFS=$TXCount-$StartTXCount;
		#$TXNewCOuntFS_PM=((($TXNewCOuntFS*0.45)/($Now-$Start))*60);
		#$TXNewCOunt=$TXCount-$FormerTXCount;
		#$TXNewCOunt_PM=($TXNewCOunt/$DurationS)*60;
		#$FormerTXCount=$TXCount;
		#printf "%s\t%d\t%d\t%d\t%d\r",$NowString,$TXNewCountFS,$TXNewCOuntFS_PM,$TXNewCOunt,$TXNewCOunt_PM;
		read_onstat_p () ;
	}

	if ( defined($EstimatedIterationsNb) && $loopnumber > 4 ) {
		last MAINLOOP ;
	}
	$Now=time() ;
	$NowString=format_TIS($Now,"yyyy-mm-dd H:M:S") ;
} # end mainloop
}

sub execute_select_statement {
	my ($DbName,$Statement) = ( @_ ) ;
	my $Suffix=cvt_TIS_DSF(time (),"yyyymd_hms") ;
	my $TempUnloadFile=sprintf "%s/SqlSt%s.unl",$IFMXTOOLSTEMPDIR,$Suffix ;
	my $TempStdOutFile=sprintf "%s/%s.out",$IFMXTOOLSTEMPDIR,$Suffix ;
	my $TempErrorFile=sprintf "%s/%s.err",$IFMXTOOLSTEMPDIR,$Suffix ;
	my $TempCmdFile=sprintf "%s/%s.sql",$IFMXTOOLSTEMPDIR,$Suffix ;
	
	if ( defined($OS_win) && $OS_win == 1 ) {
		$TempCmdFile =~ s/\//\\/g ;	
		$TempErrorFile =~ s/\//\\/g ;
		$TempUnloadFile =~ s/\//\\/g ;
		$TempStdOutFile =~ s/\//\\/g ;
	}
	open CMDFILE,">$TempCmdFile" or die "Cannot open Sql command file " . $TempCmdFile ;
	printf CMDFILE "unload to %s\n%s\n",$TempUnloadFile,$Statement ;
	close ( CMDFILE );
	$Command = sprintf "dbaccess %s %s 1>%s 2>%s",$DbName,$TempCmdFile,$TempStdOutFile,$TempErrorFile ;
	$status=system($Command) ;
	open (ERRFILE,$TempErrorFile) or die "Cannot open $TempErrorFile for reading";
	@Errors = grep (/\d+:.*error/,<ERRFILE>);
	if ( $KeepTempFile != 1 ) {
		unlink ($TempErrorFile);
	}
	if ( $#Errors < 0 ) {
		open (UNLOADFILE,$TempUnloadFile) or die "Cannot open $TempUnloadFile for reading";
		@UnloadFile=map { s/\|\n//;$_ } <UNLOADFILE> ;

		if ( $KeepTempFile != 1 ) {
			unlink ($TempUnloadFile);
			unlink ($TempStdOutFile) ;
			unlink ($TempErrorFile) ;
			unlink ($TempCmdFile) 
		}
		return "OK",@UnloadFile ;
	} else {
		$errors=join('',@Errors);
		return $errors,"";
	}
} # execute_select_statement 

sub read_onstat_p {
open ONSTAT,$cmd ;
while ( <ONSTAT> ) {
	if ( /IBM\s+Informix\s+Dynamic\s+Server Version\s+(.*)\s+--\s+(.*)\s+--\s+Up (.*) -- \d+\s+Kbytes/) {
		$Version=$1;
		$Status=$2;
		$Uptime=$3;
	}
	if ( /^\s*\d+\s+\d+\s+\d+\s+\d+\s+\d+\s+\d+\s+\d+\s+(\d+)\s+\d+/ ) {
		$TS=time() ;
		if ( $IterationNum == 0 ) {
			$InitTime=$TS ;
			$InitCommitNum=$1;
			$LastCommitNum=$1;
			last ;
		} else {
			$CommitNum=$1;
			$CommitNumInElapsed=$CommitNum-$LastCommitNum;
			$Elapsed=$TS-$LastTime;
			$CumElapsed=$TS-$InitTime;
			$LastTime=$TS ;
			$LastCommitNum=$CommitNum ;
				# printf "%d %d / %d %d\n",$CommitNum,$Elapsed,$CumCommitNum,$CumElapsed ;
			printf "Current: %7d Average: %7d (%-25s)\r",($CommitNumInElapsed/$Elapsed*60)/2.06,(($CommitNum-$InitCommitNum)/$CumElapsed)/2.06*60,$Status ;
		}
		last;
	}
}
close ONSTAT;
$IterationNum++ ;
}
