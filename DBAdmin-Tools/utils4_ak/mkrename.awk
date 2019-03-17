BEGIN {
	Extend="_o";
}
/create table/{
        split($3, a, ".");
	printf "rename table %s to %s%s;\n", a[2], a[2], Extend; 
}
/CREATE TABLE/{
	printf "rename table %s to %s%s;\n", $3, $3, Extend; 
}
