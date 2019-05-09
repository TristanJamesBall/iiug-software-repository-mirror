use Getopt::Long;
use File::Basename;
use File::Spec;

if (!GetOptions(
	"database=s"=>\$DatabaseName,
	"table=s"=>\$TableName,
	"ss"=>\$SSOption,
	"outdir=s"=>\$OutDir,
) ) {
	$a=1;
} 

$SchemaFile=sprintf "%s/%s.sql0",$TempDir,$DatabaseName;
if (!defined($OutDir)) {
	*OUTPUT = *STDOUT ;
} else {
	if (defined($TableName)) {
		$OutFile=sprintf "%s/%s.%s.sql",$OutDir,$DatabaseName,$TableName;
	} else {
		$OutFile=sprintf "%s/%s.sql",$OutDir,$DatabaseName;
	}
	open OUTPUT,">",$OutFile or die "Cannot open " . $OutFile ;
}

my $command=sprintf "dbschema -d %s ",$DatabaseName;
if (defined($TableName)) {
	$command = sprintf "%s -t %s ",$command,$TableName;
}
if (defined($SOption)) {
	$command = sprintf "%s -ss",$command;
}

$command = $command . "|";

$/=';';
open DBSCHEMA,$command;
while ( <DBSCHEMA> ) {
	if ( $_ =~ /create.*index.*\n.*;$/sm ) {
		$_ =~ s/\n//gsm ;
		$_ =~ s/;/;\n/gsm ;
		$_ =~ s/\s{2,}/ /gsm ;
		$_ =~ s/\s+,/,/gsm ;
		$_ =~ s/,\s+/,/gsm ;
		$_ =~ s/\s+\././gsm ;
	} elsif ( $_ =~ /alter.*primary.*key.*\n.*;$/sm ) {
		$_ =~ s/\n//gsm ;
		$_ =~ s/;/;\n/gsm ;
		$_ =~ s/\s{2,}/ /gsm ;
		$_ =~ s/\s+,/,/gsm ;
		$_ =~ s/,\s+/,/gsm ;
		$_ =~ s/\s+\././gsm ;
	} elsif ( $_ =~ /alter.*foreign.*key.*\n.*;$/sm ) {
		$_ =~ s/\n//gsm ;
		$_ =~ s/;/;\n/gsm ;
		$_ =~ s/\s{2,}/ /gsm ;
		$_ =~ s/\s+,/,/gsm ;
		$_ =~ s/,\s+/,/gsm ;
		$_ =~ s/\s+\././gsm ;
	} else {
		$_ =~ s/;/;\n/gsm ;
	}

	printf OUTPUT "%s",$_ ;
	if (defined($OutDir)) {
		printf STDOUT "." ;
		flush STDOUT;
	}
}
if (defined($OutDir)) {
	printf STDOUT "\nDbschema file is available at %s\n",$OutFile;
}
