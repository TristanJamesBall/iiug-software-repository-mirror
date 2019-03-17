/create table/{ 
	split($3, a, ".");
	printf "load from %s.unl insert into %s;\n", a[2], a[2]; 
}
/CREATE TABLE/{ 
	printf "load from %s.unl insert into %s;\n", $3, $3; 
}
