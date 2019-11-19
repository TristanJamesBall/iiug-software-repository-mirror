#!/usr/bin/perl
# ifmx_logparse.pl: this scripts parses informix dynamic server MSGPATH file
# Author eric.vercelletto@begooden-it.com
# Use, but do not sell
###########################################################################
# This program is free software; you can redistribute it and/or modify it
# under the terms of the GNU General Public License as published by the
# Free Software Foundation; either version 2 of the License, or (at your
# option) any later version.
#
# This program is distributed in the hope that it will be useful, but
# WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
# General Public License FOR more details.
#
# You should have received a copy of the GNU General Public License along
# with this program; IF not, write TO the Free Software Foundation, Inc.,
# 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA
#
###########################################################################
BEGIN {
        $OS_aix = ($^O eq "aix") ? 1 : 0;
        $OS_solaris = ($^O eq "Solaris") ? 1 : 0;
        $OS_hpux = ($^O eq "hp-ux") ? 1 : 0;
        $OS_SCO = ($^O eq "sco") ? 1 : 0;
        #print "Perl version: $]\n";
        # print "OS   version: $^O\n";

            # This must be in a BEGIN in order for the 'use' to be conditiona
		
		$PublicLib=$ENV{"PUBLICLIB"};
		if ( length($PublicLib) == 0 ) {
			$PublicLib="/export/informix/ifxtools/incl";
		}
		eval "use lib \"$PublicLib\"";
		die "$@\n" if ($@);
		$Version="@(#)$Id: ifmx_logparse.pl 319 2015-12-21 17:20:35Z  $:";
        
} # End BEGIN

use PublicIfmx::Generic;
use Getopt::Long;
use File::stat;
use File::Find;
use File::Basename;
use Time::ParseDate;
use Pod::Text;

ifmx_logparse () ;

sub show_doc {
	pod2text($0);
}

