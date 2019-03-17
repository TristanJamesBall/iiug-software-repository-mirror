# Assumes that the input is a file named <databasename>.sql and uses the base 
# filename as the database name in the commands it generates.
#
# Also since there is a delivered utility named 'ul' on many UNIX systems if 
# you have that filter you should probably name ul.ec and the executable 
# something else and change the sprintf below.
#

BEGIN{
	pos=index(FILENAME, "." );
	db=substr( FILENAME, 1, (pos - 1) );
	if (length(db) == 0) db = "DatabaseName";
	intable=0;
	vallist="";
}
/create table/{
        split($3, a, ".");
	tabname = a[2];
	intable = 1;
	next;
}
/CREATE TABLE/{
	tabname = $3;
	intable = 1;
	next;
}
intable == 0 {
	next;
}
$1 ~ /\(/ {
	next;
}
$1 ~ /\)/ {
	cmd = sprintf( "ul -l -c 1000 -d %s -q 'INSERT INTO %-18.18s VALUES (%s)' -f %s.ul \n", db, tabname, vallist, tabname ); 
	print cmd;
	intable = 0;
	vallist = "";
	next;
}
intable == 1 {
	if (length(vallist) == 0) {
		vallist = "?";
	} else {
		vallist = vallist ", ?";
	}
	next;
}
