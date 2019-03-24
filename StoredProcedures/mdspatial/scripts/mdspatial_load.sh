# MdSpatial Blade Type and Method Installation Script
DBNAME=$1
DBNAME=${DBNAME:=mdspatial}


echo "Cleaning up previous tmp files..."
/bin/rm -f /tmp/$DBNAME.*.out

echo "Loading Opague Types - check /tmp/$DBANAME.ot.out for errors"
dbaccess -e $DBNAME mdspatial_types.sql 1> /tmp/$DBNAME.ot.out 2>&1

echo "Loading Rtree OP Class Fcts - check /tmp/$DBANAME.opcm.out for errors"
dbaccess -e $DBNAME mdspatial_opclass_methods.sql 1> /tmp/$DBNAME.opcm.out 2>&1
