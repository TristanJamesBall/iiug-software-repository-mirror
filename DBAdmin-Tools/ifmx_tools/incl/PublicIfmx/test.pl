$time = time () ;
$TS = format_TIS( $time,"y-m-d H:M:S") ;
printf "Timestamp= %s\n",$TS ;


sub format_TIS {
my $TS_seconds=$_[0];
my $TS_format=$_[1];
($S, $M, $H, $d, $m, $y, $wd, $aj, $isdst) = localtime $TS_seconds;
$year = $y + 1900;
$day=$d;
$month=$m + 1;
$target_format = $TS_format ;
$target_format =~ s/yy/%4D/g;
$target_format =~ s/y/%02D/g;
$target_format =~ s/m/%02D/g;
$target_format =~ s/d/%02D/g;
$target_format =~ s/H/%02D/g;
$target_format =~ s/M/%02D/g;
$target_format =~ s/S/%02D/g;
$target_format =~ s/D/d/g;
if ( $TS_format =~ /y+(.*)m(.*)d(.*)H(.*)M(.*)S/ ) {
	( $sep1, $sep2, $sep3, $sep4, $sep5 ) = ( $1,$2,$3,$4,$5 ) ;
	eval ( sprintf $target_format,$year,$month,$day,$H,$M,$S );
} elsif ( $TS_format =~ /y+(.*)m(.*)d/ ) {
	( $sep1, $sep2 ) = ( $1,$2 ) ;
	eval ( $TS_DSF=sprintf $target_format,$year,$month,$day );
} elsif ( $TS_format =~ /d(.*)m(.*)y+(.*)H(.*)M(.*)S/ ) {
	( $sep1, $sep2, $sep3, $sep4, $sep5 ) = ( $1,$2,$3,$4,$5 ) ;
	eval ( $TS_DSF=sprintf $target_format,$day,$month,$year,$H,$M,$S ) ;
} elsif ( $TS_format =~ /d(.*)m(.*)y+/ ) {
	( $sep1, $sep2 ) = ( $1,$2 ) ;
	eval ( $TS_DSF=sprintf $target_format,$day,$month,$year) ;
} else {
	$TS_DSF="format not supported" ;
}
return $TS_DSF ;
} # end sub format_TIS

