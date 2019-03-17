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
	if (length(db) == 0) db="DatabaseName";
}
/create table/{
        split($3, a, ".");
	printf "ul -u -c 1000 -d %s -q 'SELECT * FROM %-18.18s' -f %s.ul \n", db, a[2], a[2]; 
}
/CREATE TABLE/{
	printf "ul -u -c 1000 -d %s -q 'SELECT * FROM %-18.18s' -f %s.ul \n", db, $3, $3; 
}
