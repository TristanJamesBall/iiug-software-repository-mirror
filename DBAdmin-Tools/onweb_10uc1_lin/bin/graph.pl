#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use UI;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

use GD;

# 
&main();

1;
sub percent_bargraph {

    my $val = $_[0];
    my $max_height = 15;
    my $max_length = 100;
    my $image = new GD::Image($max_length, $max_height);

    my $white = $image->colorAllocate(255, 255, 255);
    my $blue = $image->colorAllocate(0, 0, 255);
    my $black = $image->colorAllocate(0, 0, 0);

    my @origin = (0, 0);

    my $polygon = new GD::Polygon;

    $polygon->addPt( @origin);
    $polygon->addPt($val, 0);
    $polygon->addPt($val, $max_height );
    $polygon->addPt( 0, $max_height);
    
    $image->filledPolygon($polygon, $blue);

    $polygon = new GD::Polygon;

    $polygon->addPt( @origin);
    $polygon->addPt($max_length - 1, 0);
    $polygon->addPt($max_length - 1, $max_height -1 );
    $polygon->addPt( 0, $max_height -1);
    
    $image->polygon($polygon, $black);
    
    print $image->gif;
}

sub main {

    my $type = param('type');
    my $val = param('val');
    print "Content-type: image/gif", "\n\n";

    if ($type eq "pctbar") {
	&percent_bargraph($val);
    }
    else {
	whinge($type);
    }
};



