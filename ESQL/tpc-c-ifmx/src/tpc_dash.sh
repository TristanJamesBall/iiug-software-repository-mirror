intvl=6
itrfactor=`expr 60 / $intvl`
onstat -pr  | awk -v intvl=$intvl ' \
BEGIN {CumTime=0 } NF == 9 && $1 !~ /^isam/ { if ( CumTime == 0 ) {  InitCommitNum=$8;PrvCommitNUm=$8;CumTime += intvl;next} ;\
CommitNum=$8-PrvCommitNUm ;TpCm=(CommitNum*(60/intvl))/2 ; \
CumCommitNum=$8-InitCommitNum ; CumTime += intvl ; tpCmCum = (CumCommitNum/CumTime)*60 ; \
print CommitNum ;
printf ("%.3f tpCm   Avg %.3f tpCm\n", TpCm,tpCmCum);PrvCommitNUm=$8; } '
