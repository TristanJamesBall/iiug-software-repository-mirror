BEGIN{
	state=0;
	RemoteServer="remote";
}
FNR==1{
        pos=index(FILENAME, "." );
        database = substr( FILENAME, 1, (pos - 1) );
}
$1=="create" && $2=="table" {
        tablename = $3
	printf "drop table %s;\n", tablename; 
	state = 1;
}
$1=="CREATE" && $2=="TABLE" {
        tablename = $3
	printf "drop table %s;\n", tablename; 
	state = 1;
}
state==1 && $1==")" {
	state=2;
	print $0; 
	next;
}
state==2 {
	printf "insert into %s select * from %s@%s:%s;\n", 
		tablename, database, RemoteServer, tablename; 
	state=0; 
}
{
	print $0;
}
