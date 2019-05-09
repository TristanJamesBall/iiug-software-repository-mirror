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
package PublicIfmx::Schema;
BEGIN {
        $OS_win = ($^O eq "MSWin32") ? 1 : 0;
        $OS_aix = ($^O eq "aix") ? 1 : 0;
        $OS_solaris = ($^O eq "Solaris") ? 1 : 0;
        $OS_hpux = ($^O eq "hp-ux") ? 1 : 0;

            # This must be in a BEGIN in order for the 'use' to be conditional
        if ($OS_win) {
            eval "use lib incl" ;
        		die "$@\n" if ($@);
        		eval "use Win32::Registry" ;
        		die "$@\n" if ($@);
        } elsif ( $OS_aix ) {
        		eval "use lib /siebelFS/adminscripts/incl" ;
            die "$@\n" if ($@);
        }
} # End BEGIN
use Time::ParseDate;
use Sys::Hostname;
use File::stat qw(:FIELDS);
use Carp::Heavy ;
use PublicIfmx::Generic;
use PublicIfmx::Sql;

require Exporter;

our @ISA		= qw(Exporter);
our @EXPORT		= qw(
	list_table_columns
	handle_table_columns
	build_table_relationships_file
	define_column_names
	define_primary_keys_by_cnstr
	define_foreign_keys_by_cnstr
	define_all_keys_by_index
	ReadTablesRelationships
	get_column_desc
	get_table_name
	$TablesRelationshipFile
	$IFMXTOOLSTEMPDIR
	$IFMXTOOLSREFRDIR
	$KeepTempFile
	$PrintColDesc
);

our $VERSION	= 1.0;

sub list_table_columns {
	my $DataBaseName=$_[0];
	my $TableName=$_[1];
	$PrintColDesc=1;
	my $SchemaFile = sprintf "%s\/%s.desc.ref",$IFMXTOOLSREFRDIR,$DataBaseName ;
	if ( !(-r $SchemaFile ) || $ForceNewSchema ) {
		$status = describe_database ( $DataBaseName,$SchemaFile,"V" ) ;
	}

	open SCHEMAFILE,$SchemaFile or die "Cannot open Reference File $SchemaFile, exiting";
	@Schema = grep /^${TableName}\s+COLUMN\s+\w+/, <SCHEMAFILE>;
	close SCHEMAFILE ;
	return @Schema;
} # end sub list_table_columns


