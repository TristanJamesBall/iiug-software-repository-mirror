use Getopt::Long;
use File::Basename;
use File::Spec;

if (!GetOptions(
	"database=s"=>\$DatabaseName,
	"outdir=s"=>\$OutDir,
) ) {
	$a=1;
} 

$SchemaFile=sprintf "%s/%s.sql0",$TempDir,$DatabaseName;
$OutFile=sprintf "%s/%s.sql",$OutDir,$DatabaseName;
open OUTFILE,">",$OutFile or die "Cannot open " . $OutFile ;
my $command=sprintf "dbschema -d %s -ss |",$DatabaseName;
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
	}
	print OUTFILE $_ ;
	printf STDOUT "." ;
	flush STDOUT;
}
printf STDOUT "\nDbschema file is available at %s\n",$OutFile;
