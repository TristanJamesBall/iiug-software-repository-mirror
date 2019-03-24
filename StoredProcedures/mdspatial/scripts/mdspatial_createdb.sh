# MdSpatial DataBlade Database Creation Script
DBNAME=$1
DBNAME=${DBNAME:=mdspatial}


echo "Dropping database $DBNAME"
dbaccess -e - - << END_DROPDB
drop database $DBNAME;
END_DROPDB

echo "Re-creating database $DBNAME"
dbaccess -e - - <<END_CREATEDB
create database $DBNAME with log;
END_CREATEDB
