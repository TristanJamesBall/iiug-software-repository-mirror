:	"@(#)$Id: ixchkperm.sh,v 1.3 1996/08/27 16:56:43 johnl Exp $"
#
#	Check permissions on Informix software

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
	then echo "$file: actual owner $act_owner != official owner $std_owner"
	fi
	if [ $act_group != $std_group ]
	then echo "$file: actual group $act_group != official group $std_group"
	fi
	if [ $act_perms -ne $std_perms ]
	then echo "$file: actual perms $act_perms != official perms $std_perms"
	fi
done

status=0
