#! /usr/bin/ksh

if [[ $# -eq 0 ]]; then
    echo "$0 schemafile  mapfile "
    echo ""
    echo "   Map file: One line per mapped dbspace name"
    echo "source_dbspace target_dbspace"
    exit 1
fi
SCHEMAFILE=$1
MAPFILE=$2
echo "Schema: $SCHEMAFILE, Map: $MAPFILE"
ls -l $MAPFILE $SCHEMAFILE


if [[ $( which gawk|fgrep -v 'no gawk in' ) = *gawk ]]; then
	AWKER=gawk
elif [[ $( which nawk|fgrep -v 'no nawk in' ) = *nawk ]]; then
	AWKER=nawk
else
	AWKER=awk
fi
echo "AWKER set to: $AWKER"

cp $SCHEMAFILE ${SCHEMAFILE}.hld
if [[ ! -f $MAPFILE ]]; then
    echo "dbspace-file ($MAPFILE) not found|"
    exit 1
fi

$AWKER '/^#/{next};
	{
	    if (NF == 2) {
		printf "s/ IN %s / IN %s /g\n", $1, $2;
		printf "s/ IN %s;/ IN %s;/g\n", $1, $2;
		printf "s/ IN %s,/ IN %s,/g\n", $1, $2;
		printf "s/ IN %s$/ IN %s/g\n", $1, $2;
		printf "/ STORE IN (.*[, ]%s[, ].*)/s/([, ])(%s)([, ])/\\1%s\\3/g\n", $1, $1, $2;
		printf "/ STORE IN ( %s[, ].*)/s/( )(%s)([, ])/\\1%s\\3/g\n", $1, $1, $2;
		printf "/ STORE IN (.*,%s )/s/(,)(%s)( )/\\1%s\\3/g\n", $1, $1, $2;
	    }
	    if (NF == 3 && $3 == "D") {
		printf "/ USING .* /!s/ IN %s / IN %s /g\n", $1, $2;
		printf "/ USING .* /!s/ IN %s;/ IN %s;/g\n", $1, $2;
		printf "/ USING .* /!s/ IN %s,/ IN %s,/g\n", $1, $2;
		printf "/ USING .* /!s/ IN %s$/ IN %s/g\n", $1, $2;
		printf "/ STORE IN (.*[, ]%s[, ].*)/s/([, ])(%s)([, ])/\\1%s\\3/g\n", $1, $1, $2;
		printf "/ STORE IN ( %s[, ].*)/s/( )(%s)([, ])/\\1%s\\3/g\n", $1, $1, $2;
		printf "/ STORE IN (.*,%s )/s/(,)(%s)( )/\\1%s\\3/g\n", $1, $1, $2;
	    }
	    if (NF == 3 && $3 == "I") {
		printf "/ USING .* /s/ IN %s / IN %s /g\n", $1, $2;
		printf "/ USING .* /s/ IN %s;/ IN %s;/g\n", $1, $2;
	    }
	    if (NF == 3 && $3 == "B") {
		# Blobspace mapping
		printf "s/ IN %s,/ IN %s /g\n", $1, $2;
		printf "s/ IN %s$/ IN %s /g\n", $1, $2;
	    }
	    if (NF == 3 && $3 == "S") {
		# Smartblob mapping
		printf "s/ IN ( %s )/ IN ( %s )/g\n", $1, $2;
	    }
	}' <$MAPFILE >${MAPFILE}.sed
echo '/^\*\*\*/d' >>${MAPFILE}.sed  # Remove dbexport marker.
sed -r -f ${MAPFILE}.sed ${SCHEMAFILE}.hld >${SCHEMAFILE}.mapped
