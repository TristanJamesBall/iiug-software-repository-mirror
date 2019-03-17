:	"@(#)$Id: mkversion.sh,v 1.10 1998/11/04 22:22:51 jleffler Exp $"
#
#	Poor Man's version of VC(1)

VERSION="14 (1998-11-04)"

sed -e "s%[:]SQLFMT:%SQLFMT Version $VERSION%" \
	-e "s%[:]PRODUCT:%SQLFMT Version $VERSION%" $*
