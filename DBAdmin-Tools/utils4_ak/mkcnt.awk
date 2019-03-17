/CREATE TABLE/{
	printf "select \"%s\", count(*) from %s;\n", $3, $3; 
}
/create table/{
        split($3, a, ".");
	printf "select \"%s\", count(*) from %s;\n", a[2], a[2]; 
}
