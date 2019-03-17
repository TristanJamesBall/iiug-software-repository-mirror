/create table/{ 
	if ( $3 == "*.*" ) {
		split($3, a, ".");
		printf "drop table %s;\n", a[2]; 
	} else	{
		printf "drop table %s;\n", $3; 
	}
}
/CREATE TABLE/{ 
	if ( $3 == "*.*" ) {
		split($3, a, ".");
		printf "drop table %s;\n", a[2]; 
	} else	{
		printf "drop table %s;\n", $3; 
	}
}