sub handle_table_columns {
my ( $DataBaseName,$TableName,$mode,$Prefix,$MaxLength,$PlaceHolders,$FilterExpression,$TableListPtr,$PrimaryKeyPtr,$ForeignKeyPtr ) = ( @_) ;
my @Result = {} ;
if ( !defined($ExcludeExpression)) {
	$ExcludeExpression="0aA1bB2cC##&" ;
}
%TableList = %$TableListPtr ;
%PrimaryKeys = %$PrimaryKeyPtr ;
%ForeignKeys = %$ForeignKeyPtr ;
	@TableColumns = list_table_columns ($DataBaseName,$TableName) ;
	$tbl=0;
	$slc=0;
	while(defined($TableColumns[$tbl]) ) {
		my @Line=split /\t/,$TableColumns[$tbl] ;
		if ( $FilterExpression =~ /nopkey/ ) {
			$pky=0;
			while(defined($PrimaryKeys{$TableName}->{PKEYS}[$pky]) ) {
				next BUILDLIST if ( $PrimaryKeys{$TableName}->{PKEYS}[$pky] eq $TableColumns[$tbl]) ;
				$pky++
			}
		}
		if ( $FilterExpression =~ /nofkey/ ) {
			next BUILDLIST if ( $Line[2] == 1 ) ;
		}
		if ( $FilterExpression =~ /nonoentry/  ) {
			next BUILDLIST if ( $Line[2] == 1 ) ;
		}
		if ( $FilterExpression =~ /noserial/  ) {
			next BUILDLIST if ( $Line[2] =~ /serial/i ) ;
		}
		if ( $FilterExpression =~ /noblob/  ) {
			next BUILDLIST if ( $Line[2] =~ /blob|text|byte/i ) ;
		}
		if ( $FilterExpression =~ /pkey/ && $FilterExpression !~ /nopkey/) {
			next BUILDLIST if ( $Line[2] == 0 ) ;
		}
		if ( $FilterExpression =~ /fkey/ &&  $FilterExpression !~ /nofkey/ ) {
			next BUILDLIST if ( $Line[2] == 0 ) ;
		}
		if ( $FilterExpression =~ /blob/  ) {
			next BUILDLIST if ( $Line[2] !~ /blob|text|byte/i ) ;
		}
		$SelectedColumns[$slc++] = $TableColumns[$tbl] ;
		$tbl++;	
	}
	# @SelectedColumns = grep (!/$ExcludeExpression/, @TableColumns);
   $ArraySize=$#SelectedColumns ;

	my $TempFile=sprintf "%s/%s.%s",$IFMXTOOLSTEMPDIR,$TableName,time();
	open FGLTMPFILE,">$TempFile" ;
	my $idx=0;
	if ( $mode =~ /list/ ) {
		if ( defined($Prefix) ) {
			$Prefix=sprintf "%s%s.",$Prefix,$TableName ;
			$PrefixNameLength=length($Prefix);
		} else {
			$Prefix=sprintf "" ;
			$PrefixNameLength=length($Prefix);
		}

		$linelength=0;
		while ( defined($SelectedColumns[$idx]) ) {
			my @Line=split /\t/,$SelectedColumns[$idx] ;
			if ( $idx < $ArraySize ) {
				$sep=", ";
			} else {
				$sep="" ;
			}
			if ( defined($PlaceHolders) ) {
				$linelength = $linelength + 1 + length($sep) ;
				if ( $linelength > $MaxLength ) {
					printf FGLTMPFILE "\",\n\"";
					$linelength = 1 + length($sep) ;
				}
				printf FGLTMPFILE "?%s",$sep;
			} else {
				$linelength = $linelength + length($Line[2]) + $PrefixNameLength + length($sep) ;
				if ( $linelength > $MaxLength ) {
					if ( $idx > 0 ) {
						printf FGLTMPFILE "\n";
					}
					$linelength = length($Line[2]) + $PrefixNameLength + length($sep) ;
				}
				printf FGLTMPFILE "%s%s%s",$Prefix,$Line[2],$sep;
			}
			$idx++ ;
		}
		if (defined($MaxLength) &&  !defined($Prefix) ) {
			printf FGLTMPFILE " ) \"\n" ;
		} else {
			printf FGLTMPFILE "\n" ;
		}
	} elsif ( $mode =~ /define/ ) {
		$idx=0;
		$linelength=0;
      if ( $mode =~ /record/ ) {
         printf FGLTMPFILE "DEFINE %s%s RECORD\n",$Prefix,$TableName;
      }
      while ( defined($SelectedColumns[$idx]) ) {
         chomp($SelectedColumns[$idx]);
         my @Line=split /\t/,$SelectedColumns[$idx] ;
			if ( $idx < $ArraySize ) {
				$sep= ",";
			} else {
				$sep = "" ;
			}
         if ( $mode =~ /record/ ) {
            printf FGLTMPFILE "\t%s LIKE %s.%s%s       # %s\n",$Line[2],$TableName,$Line[2],$sep,$Line[3];
         } else {
            printf FGLTMPFILE "DEFINE %s%s LIKE %s.%s%s       # %s\n",$Prefix,$Line[2],$TableName,$Line[2],$sep,$Line[3];
         }
			$idx++;
		}
		if ( $mode =~ /record/ ) {
			printf FGLTMPFILE "END RECORD\n",$Record,$TableName;
		}
	}
	close FGLTMPFILE;
	open FGLTMPFILE,$TempFile;
	my @Result=<FGLTMPFILE>;
	unlink ( $TempFile) ;
	return @Result ;

} # end sub handle_table_columns


sub define_column_names {
my ($DataBaseName ) = ( @_ );
my $Statement= sprintf "select tabname,colno,colname  from systables s, syscolumns c where s.tabid = c.tabid and s.tabid > 99";
(my $status,@ColDesc)=execute_select_statement ( $DataBaseName,$Statement) ; 
my $idx=0;
while ( defined($ColDesc[$idx] ) ) {
	my @Line=split('\|',$ColDesc[$idx]);
	$key=sprintf "%s:%d",$Line[0],$Line[1];
	$ColName{$key}->{COLNAME} = $Line[2] ;
	$idx++;
}
return %ColName ;
} # end sub define column_names

