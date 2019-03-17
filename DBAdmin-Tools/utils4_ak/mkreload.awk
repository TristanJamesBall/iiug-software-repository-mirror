/create table/{ 
	split($3, a, ".");
	printf "delete from %s;\n", a[2]; 
	printf "load from %s.unl insert into %s;\n", a[2], a[2]; 
}
/CREATE TABLE/{ 
	printf "delete from %s;\n", $3; 
	printf "load from %s.unl insert into %s;\n", $3, $3; 
}
