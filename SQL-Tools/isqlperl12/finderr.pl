# $Id: finderr.pl,v 1.6 1993/12/08 19:52:38 bill Exp $
# much Much *MUCH* <<<MUCH>>> faster finderr - pilfered from look.pl

sub finderr {
    local($errmsg) = @_;
    local($errno) = (int($errmsg));
    local($errtxt) = ('');
    local($INFORMIXDIR);

    $INFORMIXDIR = $ENV{INFORMIXDIR} || '/usr/informix';

    if (open(ERRMSGTXT, "$INFORMIXDIR/msg/errmsg.txt")) {
	local($/) = ("\n\n");
	local($max,$min,$mid,$_);
	$max = (stat(ERRMSGTXT))[7];
    SEEK: while ($max - $min > 1) {
	    $mid = int(($max + $min) / 2);
	    seek(ERRMSGTXT, $mid, 0);
	    $_ = <ERRMSGTXT> if $mid;
	    while (<ERRMSGTXT>) {
		($num) = split("\t");
		if ($num =~ /^(-?\d+)$/) {
		    if ($errno < $1) {
			$min = $mid;
			next SEEK;
		    } elsif ($errno > $1) {
			$max = $mid;
			next SEEK;
		    } else {
			$errtxt .= $_;
			while (<ERRMSGTXT>) {
			    last if /^-?\d+\t/;
			    $errtxt .= $_;
			}
			last SEEK;
		    }
		}
	    }
	}

	close(ERRMSGTXT);
    }
    $errtxt = "$errmsg\n\nError number $errno not found\n" unless $errtxt;
    $errtxt;
}

1;
