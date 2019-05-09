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
# Description  : this module handle all sql related function using dbaccess instead of perl module DBI( Informix DB )
package PublicIfmx::Sql;
BEGIN {
        $OS_win = ($^O eq "MSWin32") ? 1 : 0;
        $OS_aix = ($^O eq "aix") ? 1 : 0;
        $OS_solaris = ($^O eq "Solaris") ? 1 : 0;
        $OS_hpux = ($^O eq "hp-ux") ? 1 : 0;
        $OS_SCO = ($^O eq "sco") ? 1 : 0;
		
		if ( defined($ENV{"PUBLICLIB"})) {
			$PublicLib=$ENV{"PUBLICLIB"} ;
			$PublicLib =~ s/[\/\\]/\\\//g;
			eval "use lib \"$PublicLib\"";
			die "$@\n" if ($@);
		} else {
			die "Please set \$PUBLICLIB env variable";
		}
		if ($OS_win) {			
			eval "use Win32::Registry" ;
			die "$@\n" if ($@);
		} else {
			$editor="vi" ;
		} 
		if ( defined($ENV{"PRLADDLIB"})) {
			$PerlAddLib=$ENV{"PRLADDLIB"} ;
			$PerlAddLib =~ s/[\/\\]/\\\//g;
			eval "use lib \"$PerlAddLib\"";
			die "$@\n" if ($@);
		} 
        
} # End BEGIN
use Time::ParseDate;
use Sys::Hostname;
use File::stat qw(:FIELDS);
use Carp::Heavy ;
use PublicIfmx::Generic;

require Exporter;

our @ISA		= qw(Exporter);
our @EXPORT		= qw(
	execute_select_statement
	execute_sql_statement
	describe_database
	define_datatype
	$KeepTempFile
	$PrintColDesc
	$PrintRowsNumber
	$PrintIndexes
	$PrintTriggers
	$PrintConstraints
	$IFMXTOOLSTEMPDIR
	$IFMXTOOLSREFRDIR
);
our $VERSION	= 1.0;