sub ifmx_logparse {

# go get ifmx_logparse.pl default values
if ( basename($0) =~ /ifmx_(\w+)\.pl/ ) {
	$ParametersFile=sprintf "%s/%s.params",$ENV{"IFMXETCDIR"},$1;
}
if ( -r $ParametersFile ) {
	@CommandsToEval=SetCustomParameters($ParametersFile);
	while (defined($CommandsToEval[$cte])) {
		eval $CommandsToEval[$cte] ;
		$cte++ ;
	}
}

if ( ! GetOptions(
	"version"=>\$ShowVersion,
#   Timestamp options
	"after=s"=>\$After,
	"around=s"=>\$AroundTime,					# filters timestamp at timestamp +- mn or sec ex: -around "10:25#10mn" -> between
	"at=s"=>\$AtTime,								# filters timestamp at upper time unity
	"before=s"=>\$Before,						# shows line before timestamp
	"between=s"=>\$BetweenTime,				# between TS1 and TS2  ex: -between "10:25-10:28" -> between
	"startfromlast"=>\$StartFromLastMode,	# starts reading from the last line read in the last session
	"sincebeginning"=>\$SinceBeginning,		# starts reading from the beginning of the file
#   File selection options
	"logfile=s"=>\$MsgPathFile,				# ( full path ) reads the file indicated instead of default log file
	"logdir=s"=>\$MsgPathDir,					# reads all the file included in this directory
	"filematches=s"=>\$FileMatches,			# expression to select the input files
	"purge=s"=>\$PurgeBefore,					# purges the file before TS ( not operational yet)
#   Contents filter options
	"stats"=>\$Stats,								# between TS1 and TS2  ex: -between "10:25-10:28" -> between
	"errors"=>\$TrapErrors,						# shows all the errors
	"critical"=>\$TrapCritical,				# shows the critical errors
	"longtx"=>\$TrapLongTX,						# shows long transactions occurrences
	"essential"=>\$ShowEssentialInfo,		# clears checkpoint, logical log start and end, and 'superfluous' info
	"exhaustive"=>\$ShowExhaustiveInfo,		# shows all this info
	"checkpoint"=>\$TrapCheckpoints,			# Shows the checkpoints related info
	"bounces"=>\$TrapBounces,					# Shows the instance rebounces
	"silentfor=i"=>\$SilenceTime,				# shows the period where Informix does not write for N seconds
	"logicallog"=>\$LogicalLogs,				# traps logical logs switches and calculates fill duration
	"backup"=>\$BackupInfo,						# shows backups occurences
	"ressourcealloc"=>\$TrapRessourceAlloc,# shows automatic ressource allocations
	"cdr"=>\$TrapCDR,								# show replication events
	"events=s"=>\$TrapEvents,					# shows events specified by value
	"parammodif"=>\$TrapParamEdit,			# shows modifications of ONCONFIG parameters
	"performanceadvisory"=>\$TrapPerfAdvisory,# shows performance advisory messages
	"warning"=>\$TrapWarnings,					# shows warning messages
#  regular expressions
	"expression=s"=>\$RegExp,					# regular expression to be searched in the log file
	"icexpression=s"=>\$ICRegExp,				# regular expression (ignorecase)  be searched in the log file
	"refine=s"=>\$RefineExp,					# additionnal regexp in the log file
	"icrefine=s"=>\$ICRefineExp,				# additionnal regexp (ignorecase) in the log file
	"xclude=s"=>\$ExcludeExp,					# additional regexp to exclude in the log file
	"icxclude=s"=>\$ICExcludeExp,				# additional regexp to exclude in the log file
#  Output options
	"outfile=s"=>\$OutFile,						# outfile
	"displaycommand=s"=>\$DisplayCommand,	# View output with program
	"tailf"=>\$TailF,								# simulate tail -f of the log file
	"reverse"=>\$Reverse,						# Not sure ....
	"noclearscreen"=>\$NoClearScreen,		# Do not clear screen at beginning
	"help"=>\$ShowDocumentation,
	#"orexp=s"=>\$OrExp,							# OR expression added to Reg Expression
	#"icorexp=s"=>\$ICOrExp,					# OR expression added to Reg Expression
	) ) {
		show_doc() ;
		exit(1) ;
	}

if (defined($ShowVersion)) {
	printf "%s\n",$Version;
	exit(0);
}

if(defined($ShowDocumentation)) {
	show_doc();
	exit(0);
}
if ( !defined($silent) && !defined ($NoClearScreen)) {
	if ( defined(OS_win)) {
		system("cls");
	} else {
		system("clear");
	}
}

if ( !defined($MsgPathFile) ) {
	if ( !defined($ENV{"INFORMIXDIR"} )){
		die "Cannot proceed, please set INFORMIXDIR env variable" ;
	} else {
		$INFORMIXDIR=$ENV{"INFORMIXDIR"} ;
	}
	if ( !defined($ENV{"INFORMIXSERVER"} )) {
		die "Cannot proceed, please set INFORMIXSERVER env variable" ;
	} else {
		$INFORMIXSERVER=$ENV{"INFORMIXSERVER"} ;
	}

	if ( !defined($ENV{"ONCONFIG"} ) && !defined($MsgPathDir) ) {
		die "Cannot proceed, please set ONCONFIG env variable" ;
	} else {
		$ONCONFIG=$ENV{"ONCONFIG"} ;
	}

	if ( !defined($MsgPathDir) && !defined($FileMatches) ) {
		$OnconfigFile=sprintf "%s/etc/%s",$INFORMIXDIR,$ONCONFIG ;
		if ( -r $OnconfigFile ) {
			open ONCONFIG,$OnconfigFile or die "Cannot open ONCONFIG file, exiting";
			while ( <ONCONFIG> ) {
				next if ( ! /^MSGPATH\s+([\w\/\-\.\$\\\~\:]+)/ ) ;
				$MsgPathFile=$1;
				if ( $MsgPathFile =~ /\$(\w+)/ ) {
					$Variable=$1 ;
					$MsgPathFile =~ s/\$$Variable/$ENV{$Variable}/ ;
				}
				last;
			}
			close ONCONFIG ;
		}
	}
}

# simply tail -f log file and exit
if (defined($TailF)) {
	$Command=sprintf "tail -f %s",$MsgPathFile ;
	system($Command);
	exit(0);
}

if (defined($SilenceTime)) {
	$TrapSilence=1 ;
}

if ( defined($Stats) ) {
	$SinceBeginning=1;
	$DoPrint=0;
}
	
if ( defined($PurgeBefore) ) {
	$PurgeBeforeTSI=parsedate($PurgeBefore,UK => $UKDateStyle);
	$PurgeBeforeString=format_TIS($PurgeBeforeTSI,"yyyy-mm-dd H:M:S") ;
	$PurgeFile=sprintf "%s.%s",$MsgPathFile,substr($PurgeBeforeString,0,10);
	open PURGEFILE,">$PurgeFile" or die "Cannot open file " . $PurgeFile ;
	$NewFile=sprintf "%s.new",$MsgPathFile;
	open NEWFILE,">$NewFile" or die "Cannot open file " . $NewFile ;
	$DoPrint=0;
	$NewfileCount=0;
}
	
# define standard search expressions
# Expression tracking errors
$CriticalExpr="Fatal error\|Assert Failed:\|is Full\|are Full\|\\s+asfcode\\s+=\\s+";

$ErrorsExpr="\\s+err\\s+=\\s+\(\\-?\\d+\):\\s+oserr\\s+=\\s+\(\\-?\\d+\):\\s+errstr\\s+=\\s+\(.*\)\|Error\\s+\\-\\d+\|errno[\\s=]\|Failed\|Size of.*> \\d+\|Assert Warning" ;

$BounceExpr="IBM Informix Dynamic Server Stopped\|IBM Informix Dynamic Server Started" ;

$CheckpointExpr = "Checkpoint\|loguniq.*logpos.*timestamp\|Maximum Server Connections";
$FullLineEssentialRegExp="Checkpoint\|loguniq.*logpos.*timestamp\|-95[126]:\|Password\|password\|Maximum Server\|Logical Log\.\*Complete\|Logical Log\.\*Started" ;

if ( defined($LogicalLogs) ) {
	$LogicalLogsExpr="Logical\\s+Log\\s+\\d+\\s+Complete,\\s+timestamp:" ;
	$LogicalLogsExpr="\\s\\sLogical\\s+Log\\s+\\d+";
}

if ( defined($BackupInfo) ) {
	$BackupExpr="Level\\s+\\d\\s+Archive started on|Archive on .* Completed";
	$TrapBackup = 1 ;
}

if (defined($TrapCDR)) {
	$CDRExpr="CDR ";
}
if(defined($ShowEssentialInfo) && defined($ShowExhaustiveInfo)) {
	# Exhaustive cancels essential if set previously or by default
	$ShowEssentialInfo=0;
}

if (defined($RegExp) ) {
	if ( $RegExp =~ /^@(\w+)/ ) {
		# expression starting with '@' means custom expression found in $IFMXETCDIR/expname.expr
		# go read the custom expression in $IFMXETCDIR
		$CustomExpFile=sprintf "%s/%s.expr",$ENV{"IFMXETCDIR"},$1;
		$RegExp = GetCustomExp($CustomExpFile) ;
	}
	# check if regexp starts with a '^', which applies to message body and not to full line
	$FullLineRegExp=$RegExp;
	$FullLineRegExp =~ s/\^//;
}

if (defined($ICRegExp) ) { 
	if ( $ICRegExp =~ /^@(\w+)/ ) {
		$CustomExpFile=sprintf "%s/%s.expr",$ENV{"IFMXETCDIR"},$1;
		$ICRegExp = GetCustomExp($CustomExpFile) ;
	}
	$FullLineICRegExp=$ICRegExp;
	$FullLineICRegExp =~ s/\^//;
}

if (defined($RefineExp) ) { 
	if ($RefineExp =~ /^@(\w+)/ ) {
		$CustomExpFile=sprintf "%s/%s.expr",$ENV{"IFMXETCDIR"},$1;
		$RefineExp = GetCustomExp($CustomExpFile) ;
	}
	$FullLineRefineExp=$RefineExp;
	$FullLineRefineExp =~ s/\^//;
}

if (defined($ICRefineExp) ) { 
	if ( $ICRefineExp =~ /^@(\w+)/ ) {
		$CustomExpFile=sprintf "%s/%s.expr",$ENV{"IFMXETCDIR"},$1;
		$ICRefineExp = GetCustomExp($CustomExpFile) ;
	}
	$FullLineICRefineExp=$ICRefineExp;
	$FullLineICRefineExp =~ s/\^//;
}

if (defined($ExcludeExp) ) {
	if ( $ExcludeExp =~ /^@(\w+)/ ) {
		$CustomExpFile=sprintf "%s/%s.expr",$ENV{"IFMXETCDIR"},$1;
		$ExcludeExp = GetCustomExp($CustomExpFile) ;
	}
	$FullLineExcludeExp=$ExcludeExp;
	$FullLineExcludeExp =~ s/\^//;
}

if (defined($ICExcludeExp) ) {
	if ( $ICExcludeExp =~ /^@(\w+)/ ) {
		$CustomExpFile=sprintf "%s/%s.expr",$ENV{"IFMXETCDIR"},$1;
		$ICExcludeExp = GetCustomExp($CustomExpFile) ;
	}
	$FullLineICExcludeExp=$ICExcludeExp;
	$FullLineICExcludeExp =~ s/\^//;
}

if (defined($OrExp) ) { 
	if ( $OrExp =~ /^@(\w+)/ ) {
		$CustomExpFile=sprintf "%s/%s.expr",$ENV{"IFMXETCDIR"},$1;
		$OrExp = GetCustomExp($CustomExpFile) ;
	}
	$FullLineOrExp=$OrExp;
	$FullLineOrExp =~ s/\^//;
}

if (defined($ICOrExp) ) { 
	if ( $ICOrExp =~ /^@(\w+)/ ) {
		$CustomExpFile=sprintf "%s/%s.expr",$ENV{"IFMXETCDIR"},$1;
		$ICOrExp = GetCustomExp($CustomExpFile) ;
	}
	$FullLineICOrExp=$ICOrExp;
	$FullLineICOrExp =~ s/\^//;
}

if (defined($SinceBeginning) ) {
	# read since the beginning of the file
	$Before="now";
}

# if no timestamp provided, display start at $TodayStartsAt today, or yesterday if > 18:00
if ( !defined( $AtTime) && !defined($BetweenTime) && !defined($AroundTime) && !defined($Before) && !defined( $After) && !defined($Until ) ) {
	if (!defined($PurgeBefore)) {
		if ($TodayStartsAt gt "17:59:59") {
			$TodayS=parsedate("yesterday",UK => $UKDateStyle);
			$Today=format_TIS($TodayS,"dd/mm/yyyy");
		} else {
			$TodayS=parsedate("today",UK => $UKDateStyle) ;
			$Today=format_TIS($TodayS,"dd/mm/yyyy");
		}
		chomp($Today) ;
		$After=sprintf "%s %s",$Today,$TodayStartsAt ;
		$AfterTS=sprintf "%d",parsedate($After,UK => $UKDateStyle) ;
		$AfterString=format_TIS($AfterTS,"yyyy-mm-dd H:M:S") ;
	}
} else {
	( $BeforeTS,$BeforeString,$AfterTS,$AfterString) = 
	DetermineTimeCoverage ( $AtTime, $BetweenTime , $AroundTime, $Before, $After,$Until,$During,$UKDateStyle ) ;
}

if ( !defined($StartFromLastMode) ) {
	$Header = sprintf "| ifmx_logparse.pl: displaying Informix Log File %s |",$MsgPathFile ;
	$Frame = sprintf "+%s+","-" x ( length($Header) -2 ) ;
	printf STDOUT "%s\n",$Frame ;
	printf STDOUT "%s\n",$Header ;
	printf STDOUT "| INFORMIXSERVER=%s,ONCONFIG=%s, INFORMIXDIR=%s\n",$ENV{"INFORMIXSERVER"},$ENV{"ONCONFIG"},$ENV{"INFORMIXDIR"} ;
	open STATUS,"onstat -|" ;
	if ( $? == 0 ) {
		while (<STATUS>) {
			next if ( /^$/ ) ;
			printf "| %s",$_ ;
		}
	}
	if ( defined ( $AfterString) ) {
		printf STDOUT "| Starting at %s ", $AfterString ;
	}

	if ( defined ( $BeforeString) ) {
		printf STDOUT " Until %s ", $BeforeString ;
	}

	if ( defined ( $BeforeString) || defined ( $AfterString) ) {
		printf STDOUT "\n" ;
	}
} else {
	$ReadfromLineFile = sprintf "%s/TivoliLastLine.%s",$ENV{"IFMXETCDIR"},$ENV{"INFORMIXSERVER"} ;
	if ( !(-w $ReadfromLineFile) ) {
		$cmd = sprintf "echo 0 > %s",$ReadfromLineFile;
		$status=system($cmd) ;
	}
	open LASTLINEREAD,$ReadfromLineFile or die "Cannot open TIVOLI FILE" ;
	@LastLineRead = <LASTLINEREAD> ;
	if ( $#LastLineRead > 0 || $LastLineRead[0] !~ /^\d+$/ ) {
		die "TIVOLI FILE corrupted" ;
	} else {
		$ReadFromLine = $LastLineRead[0] + 1 ;
	}
}

printf "%s\n",$Frame ;
$MaxLogFillTime=0;
$MinLogFillTime=999999999999999999999999999999999;

# Any event type can be catched ( DR:, CDR: SCHAPI: ) just state DR and the right expression is built
if (defined($TrapEvents)) {
	$TrapEventsExpr = sprintf "%s[:\s]",uc($TrapEvents);
	$TrapEvents=1;
}
# Count number of traps for this parse
$TrapSum = $TrapErrors + $TrapCheckpoints + $TrapRessourceAlloc + $TrapParamEdit + $TrapEvents + $TrapPerfAdvisory + $LogicalLogs +$TrapBackup + $TrapWarnings + $TrapLongTX + $TrapCritical + $TrapBounces;
$TrapSum = $TrapErrors + $TrapCheckpoints + $TrapRessourceAlloc + $TrapParamEdit + $TrapEvents + $TrapPerfAdvisory + $LogicalLogs +$TrapBackup + $TrapWarnings + $TrapLongTX + $TrapCritical + $TrapBounces + $TrapCDR;

if ($DisplayCommand =~ /stdout/ || !defined($DisplayCommand)) {
	*OUTPUT = *STDOUT ;
} elsif ( $DisplayCommand =~ /cat/ && $^O eq "MSWin32") {
	*OUTPUT = *STDOUT ;
	open OUTPUT;
} elsif ( $DisplayCommand !~ />+\s*.*/ && $DisplayCommand !~ /^vi|emacs|^ex/ ) {
	open OUTPUT,"| $DisplayCommand" or die "Cannot open pipe " . $DisplayCommand ;
	$out_handle= select OUTPUT;
} elsif ($DisplayCommand !~ /^vi|emacs|^ex/) {
	open OUTPUT, $DisplayCommand or die "Cannot open ouput " . $DisplayCommand ;
} elsif ($DisplayCommand =~ /^vi|emacs|^ex/) {
	$OutFile=sprintf "/tmp/%s_extract.log",$INFORMIXSERVER;
	open OUTPUT,">$OutFile" or die "Cannot open file " . $OutFile ;
	$DisplayCommand = sprintf "%s %s",$DisplayCommand,$OutFile ;
	$EditFile=1;
} else {
	die "Command not allowed " . $DisplayCommand ;
	exit(1);
}

if ( -f $MsgPathFile ) {
	open MSGPATH,$MsgPathFile or die "Cannot open ". $MsgPathFile ." file, exiting" ;
	read_msgpath () ;
} elsif ( defined ($MsgPathDir) && -d $MsgPathDir) {
	opendir (MSGPATHDIR,$MsgPathDir) or die "Cannot open MsgPath Directory " . $MsgPathDir ;
	my @FilesList0 = grep ! /^\./,readdir MSGPATHDIR ;
	my @FilesList = sort {(stat $a)[10] <=> (stat $b)[10]} @FilesList0 ;
	$fln=0;
	while (defined($FilesList[$fln])) {
		if ( defined ($FileMatches) && $FilesList[$fln] !~ /$FileMatches/ ) {
			$fln++;
			next ;
		}
		$MsgPathFile=sprintf "%s/%s",$MsgPathDir,$FilesList[$fln];
		if ( -r $MsgPathFile ) {
			open MSGPATH,$MsgPathFile or die "Cannot open ". $MsgPathFile ." file, exiting" ;
			printf "=> parsing file %s\n",$FilesList[$fln];	
			read_msgpath () ;
		}
		$fln++;
	}
}
		
if ( defined($LogicalLogs) ) {
	printf OUTPUT "Logical Logs min fill time = %s, avg fill time = %s, max fill time = %s\n",
	CalcInterval(0,$MinLogFillTime),CalcInterval(0,$CumulatedLogFillTime/$LogicalLogsCount),CalcInterval(0,$MaxLogFillTime);
}

if ( defined($Stats) ) {
	$FileSize=-s $MsgPathFile ;
	printf "File size             : %s megabytes\n",Separate1000($FileSize/(1024*1024)) ;
	printf "Total number of lines : %s lines\n",Separate1000($.);
	printf "Start date            : %s\n",$FirstDay ;
	$TSI=parsedate($TSS) ;
	printf "Period covered        : %s\n",CalcInterval($FirstDayI,$TSI) ;
}

if ( defined($StartFromLastMode) ) {
	$LastLineRead = $. ;
	open LASTLINEREAD,">$ReadfromLineFile" or die "Cannot open TIVOLI FILE" ;
	printf LASTLINEREAD "%d\n",$LastLineRead ;
	close LASTLINEREAD ;
}

if (defined($EditFile)) {
	system($DisplayCommand);
}
} # end sub ifmx_logparse

