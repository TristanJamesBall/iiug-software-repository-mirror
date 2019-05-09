#!/usr/bin/perl
# Description  :  this package contains IDS connection functions
# author: eric.vercelletto@begooden-it.com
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
$ID="\$Id: \$";
BEGIN {
	$PublicLib=$ENV{"PUBLICIFMXLIB"};
	if ( length($PublicLib) == 0 ) {
		$PublicLib="/home/informix/ifxtools/incl";
	}
	eval "use lib \"$PublicLib\"";
	die "$@\n" if ($@);
} # End BEGIN
use Time::ParseDate;
use Sys::Hostname;
use File::Basename;
use PublicIfmx::Generic;

require Exporter;

our @ISA		= qw(Exporter);
our @EXPORT		= qw(
				ReadInstanceFile						
				ReadProductFile
				SetCleanPathFromIfmx
				ReadOnconfigFile
				GetOnconfigValue
				build_target_ixbar
				run_onstat
				check_ids_state
				SetEnvForInstance
				GetIfmxVersion
					);
our $VERSION	= 1.0;


##################################################################################################################
# this sub is a generic sub that reads the IFMXSERVERS FILE
# parameter: reference dir where the file is sitting
# arguments: the reference to the hash containing the structured file informationo
#            plus reference to the ordinal array pointing to the hash ( to select by displayed number )
sub ReadInstanceFile {
my ( $ReferenceDir,$display_all_env,$CheckData ) =   (@_) ;

if ( length($CheckData) == 0 ) {
	undef ($CheckData) ;
}
$server_list= $ReferenceDir."/IFMXSERVERS.lst";
if ( -f $server_list ) {
	open (SERVERLIST,$server_list) ||
		die "cant open server list file: $! ";
} else {
	printf("%s file doesnt exist, exiting\n",$server_list);
	exit (-1);
}
# take hostname and delete domain name ( machine.domain )
$HOSTNAME=`hostname` ;
if ( $HOSTNAME =~ /([\w\-]+)[\.\s]?\w*/ ) {
	$thismachine=$1;
}
# feeding the SERVERS HASH 
%ServerLine = () ;
$nb_errors=0;
READSRVRLIST:while (<SERVERLIST>) {
	next READSRVRLIST if ( /^# |^$/ ) ;
	# Line Format
	# srv id , hostname,INFORMIXSERVER,ONCONFIG,Informixserveralias,CLASS,Server Description,host volume group,chunk base locatin
	if ( defined($CheckData) && /^#R/ ) {
		$required_fields=(s/\t/\t/g)+1 ;
		printf "%s",substr($_,3) ;
		next READSRVRLIST;
	}
	if ( /^#/ ) {
		next READSRVRLIST;
	}
	# trim right spaces
	s/\s+\t/\t/g ;
	s/\s+$//g ;
	@ServerConfLine=split(/\t/,$_) ;
	if ( defined($CheckData ) ) {
		$nbfields=$#ServerConfLine+1;
		#$nbfields=(s/[\t\n]/\|/g) ;
		if ( $nbfields != $required_fields ) {
			printf "\n!! instance line not correctly formatted (%d fields instead of %d expected)\n%s\n\n",$nbfields,$required_fields,$_ ;
			$nb_errors++ ;
			next READSRVRLIST;
		} else {
			$nbfields=(s/\|/\t/g) ;
			if ( /^([\w\-]+)\s*\t([\w\-]+)\s*\t(\w+)\s*\t([\w\.]+)\s*\t([\w\/\.\-]+)\s*\t(\w+)\s*\t([\w \*\-]+)\s+([\w\.]+)\s*\t([\w\/\.\-]+)\s*\t([\w\/\.\-]+)/ ) {
				printf "OK: %s\n",$_ ;
			} else {
				$nbfields=(s/[\t\n]/\|/g) ;
				printf "\n!! instance line not correctly formatted (not matching expected format)\n%s\n\n",$_ ;
				$nb_errors++ ;
			}
			next READSRVRLIST;
		}
	}
	if ( /^([\w\-]+)\s*\t([\w\-]+)\s*\t(\w+)\s*\t([\w\.]+)\s*\t([\w\/\.\-]+)\s*\t(\w+)\s*\t([\w \*\-]+)\s+([\w\.]+)\s*\t([\w\/\.\-]+)\s*\t([\w\/\.\-]+)/ ) {
		$Key=uc($ServerConfLine[0]);
		( $ServerLine{$Key}->{HOSTNAME},
		$ServerLine{$Key}->{INFORMIXSERVER},
		$ServerLine{$Key}->{ONCONFIG},
		$ServerLine{$Key}->{SERVERALIAS},
		$ServerLine{$Key}->{CLASS},
		$ServerLine{$Key}->{DESCRIPTION},
		$ServerLine{$Key}->{PRODUCTKEY},
		$ServerLine{$Key}->{VOLUMEGROUP},
		$ServerLine{$Key}->{CHUNKSLOCATION}) = ( @ServerConfLine[1..9] ) ;
		if (defined($ServerConfLine[10]) && $ServerConfLine[10] =~ /\w+/ ) {
			$ServerLine{$Key}->{CXMNGR_CMD} = $ServerConfLine[10];
		}
		$ServerLine{$Key}->{ORDER} = $. ;
		if ( $ServerLine{$Key}->{SERVERALIAS} =~ /^\s*$/ ) {
			$ServerLine{$Key}->{SERVERALIAS} = $ServerLine{$Key}->{INFORMIXSERVER} ;
			$ServerLine{$Key}->{SERVERALIAS} =~ s/_shm/_tcp/ ;
		}
		# check if server is visible
		if ( $ServerLine{$Key}->{HOSTNAME} eq $thismachine || $display_all_env == 1 || $Check == 1 ) {
			$ServerLine{$Key}->{DISPLAY} = 1;
			push @InstanceLine,$Key ;
		} elsif ($ServerLine{$Key}->{VISIBLEON} =~ $thismachine) {
			$ServerLine{$Key}->{DISPLAY} = 1;
			push @InstanceLine,$Key ;
		} else { 
			$ServerLine{$Key}->{DISPLAY} = 0;
		}
	} 
}

return (\%ServerLine,\@InstanceLine,$nb_errors) ;
} # end sub ReadInstanceFile {


##################################################################################################################
# this sub is a generic sub that reads the IFMXPRODUCTS FILE
# parameter: reference dir where the file is sitting
# arguments: the reference to the hash containing the structured file informationo
sub ReadProductFile {
( $ReferenceDir,$CheckData )  = @_ ;
$prod_list= $ReferenceDir."/IFMXPRODUCTS.lst";
if ( -f $prod_list ) {
	open (PRODLIST,$prod_list) || die "cant open tool list file: $! ";
}
else {
	printf("%s file doesnt exist, exiting\n",$prod_list);
	exit (-1);
}
if ( length($CheckData) == 0 ) {
	undef ( $CheckData) ;
}
# feeding the PRODUCTS array
$prodlnum=0;
$nb_errors=0;
READPROD: while (<PRODLIST>) {
	# Line Format
        # PRODUCT KEY	HOSTNAME      	TOOL/ENGINE	PRODUCT DESCRIPTION         	$INFORMIXDIR                         	$I4GLDIR                        INFORMIXSQLHOSTS
	if ( defined($CheckData) && /^#R/ ) {
		$required_fields=(s/\t/\t/g)+1 ;
		printf "%s",substr($_,3) ;
		next READPROD;
	}
	if ( /^#/ ) {
		next READPROD;
	}
	if ( defined($CheckData ) ) {
		# put | char to understand delimiters
		$nbfields=(s/[\t\n]/\|/g) ;
		if ( $nbfields != $required_fields ) {
				printf "\n!! Product line not correctly formatted (%d fields instead of %d expected)\n%s\n\n",$nbfields,$required_fields,$_ ;
				$nb_errors++ ;
				next READPROD ;
		} else {
			$nbfields=(s/\|/\t/g) ;
			if ( /^(\w+)\s*\t([\w\-]+)\s*\t(\w+)\s*\t([\w\/\.\- ]+)\t(\/[\w\/\.\-]+)\s*\t(\/[\/\w\.\-]*)\s*\t(.*)/) {
				printf "OK: %s\n",$_ ;
			} else {
				$nbfields=(s/[\t\n]/\|/g) ;
				printf "\n!! Product line not correctly formatted (not matching expected format)\n%s\n\n",$_ ;
				$nb_errors++ ;
			}
			next READPROD ;
		}
	}
	# if ( /^(\w+)\s*\t([\w\-]+)\s*\t(\w+)\s*\t([\w\/\.\- ]+)\t(\/[\w\/\.\-]+)\s*\t(\/[\/\w\.\-]*)\s*\t(.*)/) {
		s/\s+\t/\t/g ;
		s/\s+$//g ;
		@ProductConfLine=split(/\t/,$_) ;
		$display_this_env=0;
		$Key=sprintf "%s:%s",$ProductConfLine[0],$ProductConfLine[1];
		( $ProductLine{$Key}->{PRDKEY},
		$ProductLine{$Key}->{HOSTNAME},
		$ProductLine{$Key}->{TYPE},
		$ProductLine{$Key}->{DESCRIPTION},
		$ProductLine{$Key}->{INFORMIXDIR},
		$ProductLine{$Key}->{I4GLDIR},
		$ProductLine{$Key}->{INFORMIXSQLHOSTS} ) = ( @ProductConfLine[0..6] ) ;
		if ( $ProductLine{$Key}->{INFORMIXSQLHOSTS} =~ /default|^\s*$/i ) {
			$ProductLine{$Key}->{INFORMIXSQLHOSTS}= sprintf "%s/etc/sqlhosts",$ProductLine{$Key}->{INFORMIXDIR} ;
		}
		# build array of products for this host
		my $host=$ProductLine{$Key}->{HOSTNAME};
		push @{ $ProductOnHost{$host}},$Key ;
		$a=1;
}
return (\%ProductLine,\%ProductOnHost,$nb_errors) ;
} # end sub ReadProductFile

#############################################################################################
# This sub cleans path contents from whatever refers to an informix product
# in: full "infected" path
# out : cleaned path, no more informix reference
#############################################################################################
sub SetCleanPathFromIfmx {
my $path=$_[0] ;
my @path = sort(split(/:/,$path));
my $jdx=0;
my $kdx=0;
my $path_size =$#path ;

# checking and deleting redundant paths
while ( defined($path[$jdx]) && $jdx < $path_size ) {
	for ( $kdx  = $jdx+1; $kdx <= $path_size;$kdx++) {
		if ( $path[$jdx] eq $path[$kdx] ) {
			splice(@path,$kdx,1) ;
		}
	}
	$jdx++;
}

$jdx=0;
# clean informix references from path
for ( $idx=0;$idx <= $path_size ; $idx++ ) {
	$found=0;
	if ( $path[$idx] =~ /$ifmx_path_regexp/ ) {
		splice(@path,$idx,1) ;
	}
}
return join(":",@path) ;
} # end sub SetCleanPathFromIfmx

####################################################################################################################
# This sub read the specified ONCONFIG file ( in house or remote ) 
# Arguments: $informix,$onconfig, eventually hostname ( if not: localhost )
# Returned values: a reference to Onconfig Hash
sub ReadOnconfigFile {
my ($informixdir,$onconfig,$parameter,$hostname) = ( @_ ) ;
my $command="";
if ( length($hostname) == 0 ) {
	$command=sprintf "cat %s/etc/%s|",$informixdir,$onconfig ;
} else {
	$command=sprintf "ssh %s cat %s/etc/%s|",$hostname,$informixdir,$onconfig ;
}
open ( ONCONFIG,$command ) or die "Cannot open ONCONFIG FILE " . $command ;
# feeding the SERVERS HASH 
%OnconfigLine = () ;
READONCONFIG:while (<ONCONFIG>) {
	next READONCONFIG if ( /^#|^$/ ) ;
	# Line Format
	# srv id , hostname,INFORMIXSERVER,ONCONFIG,Informixserveralias,CLASS,Server Description,host volume group
	if ( /^(\w+)\s*(.*)\s+$/ ) {
		$Parameter=$1;
		$OnconfigLine{$Parameter}->{VALUE}=$2;
		$OnconfigLine{$Parameter}->{VALUE} =~ s/\s+$//g ;
	}
}
close ONCONFIG ;
return (\%OnconfigLine) ;
} # end sub ReadOnConfigFile 

####################################################################################################################
# This sub read the specified ONCONFIG file ( in house or remote ) 
# and returns the requested value
# in: $informix,$onconfig, eventually hostname ( if not: localhost )
# out: value of requested parameter
sub GetOnconfigValue {
my ($informixdir,$onconfig,$parameter,$hostname) = ( @_ ) ;
my $command="";
if ( length($hostname) == 0 ) {
	$command=sprintf "cat %s/etc/%s|",$informixdir,$onconfig ;
} else {
	$command=sprintf "ssh %s cat %s/etc/%s|",$hostname,$informixdir,$onconfig ;
}
open ( ONCONFIG,$command ) or die "Cannot open ONCONFIG FILE " . $command ;
$Value="NotFound" ;
while ( <ONCONFIG> ) {
	if ( /^(\w+)\s*(.*)\s+$/ && $1 eq $parameter) {
		$Value=$2;
		$Value =~ s/\s+$//g ;
		last ;
	}
}
close ONCONFIG ;
return $Value ;
} # end sub GetOnconfigValue


####################################################################################################################
# This sub reads and parses the ixbar file for relevant use
# in: ixbar file, Backup Level, Window Time(after->before) or Logical Log number
# out: hash of structured contents lines, array of backup sessions
####################################################################################################################
sub build_target_ixbar {
my ( $source_ixbar, $target_ixbar, $Level,$AfterTS, $BeforeTS,$RetentionDays,$LLog ) = ( @_ ) ;
# AfterTS and BeforeTS must be passed in on the "yyyy-mm-dd HH:MM:SS" format for fast comparison
if (length($AfterTS) + length($BeforeTS) == 0 ) {
	undef ( $BeforeTS) ;
	undef ( $AfterTS) ;
}
if (length($LLog) == 0 ) {
	undef ( $LLog) ;
}

open SOURCEIXBAR,$source_ixbar or die "Cannot open SOURCEIXBAR File " . $source_ixbar ;
my $PackFormat="A19 A19 A3 A2 A6 A2 A11 A11 A20 A2 A9 A12 A6 A2";
my $idx=0 ;
my $line="" ;
my $bkp=-1 ;

open TARGETIXBAR,">$target_ixbar" or die "Cannot build Target ixbar File " . $target_ixbar ;

# Calculating backup retention date
$TodayMidnite=`date +\"%m/%d/%Y\"`;
$TodayMidnite =~ s/\n/ 00:00:00/ ;
$TodayMidniteSec = parsedate($TodayMidnite ) ;
$L30days= $TodayMidniteSec-($RetentionDays*24*60*60 );
$LastRetentionDate=format_TIS($L30days,"yyyy-mm-dd H:M:S") ;

READSOURCEIXBAR: while ( $line=<SOURCEIXBAR> ) {
# dds_prod_shm       sp1trinv_i         ND 0 28139 0 0          1813901220 2011-01-30 02:07:52 1     13593 -1176883798 28139 0     - - 13593 1296349672  1296348447  14717
	(@Record)=unpack($PackFormat,$line) ;
	# First filter out, after build the IxbarEvents object
	next READSOURCEIXBAR if ( $Record[8] lt $LastRetentionDate ); # skip if backup is before retention date ( - 30 days )
	# Print target ixbar line ( we keep all the lines within retention date )
	printf TARGETIXBAR "%s" ,$line ;
	next READSOURCEIXBAR if ( defined($AfterTS) && $Record[8] lt $AfterTS ); # Backup performed before the "after" timestamp
	next READSOURCEIXBAR if ( defined($BeforeTS) && $Record[8] gt $BeforeTS ); # Backup performed after the "before" timestamp
	next READSOURCEIXBAR if ( $Record[5] > $Level ); # Backup Level is not the right one
	#next READSOURCEIXBAR if ( $Record[2] !~ /[RNC]D?/ ); # Do consider Logical Logs
	next READSOURCEIXBAR if ( defined($LLog) && ($Record[4]+0) != $LLog ); # This backup does not use this Logical Log
	next READSOURCEIXBAR if ( defined($AfterTS) && $Record[2] !~ /^[RNC]/ ); # Do consider Logical Logs
 
	$ActionId=@Record[4] ;
	$IxbarEvents{$ActionId}->{ORDER}=$idx++;           
	$IxbarEvents{$ActionId}->{IFMXSERVER}=$Record[0] ;
	$IxbarEvents{$ActionId}->{BACKUPLEVEL}=$Record[5] ;
	$IxbarEvents{$ActionId}->{OBJECTNAME}=$Record[1] ;
	$IxbarEvents{$ActionId}->{OBJECTTYPE}=$Record[2] ;
	$IxbarEvents{$ActionId}->{WHOLEBCKFLAG}=$Record[3] ;
	$IxbarEvents{$ActionId}->{ACTID}=$Record[4] ;
	$IxbarEvents{$ActionId}->{CPYIDHI}=$Record[6] ;
	$IxbarEvents{$ActionId}->{CPYIDLOW}=$Record[7] ;
	$IxbarEvents{$ActionId}->{STARTTS_STR}=$Record[8] ;
	$IxbarEvents{$ActionId}->{ONBARVERSION}=$Record[9] ;
	$IxbarEvents{$ActionId}->{RSAMTIME}=$Record[10] ;
	$IxbarEvents{$ActionId}->{REQACTID}=$Record[11] ;
	if ( $IxbarEvents{$ActionId}->{OBJECTTYPE} =~ /^[RL]/ ) {
		# markup start of backup, reset dbspaces number for this operation
		$bkp++ ;
		$BackupOperations[$bkp]->{ActionId} = $ActionId ;
		$BackupOperations[$bkp]->{StartTS} = parsedate($IxbarEvents{$ActionId}->{STARTTS_STR}) ;
		$BackupOperations[$bkp]->{dbspaces_number} = 1 ;
	} elsif (  $IxbarEvents{$ActionId}->{OBJECTTYPE} ne "L" ) {
		$BackupOperations[$bkp]->{dbspaces_number}++ ;
	} 
	$a=1;
}
	close TARGETIXBAR ;
	close SOURCEIXBAR ;
	return \%IxbarEvents,\@BackupOperations ;
} # end verify_backup_availability

##############################################################################################
# This sub handles identified onstat commands output
# In: onstat Option,HostName,INFORMIXDIR,ONCONFIG,INFORMIXSERVER 
# Out: 2 hash references containing structured onstat output
sub run_onstat {
my ( $Option,$HostName,$INFORMIXDIR,$ONCONFIG,$INFORMIXSERVER) = ( @_ ) ;
	$HOSTNAME=`hostname` ;
	if ( $HOSTNAME =~ /([\w\-]+)[\.\s]?\w*/ ) {
		$thismachine=$1;
	}
	my $onstatcmd="" ;
	if ( $thismachine ne $HostName ) {
		$onstatcmd=sprintf "ssh %s \"export ONCONFIG=%s;export INFORMIXSERVER=%s ;export INFORMIXDIR=%s ;export PATH=\$INFORMIXDIR\/bin:\$PATH; onstat %s \"|",
		$HostName,$ONCONFIG,$INFORMIXSERVER,$INFORMIXDIR,$Option ;
	} else {
		$onstatcmd=sprintf "export ONCONFIG=%s;export INFORMIXSERVER=%s ;export INFORMIXDIR=%s ;export PATH=\$INFORMIXDIR\/bin:\$PATH; onstat %s |",
		$ONCONFIG,$INFORMIXSERVER,$INFORMIXDIR,$Option ;
	}
	open ONSTAT,$onstatcmd or die "Cannot execute onstat on " . $HostName ;
	my $chk=0;
	%Onstat_0=() ;
	%Onstat_1=() ;
	while ( my $line=<ONSTAT> ) {
		# take chunk lines only
		if ( $Option eq "-d" ) {
			#address          number   flags      fchunk   nchunks  pgsize   flags    owner    name
			if ( $line =~ /(\w{15})\s+(\d+)\s+(0x\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+([N])\s+([ TS][B])\s+(\w+)\s+(\w+)/ ) {
				# Dbspaces List
				$DbsNum=$2;
				$Onstat_0{$DbsNum}->{ADDRESS}=$1;
				$Onstat_0{$DbsNum}->{DESCRIPTION}=$3;
				$Onstat_0{$DbsNum}->{FCHUNK}=$4;
				$Onstat_0{$DbsNum}->{NCHUNK}=$5;
				$Onstat_0{$DbsNum}->{PGSIZE}=$6;
				$Onstat_0{$DbsNum}->{MIRROR}=$7;
				$Onstat_0{$DbsNum}->{STATUS}=$8;
				$Onstat_0{$DbsNum}->{OWNER}=$9;
				$Onstat_0{$DbsNum}->{NAME}=$10;
			} elsif ( $line =~ /(\w{14})\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+).*([PM][\w\-]{4})\s+([\w\/\-\.]+)/ ) {
				# Chunks List
				$ChkPath=substr($line,81) ;
				$ADDRESS=$1 ;
				$CHKNUM=$2 ;
				$DBSNUM=$3 ;
				$OFFSET=$4 ;
				$SIZE=$5 ;
				$FREE=$6 ;
				$BPAGES=substr($line,64,11) +0 ;
				$STATUS=substr($line,75,5);
				$ChkPath =~ s/\s+// ;
				$ChkName=basename($ChkPath) ;
				$PATH= $ChkName ;
				$Onstat_1{$ChkName}->{ADDRESS}=$ADDRESS ;
				$Onstat_1{$ChkName}->{CHKNUM}=$CHKNUM ;
				$Onstat_1{$ChkName}->{DBSNUM}=$DBSNUM ;
				$Onstat_1{$ChkName}->{OFFSET}=$OFFSET ;
				$Onstat_1{$ChkName}->{SIZE}=$SIZE ;
				$Onstat_1{$ChkName}->{FREE}=$FREE ;
				$Onstat_1{$ChkName}->{BPAGES}=$BPAGES ;
				$Onstat_1{$ChkName}->{STATUS}=$STATUS ;
				$Onstat_1{$ChkName}->{PATH}= $ChkPath ;
			}
		}
	}
	close ONSTAT ;
	return \%Onstat_0 , \%Onstat_1 ;
} # end sub run_onstat 


##########################################################
# This sub check Informix Dynamic server state
# in : 
# out: instance status,unknown is not found
##########################################################
sub check_ids_state {
	my ( $thismachine,$InstanceKey,$thisuser,$usergroup ) = ( @_ ) ;
	( $ENV{"INFORMIXDIR"},$ENV{"PATH"},$ENV{"INFORMIXSERVER"},$ENV{"ONCONFIG"},$ENV{"LIBPATH"},$ENV{"LD_LIBRARY_PATH"} ) = SetEnvForInstance ( $thismachine,$InstanceKey,$thisuser,$usergroup ) ;
	my $cmd="onstat -p|";
	my $IdsState="crashed" ;
	my $Version="";
	my $Uptime="";
	my $ShmemSize=0;
	open ONSTATP,$cmd or die "Cannot execute onstat -p" ;
	while ( <ONSTATP> ) {
		if ( /^IBM Informix Dynamic Server Version\s+([\w\.]+)\s+\-\-\s+([\w\-]+)\s+\-\-\s+([\w\s:]+)\s+\-\-\s+(\d+)\s+Kbytes/ ) {
			$Version=$1;
			$IdsState=$2;
			$Uptime=$3;
			$ShmemSize=$4;
			last ;
		}
	}
	close ONSTATP ;
	if ( $Version eq "" ) {
		my $cmd="onstat -V|";
		open ONSTATV,$cmd or die "Cannot execute onstat -v" ;
		$StatLine = <ONSTATV> ;
		if ( $StatLine =~ /Version (\d+\.\d+\.\w+)/i ) {
			$Version = $1;
		}
		close ONSTATV ;
	}
	if ( $IdsState eq "crashed" ) {
		# GetOnconfgValue ;
	}
	return $Version,$IdsState,$Uptime,$ShmemSize ;
} # end sub check_ids_state 



# this sub sets fulls IDS env according to IFMXSERVERS and IFMXPRODUCTS lines selected
# in: server key, product key
# out: INFORMIXDIR, INFORMIXSERVER, ONCONFIG, INFORMIXSQLHOSTS, PATH

sub SetEnvForInstance {
my ( $thismachine,$InstanceKey,$user,$usergroup ) = ( @_ );
# Now setting values for file to e sourced
# INFORMIXDIR has to be INFORMIXDIR on THIS machine
$PrdKey=sprintf "%s:%s",$ServerLine{$InstanceKey}->{PRODUCTKEY},$ServerLine{$InstanceKey}->{HOSTNAME} ;

# check if connection for a dba or developper
# distinction is done from user group
if ( $usergroup =~ /\Aroot|informix|is\Z/ ) {
	$INFORMIXDIR=$ProductLine{$PrdKey}->{INFORMIXDIR} ;
} else {
	$INFORMIXDIR=$ProductLine{$PrdKey}->{I4GLDIR} ;
}

$INFORMIXSQLHOSTS=$ProductLine{$PrdKey}->{INFORMIXSQLHOSTS};
$INFORMIXSQLHOSTS =~ s/\$INFORMIXDIR/$ProductLine{$PrdKey}->{INFORMIXDIR}/ ;

# set ONCONFIG only if instance is sitting here
if ( $thismachine eq $ServerLine{$InstanceKey}->{HOSTNAME} ) {
	if ( $usergroup =~ /\Aroot|informix|is\Z/ ) {
		$INFORMIXSERVER=$ServerLine{$InstanceKey}->{INFORMIXSERVER};
		$ONCONFIG=$ServerLine{$InstanceKey}->{ONCONFIG};
	} else {
		undef ( $ONCONFIG ) ;
		$INFORMIXSERVER=$ServerLine{$InstanceKey}->{SERVERALIAS};
	}
}

# cleaning the PATH from whatever may be in any INFORMIXDIR
$clean_path = SetCleanPathFromIfmx ($ENV{"PATH"},$INFORMIXDIR) ;
$clean_path = SetCleanPathFromIfmx ($ENV{"PATH"},$I4GLDIR) ;


$PATH=$INFORMIXDIR."/bin:".$clean_path;
# If Sun -> LD_LIBRARY_PATH
# If AIX|Linux -> LIBPATH
#

if ( $^O =~ /sunos/i ) {
	$clean_ld_library_path = SetCleanPathFromIfmx ( $ENV{"LD_LIBRARY_PATH"},$I4GLDIR ) ;
	$clean_ld_library_path = SetCleanPathFromIfmx ( $ENV{"LD_LIBRARY_PATH"},$INFORMIXDIR ) ;
	if ( !defined($ONCONFIG) ) {
		if ( -d $I4GLDIR."/lib" ) {
			$LD_LIBRARY_PATH=$I4GLDIR."/lib:".$clean_ld_library_path ;
		}
		if ( -d $I4GLDIR."/lib/esql" ) {
			$LD_LIBRARY_PATH=$I4GLDIR."/lib/esql:".$LD_LIBRARY_PATH ;
		}
		if ( -d $I4GLDIR."/lib/tools" ) {
			$LD_LIBRARY_PATH=$I4GLDIR."/lib/tools:".$LD_LIBRARY_PATH ;
		}
	}
} elsif ( $^O =~ /aix|linux/i ) {
	$clean_ld_library_path = SetCleanPathFromIfmx ( $ENV{"LIBPATH"},$I4GLDIR ) ;
	$clean_ld_library_path = SetCleanPathFromIfmx ( $ENV{"LIBPATH"},$INFORMIXDIR ) ;
	if ( !defined($ONCONFIG) ) {
		if ( -d $I4GLDIR."/lib" ) {
			$LIBPATH=$I4GLDIR."/lib:".$clean_ld_library_path ;
		}
		if ( -d $I4GLDIR."/lib/esql" ) {
			$LIBPATH=$I4GLDIR."/lib/esql:".$LIBPATH ;
		}
		if ( -d $I4GLDIR."/lib/tools" ) {
			$LIBPATH=$I4GLDIR."/lib/tools:".$LIBPATH ;
		}
	}
}
return $INFORMIXDIR,$PATH,$INFORMIXSERVER,$ONCONFIG,$LIBPATH,$LD_LIBRARY_PATH ;
} # end sub SetEnvForInstance

sub GetIfmxVersion {
my ($Hostname,$InformixDir ) = @_ ;
my $cmd ="";
my $Product = "NotFound" ;
my $Version = "NotFound" ;
my $this_hostname = `hostname` ;
$this_hostname =~s/\s+// ;
$File="IIF-cr" ;
if ( $Hostname =~ /$this_hostname/ ) {
	my $TheFile = sprintf "%s/etc/%s",$InformixDir,$File ;
	open VERSION,$TheFile or die "Cannot find version number on " . $Hostname ;

} else {
	$cmd = sprintf "ssh informix@%s cat %s/etc/%s|",$Hostname,$InformixDir,$File ;
	open VERSION,$cmd or die "Cannot find version number on " . $Hostname ;
}
$var = do { local $/; <VERSION> };
if ( $var =~ /^(.*)\s+Version\s+(\d+\.\d+\.\w+)/ ) {
	$Product=$1;
	$Version=$2;
}

return $Product,$Version ;

} # end sub GetIfmxVersion