sub build_table_relationships_file {
my ($DataBaseName ) = ( @_ );
%ColNames = define_column_names($DataBaseName);
define_primary_keys_by_cnstr($DataBaseName,%ColNames) ;
define_foreign_keys_by_cnstr($DataBaseName,%ColNames) ;
define_all_keys_by_index($DataBaseName,%ColNames) ;
# if custom relationships have been saved, concatenate them
if ( defined ($TablesRelationshipSave) ) {
	open TBLRELSHIP,">>$TablesRelationshipFile" or die "cannot open tables relations reference file " . $TablesRelationshipFile ;
	open RELSHP_SAVE,"$TablesRelationshipSave" ;
	print TBLRELSHIP <RELSHP_SAVE> ;
	close ( TBLRELSHIP ) ;
}
} # end sub build_table_relationships_file 

sub define_primary_keys_by_cnstr {
my ( $DataBaseName, %ColNames) =@_;
$TablesRelationshipFile = sprintf "%s\/%s.relship.ref",$IFMXTOOLSREFRDIR,$DataBaseName ;
my $Suffix=cvt_TIS_DSF(time (),"yyyymd_hms") ;
# save manually input relationships + into a file if accident
if ( -r $TablesRelationshipFile ) {
	open TBLRELSHIP,"$TablesRelationshipFile" or die "cannot open tables relations reference file " . $TablesRelationshipFile ;
	@ManualRelationships = grep (!/\#index|\#\w+constraint/, <TBLRELSHIP>);
	if ( $#ManualRelationships > -1 ) {
		$TablesRelationshipSave = sprintf "%s\/%s.relship.%s",$IFMXTOOLSTEMPDIR,$DataBaseName,$Suffix ;
		open RELSHP_SAVE,">$TablesRelationshipSave" ;
		print RELSHP_SAVE @ManualRelationships  ;
		close (RELSHP_SAVE) ;
		printf "Custom relationships saved in %s\n",$TablesRelationshipSave;
	}
}
open TBLRELSHIP,">$TablesRelationshipFile" or die "cannot open tables relations reference file " . $TablesRelationshipFile ;
my $Statement="select C.constrtype,t.tabname,i.part1,i.part2,i.part3,i.part4,i.part5,i.part6,i.part7,i.part8,c.constrname " .
" from sysconstraints c, systables t, sysindexes i " . 
" where C.idxname = i.idxname and c.tabid = t.tabid and C.constrtype = \"P\"" ;
(my $status,@PrimaryKeys)=execute_select_statement ( $DataBaseName,$Statement) ; 
my $idx=0;
my @Line=();
my $key="" ;
while ( defined($PrimaryKeys[$idx]) ) {
	@Line=split ('\|',$PrimaryKeys[$idx] ) ;
	$table=$Line[1];
	$PKey="";
	for( $jdx=2;$jdx<10;$jdx++) {
		if ( $Line[$jdx] ne "0" ) {
			$key=sprintf "%s:%s",$table,$Line[$jdx];
			$PKey=sprintf "%s,%s",$PKey,$ColNames{$key}->{COLNAME} ;
		}
	}
	$PKey =~ s/^,//g ;
	printf TBLRELSHIP "P\|%s\|%s|#primaryconstraint\n", $table,$PKey;
	$idx++;
}	
close ( TBLRELSHIP ) ;
} # end sub define_primary_keys_by_cnstr 

sub define_foreign_keys_by_cnstr {
my ( $DataBaseName, %ColNames) =@_;
my @Line=();
$TablesRelationshipFile = sprintf "%s\/%s.relship.ref",$IFMXTOOLSREFRDIR,$DataBaseName ;
open TBLRELSHIP,">>$TablesRelationshipFile" or die "cannot open tables relations reference file " . $TablesRelationshipFile ;
# quelque chose de similaire.... perdu dans la bataille
$Statement = "select C.constrtype,t.tabname,i.part1,i.part2,i.part3,i.part4,i.part5,i.part6,i.part7,i.part8," .
"u.tabname,j.part1,j.part2,j.part3,j.part4,j.part5,j.part6,j.part7,j.part8 " .
" from sysreferences r,sysconstraints c,sysindexes i,systables t," .
"sysconstraints d,sysindexes j,systables u " .
" where r.constrid = c.constrid and C.idxname = i.idxname " .
" and c.tabid = t.tabid and r.primary = d.constrid " .
" and d.idxname = j.idxname and d.tabid = u.tabid " .
" and C.constrtype =  \"R\"" ;
($status,@ForeignKeys)=execute_select_statement ( $DataBaseName,$Statement) ; 
my $idx=0;
$key="";
my @Line=();
while ( defined($ForeignKeys[$idx]) ) {
	@Line=split ('\|',$ForeignKeys[$idx] ) ;
	$tableDetl=$Line[1];
	$FKey="";
	for( $jdx=2;$jdx<10;$jdx++) {
		if ( $Line[$jdx] ne "0" ) {
			$key=sprintf "%s:%s",$tableDetl,$Line[$jdx];
			$FKey=sprintf "%s,%s",$FKey,$ColNames{$key}->{COLNAME} ;
		}
	}
	$FKey =~ s/^,//g ;
	$PKey="";
	$tableMstr=$Line[10];
	for( $jdx=11;$jdx<19;$jdx++) {
		if ( $Line[$jdx] ne "0" ) {
			$key=sprintf "%s:%s",$tableMstr,$Line[$jdx];
			$PKey=sprintf "%s,%s",$PKey,$ColNames{$key}->{COLNAME} ;
		}
	}
	$PKey =~ s/^,//g ;
	printf TBLRELSHIP "R\|%s\|%s\|P\|%s\|%s|#referenceconstraint\n", $tableDetl,$FKey,$tableMstr,$PKey;
	$idx++;
}
$a=1;
close ( TBLRELSHIP ) ;
} # end sub define_foreign_keys_by_constr 

sub define_all_keys_by_index {
my ( $DataBaseName, %ColNames) =@_;
my $Suffix=cvt_TIS_DSF(time (),"yyyymd_hms") ;
$TablesRelationshipFile = sprintf "%s\/%s.relship.ref",$IFMXTOOLSREFRDIR,$DataBaseName ;
open TBLRELSHIP,">>$TablesRelationshipFile" or die "cannot open tables relations reference file " . $TablesRelationshipFile ;
my $Statement="select \"P\",t.tabname,i.part1,i.part2,i.part3,i.part4,i.part5,i.part6,i.part7,i.part8 " .
" from systables t, sysindexes i where i.tabid = t.tabid and i.idxtype = \"U\" and t.tabid > 99 " .
" UNION "  .
"select \"R\",t.tabname,i.part1,i.part2,i.part3,i.part4,i.part5,i.part6,i.part7,i.part8" .
" from sysindexes i,systables t " .
" where i.tabid = t.tabid and t.tabid > 99 and i.idxtype = \"D\"" .
" ORDER BY 1,3,4,5,6,7,8,9,10 " ;

(my $status,@AllKeys)=execute_select_statement ( $DataBaseName,$Statement) ; 

my $idx=0;
my @Line=();
my $key="" ;
my %Primarykeys = () ;
while ( defined($AllKeys[$idx]) ) {
	@Line=split ('\|',$AllKeys[$idx] ) ;
	$table=$Line[1];
	if ( $Line[0] eq "P" ) { 
		# primary key is stocked
		$PKey="";
		for( $jdx=2;$jdx<10;$jdx++) {
			if ( $Line[$jdx] ne "0" ) {
				$key=sprintf "%s:%s",$table,$Line[$jdx];
				$PKey=sprintf "%s,%s",$PKey,$ColNames{$key}->{COLNAME} ;
			}
		}
		$PKey =~ s/^,//g ;
		printf TBLRELSHIP "P\|%s\|%s|#indexunique\n", $table,$PKey;
	   # add this table as primary key for these index columns
	   push @{ $PrimaryKeys{$PKey} }  , $table ;
	} elsif ( $Line[0] eq "R" ) {
		$PKey="";
		$FKey="";
		for( $jdx=2;$jdx<9;$jdx++) {
			if ( $Line[$jdx] ne "0" ) {
				$colkey=sprintf "%s:%s",$table,$Line[$jdx];
				# test primary key = this key - last column
				$FKey=sprintf "%s%s,",$FKey,$ColNames{$colkey}->{COLNAME} ;
				$FKeyTest= $FKey;
				$FKeyTest =~ s/,$//g ;
				if ( defined ($PrimaryKeys{$FKeyTest}) ) {
					$kdx=0;
					while ( defined($PrimaryKeys{$FKeyTest}[$kdx]) ) {
						printf TBLRELSHIP "R\|%s\|%s\|P\|%s\|%s|#indexduplicate\n",$table,$FKeyTest,$PrimaryKeys{$FKeyTest}[$kdx],$FKeyTest ;
						$kdx++ ;
					}
				}	
			}
		}
	}
	$idx++;
}	
close ( TBLRELSHIP ) ;
return $SortFile;
} # end sub define_all_keys_by_index

sub ReadTablesRelationships {
my $DataBaseName=$_[0];
my $TablesRelationshipFile = sprintf "%s\/%s.relship.ref",$IFMXTOOLSREFRDIR,$DataBaseName ;
$linesep_save = $/ ;
$/ = "\n" ;
open TBLRELSHIP,"$TablesRelationshipFile" or die "cannot open tables relations reference file " . $TablesRelationshipFile ;
@SortedRelations = sort <TBLRELSHIP> ;
my %Relationships=();
my $rdx=0;
while ( defined($SortedRelations[$rdx])) {
	if ( $SortedRelations[$rdx] =~ /^P\|(\w+)\|([\w\,]*)\|\#/ ) {
		$table=$1;
		my @Pkey =  split ",",$2 ;
		# @{ $PrimaryKey{$table}} = @Pkey ;
		@{ $PrimaryKey{$table}->{PKEY}} = @Pkey ;
	} elsif ( $SortedRelations[$rdx] =~ /^R\|(\w+)\|([\w\,]*)\|P\|(\w+)\|([\w\,]*)/ ) {
		$DetlTable=$1;
		my @Fkey =  split ",",$2 ;
		$MstrTable=$3;
		$key=sprintf "%s:%s",$DetlTable,$MstrTable ;
		my @Pkey =  split ",",$4 ;
		$ForeignKey{$key}->{MASTERTBL} = $MstrTable ;
		$ForeignKey{$key}->{DETAILTBL} = $DetlTable ;
		@{ $ForeignKey{$key}->{FKEY}} = @Fkey ;
		@{ $ForeignKey{$key}->{PKEY}} = @Pkey ;
		$a=1;
	}
	$rdx++;
}
$/ = $linesep_save ;
return "OK",\%PrimaryKey,\%ForeignKey ;
} # end sub ReadTablesRelationships

sub get_column_desc {
my ( $DataBase,$table,$column ) = @_ ;
my $sep=$/ ;
$/ = "\n";
my $SchemaFile = sprintf "%s\/%s.desc.ref",$IFMXTOOLSREFRDIR,$DataBase ;
if ( !(-r $SchemaFile ) || $ForceNewSchema ) {
	$status = describe_database ( $DataBaseName,$SchemaFile,"V" ) ;
}
my $column_desc = "NotFound" ;
open SCHEMAFILE,$SchemaFile or die "Cannot open Reference File $SchemaFile, exiting";
while ( ($line=<SCHEMAFILE>) && $column_desc eq "NotFound" ) {
	if ( $line =~ /^(\w+)\s\w+\s(\w+)\s(.*)/ ) {
		if ( $1 eq $table && $2 eq $column ) {
			$column_desc=$3;
		}
	}
}
$/ = $sep ;
return $column_desc ;
} # end sub get_column_type

sub get_table_name {
my ( $Database,$column_name,@TablesList) = @_ ;
my $sep=$/ ;
$/ = "\n";
my $SchemaFile = sprintf "%s\/%s.desc.ref",$IFMXTOOLSREFRDIR,$Database ;
if ( !(-r $SchemaFile ) || $ForceNewSchema ) {
	$status = describe_database ( $Database,$SchemaFile,"V" ) ;
}
my $table_name = "NotFound" ;
my $tablesliststring = join ("|",@TablesList ) ;
open SCHEMAFILE,$SchemaFile or die "Cannot open Reference File $SchemaFile, exiting";
SCHEMA:while ( $line=<SCHEMAFILE>) {
	if ( $line =~ /^(\w+)\s\w+\s(\w+)\s(.*)/ ) {
		my $table=$1;
		my $column=$2;
		if ( $column eq $column_name && $table =~ /$tablesliststring/i ) {
			$table_name=$table;
			last ;
		}
	}
}
$/ = $sep ;
close ($SchemaFile) ;
return $table_name;
} # end sub get_table_name 
