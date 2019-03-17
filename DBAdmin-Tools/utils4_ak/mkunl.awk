/create table/{
        split($3, a, ".");
	printf "unload to %s.unl select * from %s;\n", a[2], a[2]; 
}
/CREATE TABLE/{
	printf "unload to %s.unl select * from %s;\n", $3, $3; 
}