END {
	if (defined $out_handle) {
		select $out_handle;
		close OUTPUT;
	}
}

sub read_msgpath {
READMSGPATH: while( <MSGPATH> ) {
	#$DoPrint=0;
	$Continue="";
	if( defined($DoContinue) ) {
		$DoContinue=0;
		$DoPrint=0;
	}
	next READMSGPATH if (/^\s+$/ ) ;
	next READMSGPATH if (/^#/ ) ;
	next READMSGPATH if (defined ($StartFromLastMode) && $. < $ReadFromLine ) ;

	# New day detected
	if ( /^\w{3}\s+\w{3}\s+\d{1,2}\s+\d{2}:\d{2}:\d{2}\s+\d{4}/ && ($NewdayStartI = parsedate($_)) ) { 
		if (!defined( $Newday) ) {
			$FirstDayI=$NewdayStartI;
			$FirstDay=format_TIS($FirstDayI,"yyyy-mm-dd") ;
		}
		$Newday=format_TIS($NewdayStartI,"yyyy-mm-dd") ;
		if ( defined($PurgeBefore)) {
			$NewDayLine=$_;
			$TSS=format_TIS($NewdayStartI,"yyyy-mm-dd H:M:S");
		}
		next READMSGPATH if ( /^\w{3}\s+\w{3}\s+\d{1,2}\s+\d{2}:\d{2}:\d{2}\s+\d{4}$/ && !defined($PurgeBefore)) ;
		
		#printf "%d %s\n",$NewdayStartI,$Newday;
	}
	if ( defined($Newday) && /^(\d{2}:\d{2}:\d{2})\s+(.*)/ ) {
		$TSS=sprintf "%s %s",$Newday,$1 ;
		# $TSI=parsedate($TSS) ;
		$LineMessage=$2 ;
		#$Continue="";
		if( defined($DoContinue) ) {
			$DoContinue=0;
			$DoPrint=0;
		}
	} elsif (/(\d{2})\/(\d{2})\/(\d{2})\s+(\d{2}:\d{2}:\d{2})\s+(.*)/ ) {
		# this is a timestamp from MSG_DATE
		#$TSI=parsedate($1);
		$TSS=sprintf "20%s-%s-%s %s",$3,$1,$2,$4 ;
		$LineMessage=$5;
	} elsif ( /^\w{3}\s+\w{3}\s+\d{1,2}\s+\d{2}:\d{2}:\d{2}\s+\d{4}/ && ($NewdayStartI = parsedate($_)) ) { 
		# New day detected
		$Newday=format_TIS($NewdayStartI,"yyyy-mm-dd") ;
		next READMSGPATH if ( /^\w{3}\s+\w{3}\s+\d{1,2}\s+\d{2}:\d{2}:\d{2}\s+\d{4}$/ && !defined($PurgeBefore)) ;
		#printf "%d %s\n",$NewdayStartI,$Newday;
	} elsif (!/^(\d{2}:\d{2}:\d{2})\s+(.*)/ ) {
		# the former line has been printed, this line has no date and continues the former line
		# keep the line contents
		$LineMessage=$_ ;
		if ( $LineMessage =~ /^\s*(.*)\n/ ) {
			$LineMessage=$1;
		}
		if ( $DoPrint ) {
			$DoContinue=1;
			$Continue="...";
		} 
	}
	# next READMSGPATH if ( !defined($TSS) ) ;
	if ( defined($PurgeBefore)) {
		if ($TSS lt $PurgeBeforeString || !defined($TSS)) {
			printf PURGEFILE "%s",$_ ;
		} else {
			if ($NewfileCount > 0 ) {
				printf NEWFILE "%s",$_ ;
			} else {
				print NEWFILE $NewdayLine ;
				printf NEWFILE "%s",$_ ;
				$NewfileCount++;
			}
		}
		next READMSGPATH ;
	}
	next READMSGPATH if ( defined($BeforeString) && $TSS gt $BeforeString ) ;
	next READMSGPATH if ( defined($AfterString) && $TSS lt $AfterString ) ;
	next READMSGPATH if ( defined($ShowEssentialInfo) &&  $LineMessage =~ /$FullLineEssentialRegExp/i && $DoContinue == 0 ) ;
	next READMSGPATH if ( defined($RegExp) && $_ !~ /$FullLineRegExp/ && $DoContinue == 0 ) ;
	next READMSGPATH if ( defined($ICRegExp) && $_ !~ /$FullLineICRegExp/i && $DoContinue == 0 ) ;
	next READMSGPATH if ( defined($RefineExp) && $_ !~ /$FullLineRefineExp/ && $DoContinue == 0 ) ;
	next READMSGPATH if ( defined($ICRefineExp) && $_ !~ /$FullLineICRefineExp/i && $DoContinue == 0 ) ;
	next READMSGPATH if ( defined($ExcludeExp) && $_ =~ /$FullLineExcludeExp/ ) ;
	next READMSGPATH if ( defined($ICExcludeExp) && $_ =~ /$FullLineICExcludeExp/i ) ;
	# or a bit complex and slow for now...
	#next READMSGPATH if ( defined($OrExp) && $_ !~ /$FullLineOrExp/ ) ;
	#next READMSGPATH if ( defined($ICOrExp) && $_ !~ /$FullLineICOrExp/ ) ;
	if (defined($PurgeBeforeString) ) { 
		if ($TSS lt $PurgeBeforeString || !defined($TSS)) {
			printf PURGEFILE "%s",$_ ;
		} else {
			if ($NewfileCount > 0 ) {
				printf NEWFILE "%s",$_ ;
				$NewfileCount++;
			} else {
				print NEWFILE $NewdayLine ;
				printf NEWFILE "%s",$_ ;
				$NewfileCount++;
			}
		}
		next READMSGPATH ;
	}
	if ( $DoContinue == 0 ) {
		$DoPrint=0;
	}
	if (defined($TrapSilence)) {
		$TimeStamp=parsedate($TSS) ;
		if (defined($PrevTimeStamp) && ($TimeStamp-$PrevTimeStamp > $SilenceTime) ) {
			printf OUTPUT "%s: >>>>>> NO IFMX ACTIVITY between %s and %s (%s)\n",$TSS,format_TIS($PrevTimeStamp,"yyyy-mm-dd H:M:S"),$TSS,
			CalcInterval($PrevTimeStamp,$TimeStamp) ;
			printf OUTPUT "%s",$FormerLine ;
			printf OUTPUT "%s",$_ ;
		}
		$PrevTimeStamp=parsedate($TSS) ;
		$FormerLine=$_ ;
		#$TheTS=format_TIS($Time_Stamp,"dd/mm/yyyy H:M:S") ;
		$a=1;
		next READMSGPATH;
	}
	if ( defined($LogicalLogs) && /\s+Logical Log\s+(\d+)\s+Complete/) {
		$LogicalLogNumber=$1;
		$ThisLogLogTSI=parsedate($TSS);
		$LogicalLogsCount++;
		if ( defined($FormerLogLogTSI) ) {
			printf OUTPUT "%s\tLogical Log # %d\t100%% full in\t%s\t%d\n",$TSS,$LogicalLogNumber,CalcInterval($FormerLogLogTSI,$TSS),CalcInterval($FormerLogLogTSI,$TSS,"seconds");
			$LogLogInterval=$ThisLogLogTSI - $FormerLogLogTSI;
			if ( $LogLogInterval > $MaxLogFillTime ) {
				$MaxLogFillTime = $LogLogInterval ;
			}
			if ( $LogLogInterval < $MinLogFillTime ) {
				$MinLogFillTime = $LogLogInterval ;
			}
			$CumulatedLogFillTime += $LogLogInterval;
		}
		$FormerLogLogTSI=$ThisLogLogTSI;
		$DoPrint++ ;
		next READMSGPATH ;
	}

	if ( defined($TrapErrors) ) {
		# Also exclude password errors !!!
		if ( $LineMessage =~ /$ErrorsExpr/ && $LineMessage !~ /password/i ) {
			# ($class,$errno,$oserr,$errstr) = ($1,$2,$3,$4) ;
			if ( $LineMessage !~ /or informix can connect/ && $LineMessage !~ /are allowed in quiescent mode/ && $LineMessage !~ /Incorrect password/ ) {
				$DoPrint++;
			}
			if ( $TrapSum == 1 ) {
				printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
				$Continue=0;
				$DoPrint=0;
				next READMSGPATH ;
			}
		}
	}

	if ( defined($TrapCritical) ) {
		if ($LineMessage =~ /$CriticalExpr/ ) {
			if ( $TrapSum == 1 ) {
				printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
				if ( $LineMessage =~ /assert failed/i ) {
					# read the AF sequence stopping by "See Also:"
					$InAssertFailed=1;
				}
			}
		} elsif ($InAssertFailed == 1 && $LineMessage !~ /See Also:/) {
			if ( $TrapSum == 1 ) {
				printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
				$Continue=0;
				$DoPrint=0;
				next READMSGPATH ;
			}
		} elsif ( $InAssertFailed == 1 && $LineMessage =~ /See Also:/ ) {
			printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
			$InAssertFailed=0;
		}
	}

	if ( defined ($TrapEvents) ) {
		if ( $LineMessage =~ /^$TrapEventsExpr/ ) {
			$DoPrint++;
			if ( $TrapSum == 1 ) {
				printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
				$Continue=0;
				$DoPrint=0;
				next READMSGPATH ;
			}
		}
	}
	
	if ( defined($TrapBounces) ) {
		if ( $LineMessage =~ /$BounceExpr/)  {
			$DoPrint++;
			if ( $TrapSum == 1 ) {
				printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
				$Continue=0;
				$DoPrint=0;
				next READMSGPATH ;
			}
		}
	}
	if ( defined($TrapRessourceAlloc) ) {
		if ( $LineMessage =~ /Maximum\s+(.*)\s+(\d+)/)  {
			my $Ressource=$1;
			my $Value=$2;
			if ( $Value > $Value{$Ressource} ) {
				$DoPrint++;
				if ( $TrapSum == 1 ) {
					printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
					$Continue=0;
					$DoPrint=0;
					next READMSGPATH ;
				}
			}
			$Value{$Ressource} = $Value ;
		} elsif ($LineMessage =~ /Memory sizes:|\Dynamically allocated/ ) {
			$DoPrint++;
			if ( $TrapSum == 1 ) {
				printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
				$Continue=0;
				$DoPrint=0;
				next READMSGPATH ;
			}
		}
	}

	if ( defined($TrapParamEdit) ) {
		if ( $LineMessage =~ /Onconfig parameter \w+ modified from/ ) {
			$DoPrint++;
			if ( $TrapSum == 1 ) {
				printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
				if ( $LineMessage =~ /Onconfig parameter.*modified from.*\sto\s+\w+/ ) {
					$Continue=0;
					$DoPrint=0;
					next READMSGPATH ;
				} else {
					$LineMessage=<MSGPATH>;
					chomp ($LineMessage);
					printf OUTPUT "%s %3s %s\n",$TSS,"...",$LineMessage;
					if ( $LineMessage =~ /\sto\s*$/) {
						$LineMessage=<MSGPATH>;
						chomp ($LineMessage);
						printf OUTPUT "%s %3s %s\n",$TSS,"...",$LineMessage;
					}
					next READMSGPATH ;
				}
			}
		}
	}
	if (defined ($TrapCheckpoints) && $LineMessage =~ /$CheckpointExpr/ ) {
		$CkptTime=$1;
		$CkptNumber++;
		$MaxCkpt=$CkptTime;
		$Interval=$avoir;
		$DoPrint++;
		if ( $TrapSum == 1 ) {
			printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
			$Continue=0;
			$DoPrint=0;
			next READMSGPATH ;
		}
	}
	if (defined($TrapPerfAdvisory) && $LineMessage =~ /Performance Advisory:/ ) {
		$DoPrint++;
		if ( $TrapSum == 1 ) {
			printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
			$Continue=0;
			$DoPrint=0;
			next READMSGPATH ;
		}
	}

	if ( defined ($TrapCDR) ) {
		if ( $LineMessage =~ /^$CDRExpr/ ) {
			$DoPrint++;
			if ( $TrapSum == 1 ) {
				printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
				$Continue=0;
				$DoPrint=0;
				next READMSGPATH ;
			}
		}
	}

	if (defined($TrapLongTX) && $LineMessage =~ /^Aborting Long Transaction/ ) {
		$DoPrint++;
		if ( $TrapSum == 1 ) {
			printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
			$Continue=0;
			$DoPrint=0;
			next READMSGPATH ;
		}
	}

	if (defined($BackupExpr) && $LineMessage =~ /^$BackupExpr/ ) {
		$DoPrint++;
		if ( $TrapSum == 1 ) {
			printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
			$Continue=0;
			$DoPrint=0;
			next READMSGPATH ;
		}
	}
	if ( defined($OrExp) && $LineMessage =~ /$OrExp/ ) {
		$DoPrint++;
	}

	if ( defined($ICOrExp) && $LineMessage =~ /$ICOrExp/i ) {
		$DoPrint++;
	}

	# Test: if no filter set, we must print
	if ( $TrapSum == 0 && !defined ($Stats)) {
		$DoPrint=1;
	}
	if ( $DoPrint > 0 ) {
		printf OUTPUT "%s %3s %s\n",$TSS,$Continue,$LineMessage;
		$Continue=0;
		$DoPrint=0;
	}
} # end READMSGPAT
printf "\n" ;

} # end sub read_msgpathfile

sub GetCustomExp {
	($CustomFile) = @_ ;
	open CUSTOMEXP,"$CustomFile" or die "Custom regular expression does not exist in " . $ENV{"IFMXETCDIR"} ;
	$CustomRegExp=<CUSTOMEXP>;
	chop($CustomRegExp) ;
	return $CustomRegExp ;
} # end GetCustomExp


#=head1 NAME
#
#ifmx_logparse.pl - Log parser for IBM Informix Dynamic Server
#
#=head1 SYNOPSIS
#
#B<ifmx_logparse.pl>
#[ -help ]
#[ -logfile <IDS log file fullpath> ]
#[ -backup ]
#[ -errors ]
#[ -ressourcealloc ]
#[ -checkpoint ]
#[ -logicallogs ]
#[ -modifparam ]
#[ -cdr ]
#[ -tailf <infile> ]
#[ -before <dd/mm/aaaa HH:MM:SS> ]
#[ -after <dd/mm/aaaa HH:MM:SS> ]
#[ -between <dd/mm/aaaa HH:MM:SS-dd/mm/aaaa HH:MM:SS> ]
#[ -around <dd/mm/aaaa HH:MM:SS~nH> ]
#[ -expression <regular expression> ]
#[ -icexpression <regular expression> ]
#[ -refine <regular expression> ]
#[ -exclude <regular expression> ]
#
#=head1 DISCLAIMER
#
#This parser should work from IDS version 4.10 to current version
#
#=head1 DESCRIPTION
#
#This script is a substitute to onstat -m command, and includes a number of fast path
#message retrieve options. Its timestamp handling functionnality allows the user to display
#log messages in the timeline, with distinct ways to access to timestamped events.
#
#It is possible to combine event type filters ( backup info, errors, ressource allocation info etc...) 
#with timestamp filters. In a more generic way, it is possible to use perl like regular expressions to filter
#any message, as well as to combine filter and exclusions.
#
#If no Informix Dynamic Server logfile is specified, the default used file is the value of the MSGPATH parameter located in
#the current $INFORMIXDIR/etc/$ONCONFIG file.
#
#If not timestamp is provided, the display will start at today at 00:00:00.
# 
#
#=head2 Flags
#
#-help Displays this manual page.
#
#-after <timestamp>
#   events with a timestamp >= this value will be displayed
#	timestamp can be:
#
#=over 7
#
#=item o
#	a timestamp of the form "dd/mm/yyyy hh:mm:ss"
#
#=item o
#	a timestamp of the form "dd/mm/yyyy hh:mm"
#
#=item o
#	a timestamp of the form "dd/mm/yyyy hh"
#
#=item o
#	a timestamp of the form "hh:mm:ss"
#=item o
#	a timestamp of the form "hh:mm"
#
#=item o
#	today
#
#=item o
#	now
#
#=back
#
#-before <timestamp>
#   events with a timestamp <= this value will be displayed
#	timestamp can have the same format as the -after option
#
#-between <timestamp1-timestamp2>
#	both timestamps can have the same format as for -after and -before options, both separated by a - (dash) sign
#=cut