sub execute_select_statement {
	my ($DbName,$Statement,$DB_LOCALE) = ( @_ ) ;
	my $Suffix=cvt_TIS_DSF(time (),"yyyymd_hms") ;
	$IFMXTOOLSTEMPDIR=$ENV{"IFMXTOOLSTEMPDIR"};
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
	if ($DB_LOCALE ne "" ) {
		$set_DBLOCALE_cmd=sprintf "export DB_LOCALE=%s;",$DB_LOCALE;
	} else {
		$set_DBLOCALE_cmd="";
	}
	$Command = sprintf "%sdbaccess %s %s 1>%s 2>%s",$set_DBLOCALE_cmd,$DbName,$TempCmdFile,$TempStdOutFile,$TempErrorFile ;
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

sub execute_select_statement_old {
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
	#$Command = sprintf "dbaccess %s %s 1>/dev/null 2>%s",$DbName,$TempCmdFile,$TempErrorFile ;
	$Command = sprintf "dbaccess %s %s 1>%s 2>%s",$DbName,$TempCmdFile,$TempStdOutFile,$TempErrorFile ;
	$status=system($Command) ;
	open (ERRFILE,$TempErrorFile) or die "Cannot open $TempErrorFile for reading";
	@Errors = grep (/\d+:.*error/,<ERRFILE>);
	if ( $KeepTempFile != 1 ) {
		unlink ($TempErrorFile);
	}
	if ( $#Errors < 0 ) {
		open (UNLOADFILE,$TempUnloadFile) or die "Cannot open $TempUnloadFile for reading";
		#@UnloadFile=<UNLOADFILE>;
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
} # execute_select_statement_old 

sub execute_sql_statement {
	my ($DbName,$Statement) = ( @_ ) ;
	my $Suffix=cvt_TIS_DSF(time (),"yyyymd_hms") ;
	my $TempErrorFile=sprintf "%s/%s.err",$IFMXTOOLSTEMPDIR,$Suffix ;
	if ( $DbName eq "NoDB" ) {
		$Command = sprintf "dbaccess 1>/dev/null 2>%s <<+\n%s\n+",$TempErrorFile,$Statement ;
	} else {
		$Command = sprintf "dbaccess %s 1>/dev/null 2>%s <<+\n%s\n+",$DbName,$TempErrorFile,$Statement ;
	}
	$status=system($Command) ;
	open (ERRFILE,$TempErrorFile) or die "Cannot open $TempErrorFile for reading";
	if ( $/ ne "\n" ) {
		my $linesep=$/ ;
		$/ = "\n" ;
	}
	@Errors = grep (/\d+:|^Error|^Near/,<ERRFILE>);
	if ( defined($linesep) ) {
		$/ = $linesep;
	}
	if ( $KeepTempFile != 1 ) {
		unlink ($TempErrorFile);
	}
	if ( $#Errors < 0 ) {
		return "OK" ;
	} else {
		$errors=join(';',@Errors);
		return $errors;
	}
} # execute_sql_statement 


sub describe_database {
my ($DbName,$DescOutFile,$Mode,$DB_LOCALE ) = ( @_ ) ;

@DescTable=();
@DescRows=();
@RowsCount=();
@DescIndexes=();
@DescTriggers=();
@TablesList=();

$TempOutFile=sprintf "%s.tmp",$DescOutFile;
open ( DBDESCFILE,">",$TempOutFile ) or die "Cannot open $DescOutFile for checking";

if ( $PrintColDesc ) {
	# Describe tables columns
	$Statement = "SELECT t.tabname,c.colno,c.colname,c.coltype,c.collength FROM systables t,syscolumns c WHERE c.tabid=t.tabid and t.tabid > 99 ORDER BY t.tabname,c.colno ";
	($status,@DescRows)=execute_select_statement ( $DbName,$Statement,$DB_LOCALE) ; 
	if ( $status ne "OK" ) {
		die $DbName . " cannot be opened, please check" ;
	}
}

if ( $PrintRowsNumber ) {
	$Statement = sprintf "SELECT tabname FROM systables WHERE tabid > 99 " ;	
	($status,@TablesList) = execute_select_statement ( $DbName,$Statement,$DB_LOCALE) ; 
	$jdx=0;
	while ( defined($TablesList[$jdx]) ) {
		$TablesList[$jdx] =~ s/\|\n// ;
		$Statement = sprintf "SELECT count(*) FROM %s",$TablesList[$jdx];
		($status,$NbRows) = execute_select_statement ( $DbName,$Statement,$DB_LOCALE) ; 
		if ( $NbRows =~ /(\d+)/ ) {
			$RowsCount[$jdx]=sprintf "%s\|%d",$TablesList[$jdx],$1;
		}
		$jdx++;
	}
}

if ( defined($PrintIndexes) ) {
	# Describe tables indexes
	$Statement = "SELECT tabname,idxname,idxtype,part1,part2,part3,part4,part5,part6,part7,part8 FROM systables ,sysindexes WHERE systables.tabid=sysindexes.tabid and systables.tabid > 99 ORDER BY tabname,idxname ";
	($status,@DescIndexes)=execute_select_statement ( $DbName,$Statement,$DB_LOCALE) ; 
}

if ( defined($PrintConstraints) ) {
	# Describe tables Constraints
	$Statement = "select tabname,constrname, constrtype, idxname from systables, sysconstraints where systables.tabid = sysconstraints.tabid and systables.tabid > 99" ;
	($status,@DescConstraints)=execute_select_statement ( $DbName,$Statement,$DB_LOCALE) ; 
}

if ( defined($PrintTriggers) ) {
	# Describe tables Triggers
	$Statement = "SELECT tabname,trigname,event,old,new,mode FROM systables ,sysTriggers WHERE systables.tabid=sysTriggers.tabid and systables.tabid > 99 ORDER BY tabname,trigname ";
	($status,@DescTriggers)=execute_select_statement ( $DbName,$Statement,$DB_LOCALE) ; 
}

# if mode is for compare, arrays are sorted, else kept in colno order
if ( $#RowsCount + $#DescIndexes + $#DescConstraints + $#DescTriggers > -4 ) { 
	@DescTable=sort(@DescRows,@RowsCount,@DescIndexes,@DescConstraints,@DescTriggers) ;
} else {
	@DescTable=@DescRows;
}

$line=0;
@TabCol=() ;
$PrevTabName="XxXx";
%TableColumns=() ;
if ( $Mode =~ "H" ) { 
	while ( defined($DescTable[$line])) {
		#if ( $DescTable[$line] =~ /(\w+)\|(\d+)\|(\w+)\|(\d+)\|(\d+)/ ) {
		if ( $DescTable[$line] =~ /.*\|.*\|.*\|.*\|.*/ ) {
			#( $TabName,$ColNo,$ColName,$ColType,$ColLength ) = ( $1,$2,$3,$4,$5 ) ;
			( $TabName,$ColNo,$ColName,$ColType,$ColLength ) = split (/\|/,$DescTable[$line]);
			if ( $PrintIndexes ) {
				$key=sprintf "%s:%s",$TabName,$ColNo;
				$TableColumns{$key}->{COLNAME}=$ColName;
			}
			if ( $PrevTabName ne $TabName ) {
				if ( $line > 0 ) {
					$TableDescription =~ s/,$// ;
					printf DBDESCFILE "%s\t%d\t%s\n",$PrevTabName,$NbRows,$TableDescription ;
				}
				$TableDescription=sprintf "%s:%s,",$ColName,$ColType ;
				$PrevTabName=$TabName;
				if ( $PrintRowsNumber ) {
					$Statement = sprintf "SELECT count(*) FROM %s",$TabName ;	
					($status,$NbRows) = execute_select_statement ( $DbName,$Statement,$DB_LOCALE) ; 
				} else {
					$NbRows = 0;
				}
			} else {
				$TableDescription=sprintf "%s%s:%s,",$TableDescription,$ColName,$ColType,;
			}
		}
		$line++ ;
	}
	# Print last row
	$TableDescription =~ s/,$// ;
	printf DBDESCFILE "%s\t%d\t%s\n",$PrevTabName,$NbRows,$TableDescription ;
} elsif ( $Mode =~ "V" ) {
	while ( defined($DescTable[$line])) {
		#if ( $DescTable[$line] =~ /^(\w+)\|(\d+)\|(\w+)\|(\d+)\|(\d+)/ ) {
		# 5 fields / 4 pipes
		if ( $DescTable[$line] =~ /.*\|.*\|.*\|.*\|.*/ ) {
			# This is a column description
		#	( $TabName,$ColNo,$ColName,$ColType,$ColLength ) = ( $1,$2,$3,$4,$5 ) ;
			( $TabName,$ColNo,$ColName,$ColType,$ColLength ) = split (/\|/,$DescTable[$line]);
			if ( $PrintIndexes ) {
				$key=sprintf "%s:%s",$TabName,$ColNo;
				$TableColumns{$key}->{COLNAME}=$ColName;
			}
			if ( $PrevTabName ne $TabName ) {
				$PrevTabName=$TabName;
			}
			$ColDesc = define_datatype($ColType,$ColLength) ;
			printf DBDESCFILE "%s\tCOLUMN\t%s\t%s\n",$TabName,$ColName,$ColDesc ;
		} elsif ( $DescTable[$line] =~ /^(\w+)\|(\d+)$/ ) {
			# This is a Row Count 2 fields / 1 pipe
			($TabName,$NbRows ) = ( $1,$2);
			printf DBDESCFILE "%s\tCOUNT\tnbrows\t%d\n",$TabName,$NbRows ;
		} elsif ( $DescTable[$line] =~ /^(\w+)\|(\w+)\|(\w+)\|(\w*)\|\s+$/ ) {
			# This is a Constraint
			# 5 fields / 4 pipes
			($TabName,$ConstrName,$ConstrType,$IdxName ) = ( $1,$2,$3,$4);
			printf DBDESCFILE "%s\tCONSTRAINT\t%s\t%s\t%s\n",$TabName,$ConstrName,$ConstrType,$IdxName ;
		tabname,trigname,event,old,new,mode
		} elsif ( $DescTable[$line] =~ /^(\w+)\|(\w+)\|(\w)\|(\w+)\|(\w+)\|(\w)\s+$/ ) {
			# This is a Trigger
			# 6 fields 5 pipes
			($TabName,$TrigName,$Event,$Old,$New,$Mode)=($1,$2,$3,$4,$5,$6);
			printf DBDESCFILE "%s\tTRIGGER\t%s\t%s\t%s\t%s\t%s\n",$TabName,$TrigName,$Event,$Old,$New,$Mode;
		#} elsif ( $DescTable[$line] =~ /^(\w+)\|(\w+)\|([DU])\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|/ ) {
		} elsif ( $DescTable[$line] =~ /^(\w+)\|(.*)\|([DU])\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(\d+)/ ) { #\|(\d+)\|(\d+)\|(\d+)\|/ ) {
			# This is an index
			# min 4 fields or above
			@IdxPart=split(/\|/,$DescTable[$line]) ;
			#($TabName,$IdxName,$IdxType,$part1,$part2,$part3,$part4,$part5,$part6,$part7,$part8 ) = ( $1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12 ) ;
			($TabName,$IdxName,$IdxType,$part1,$part2,$part3,$part4,$part5,$part6,$part7,$part8 ) = ( @IdxPart ) ;
			printf DBDESCFILE "%s\tINDEX\t%s\t%s ",$TabName,$IdxName,$IdxType ;
			$key="";
			if ( $part1 > 0 ) {
				$key=sprintf "%s:%d",$TabName,$part1 ;
				printf DBDESCFILE "%s",$TableColumns{$key}->{COLNAME};
			}
			if ( $part2 > 0 ) {
				$key=sprintf "%s:%d",$TabName,$part2 ;
				printf DBDESCFILE ",%s",$TableColumns{$key}->{COLNAME};
			}
			if ( $part3 > 0 ) {
				$key=sprintf "%s:%d",$TabName,$part3 ;
				printf DBDESCFILE ",%s",$TableColumns{$key}->{COLNAME};
			}
			if ( $part4 > 0 ) {
				$key=sprintf "%s:%d",$TabName,$part4 ;
				printf DBDESCFILE ",%s",$TableColumns{$key}->{COLNAME};
			}
			if ( $part5 > 0 ) {
				$key=sprintf "%s:%d",$TabName,$part5 ;
				printf DBDESCFILE ",%s",$TableColumns{$key}->{COLNAME};
			}
			if ( $part6 > 0 ) {
				$key=sprintf "%s:%d",$TabName,$part6 ;
				printf DBDESCFILE ",%s",$TableColumns{$key}->{COLNAME};
			}
			if ( $part7 > 0 ) {
				$key=sprintf "%s:%d",$TabName,$part7 ;
				printf DBDESCFILE ",%s",$TableColumns{$key}->{COLNAME};
			}
			if ( $part8 > 0 ) {
				$key=sprintf "%s:%d",$TabName,$part8 ;
				printf DBDESCFILE ",%s\n",$TableColumns{$key}->{COLNAME};
			} else {
				printf DBDESCFILE "\n";
			}
		}
		$line++ ;
	}

}
$a=1;
close DBDESCFILE ;
$sort_command=sprintf "sort %s > %s",$TempOutFile,$DescOutFile;
system ($sort_command);
unlink ($TempOutFile);
	
} # end sub describe_database 


sub define_datatype {
my $ColType = $_[0] ;
my $ColLength = $_[1] ;
my $ColDesc = "unknown" ;
if ( $ColType % 256 == 0 ) {
	$ColDesc = sprintf "CHAR(%-d)",$ColLength ;
} elsif ( $ColType % 256 == 1 ) {
	$ColDesc = sprintf "SMALLINT" ;
} elsif ( $ColType % 256 == 2 ) {
	$ColDesc = sprintf "INTEGER" ;
} elsif ( $ColType % 256 == 3 ) {
	$ColDesc = sprintf "FLOAT" ;
} elsif ( $ColType % 256 == 4 ) {
	$ColDesc = sprintf "SMALLFLOAT" ;
} elsif ( $ColType % 256 == 5 ) {
	( $Precision,$Scale) = get_precision_scale ($ColLength);
	$ColDesc = sprintf "DECIMAL(%d,%d)",$Precision,$Scale ;
} elsif ( $ColType % 256 == 6 ) {
	$ColDesc = sprintf "INTEGER" 
} elsif ( $ColType % 256 == 7 ) {
	$ColDesc = sprintf "DATE" 
} elsif ( $ColType % 256 == 8 ) {
	( $Precision,$Scale) = get_precision_scale ($ColLength);
	$ColDesc = sprintf "MONEY(%d,%d)",$Precision,$Scale ; 
} elsif ( $ColType % 256 == 10 ) {
	$ColDesc = sprintf "DATETIME" 
} elsif ( $ColType % 256 == 11 ) {
	$ColDesc = sprintf "BYTE" 
} elsif ( $ColType % 256 == 12 ) {
	$ColDesc = sprintf "TEXT" 
} elsif ( $ColType % 256 == 13 || $ColType % 256 == 40 ) {
	$ColDesc = sprintf "VARCHAR(%d)",$ColLength ; 
} elsif ( $ColType % 256 == 14 ) {
	$ColDesc = sprintf "INTERVAL" 
} elsif ( $ColType % 256 == 15 ) {
	$ColDesc = sprintf "NCHAR(%-d)",$ColLength ;
} elsif ( $ColType % 256 == 16 ) {
	$ColDesc = sprintf "NVARCHAR(%d)",$ColLength ; 
} elsif ( $ColType % 256 == 17 ) {
	$ColDesc = sprintf "INT8" 
} elsif ( $ColType % 256 == 18 ) {
	$ColDesc = sprintf "SERIAL8" 
} elsif ( $ColType % 256 == 19 ) {
	$ColDesc = sprintf "SET" 
} elsif ( $ColType % 256 == 20 ) {
	$ColDesc = sprintf "MULTISET" 
} elsif ( $ColType % 256 == 21 ) {
	$ColDesc = sprintf "LIST" 
} elsif ( $ColType % 256 == 22 ) {
	$ColDesc = sprintf "ROW" 
} elsif ( $ColType % 256 == 23 ) {
	$ColDesc = sprintf "COLLECTION" 
} else {
	$ColDesc = sprintf "unknown:%s", $ColType ;
}

if ( $ColType > 255 ) {
	$ColDesc = sprintf "%s NOT NULL" ,$ColDesc;
}
return $ColDesc ;
} # end sub define_datatypes

sub get_precision_scale {
my $ColLength = $_[0] ;
my $Scale = $ColLength % 256 ;
my $Precision = int($ColLength/256) ;
return $Precision,$Scale ;
} # end sub get_precision_scale
