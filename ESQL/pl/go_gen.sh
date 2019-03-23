#go_gen.sh
sed "s/SP_PROJECT_ID/$1/g" < generic.sql > $$.1
sed "s/SP_JOBNAME/$2/g" < $$.1 > $$.2
sed "s/SP_DELIMCHAR/$3/g" < $$.2 > $$.1
sed "s/SP_TABLE/$4/g" < $$.1 > $$.2
sed "s/SP_DATABASE/$5/g" < $$.2 > $$.1
mv $$.1 job.sql
rm $$.2
dbaccess onpload job.sql
echo "execute procedure $2()" | dbaccess onpload
