#!/usr/local/bin/perl
#
# Process alarms from INFORMIX IDS
#
# $Id: alarm.pl,v 1.1 1999/08/14 15:59:01 clay Exp $
#
# Copyright (C) 1999, SKECHERS USA, Inc.
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA
#

use Config;
use Net::SNPP;

my $backup_cmd       = "onbar -l";
my $exit_status      = 0;
my $event_severity   = $ARGV[0];
my $event_class      = $ARGV[1];
my $event_msg        = $ARGV[2];
my $event_add_text   = $ARGV[3];
my $event_file       = $ARGV[4];
my $informix_server  = $ENV{'INFORMIXSERVER'}
my $hostname         = $Config{'myhostname'};

my %severity = (
    "3" => "Attention",
    "4" => "Emergency",
    "5" => "Fatal",
);


if ($event_class == 23) {
    `$backup_cmd 2>&1 >> /dev/null`;
    $exit_status = $?;
}

if ($event_severity > 2) {
    $snpp = Net::SNPP->new('pecos.nextel.com');
    $snpp->send( Pager   => 8005551212,
      Message => "$severity{$event_severity}: $hostname $informix_server
$event_msg"
        ) or die $snpp->message;
    $exit_status = 1;
    $snpp->quit;
}

exit $exit_status;
