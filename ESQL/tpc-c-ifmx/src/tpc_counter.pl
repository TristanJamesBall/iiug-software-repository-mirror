#!/usr/bin/perl
use Time::HiRes;
$intvl=6;
$cmd=sprintf "onstat -pr %d|",$intvl;
$IterationNum=0;
while ( 1 == 1 ) {
	open ONSTAT,$cmd ;
	while ( <ONSTAT> ) {
		if ( /IBM Informix Dynamic Server Version (.*) -- (.*) -- Up (.*) -- 7591332 Kbytes/) {
			$Version=$1;
			$Status=$2;
			$Uptime=$3;
		}
		if ( /^\s*\d+\s+\d+\s+\d+\s+\d+\s+\d+\s+\d+\s+\d+\s+(\d+)\s+\d+/ ) {
			$TS=time() ;
			if ( $IterationNum == 0 ) {
				$InitTime=$TS ;
				$InitCommitNum=$1;
				$LastCommitNum=$1;
				last ;
			} else {
				$CommitNum=$1;
				$CommitNumInElapsed=$CommitNum-$LastCommitNum;
				$Elapsed=$TS-$LastTime;
				$CumElapsed=$TS-$InitTime;
				$LastTime=$TS ;
				$LastCommitNum=$CommitNum ;
					# printf "%d %d / %d %d\n",$CommitNum,$Elapsed,$CumCommitNum,$CumElapsed ;
				printf "Current: %.3f Average: %.3f (%s)\n",($CommitNumInElapsed/$Elapsed*60)/2,(($CommitNum-$InitCommitNum)/$CumElapsed)/2*60,$Status ;
			}
			last;
		}
	}
	$IterationNum++ ;
	#sleep $intvl;
}
