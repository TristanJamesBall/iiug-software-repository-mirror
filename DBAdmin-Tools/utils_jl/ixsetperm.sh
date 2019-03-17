:	"@(#)$Id: ixsetperm.sh,v 1.3 1996/08/27 16:45:19 johnl Exp $"
#
#	Generate script to set permissions on Informix software

tmp=${TMPDIR:-/tmp}/ixsp.$$
status=1
trap 'rm -f $tmp.?; exit $status' 0 1 2 3 13 15

cd ${INFORMIXDIR:=/usr/informix}

sed -e 's/#.*//' \
	-e '/^[ 	]*$/d' \
	-e '/^PRODUCT[ 	]/d' \
	-e '/^NAME[ 	]/d' \
	-e 's/[ 	][ 	]*$//' \
	-e 's/[ 	][ 	]*/ /g' \
	${*:-etc/*files} |
cut -d' ' -f1-4 |
sort -u +0 -1 |
tee $tmp.1 |
sed 's/[ 	].*//' |
xargs fl -LD -nogQ 2>/dev/null > $tmp.2

join $tmp.1 $tmp.2 |
while read file std_owner std_group std_perms act_owner act_group act_perms
do
	if [ $act_owner != $std_owner ]
	then echo chown $std_owner $file
	fi
	if [ $act_group != $std_group ]
	then echo chgrp $std_group $file
	fi
	if [ $act_perms -ne $std_perms ]
	then echo chmod $std_perms $file
	fi
done |
sort |
nawk '#
function print_cmd(cmd, arg, list,    array, n, i) {
	if (length(list) < 128)
		print cmd " " arg " " list;
	else
	{
		n = split(list, array)
		print "xargs " cmd " " arg " <<!";
		for (i = 1; i < n; i++)
			print array[i];
		print "!"
	}
}
{
	if ($1 != save_cmd)
	{
		if (save_cmd != "")
			print_cmd(save_cmd, save_arg, files);
		save_cmd = $1;
		save_arg = $2;
		files = "";
	}
	else if ($2 != save_arg)
	{
		print_cmd(save_cmd, save_arg, files);
		save_arg = $2;
		files = "";
	}
	files = files " " $3
}
END	{
	if (files != "")
		print_cmd(save_cmd, save_arg, files);
}
#'

status=0
