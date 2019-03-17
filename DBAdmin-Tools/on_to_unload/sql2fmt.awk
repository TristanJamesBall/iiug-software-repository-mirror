BEGIN{ start=0; intable = 0; }
/create table/ { intable = 1; next; }
/CREATE TABLE/ { intable = 1; start = 1; next; }
intable == 1 && $1 == "(" { start = 1; next; }
start == 1 && $1 == ");" { start = 0; intable = 0; next; }
start == 1 && $1 == ")" && $2 == "IN" {start = 0; intable = 0; next; }
start == 1 {
#  print $0;
  split ($2, b, "," );
  n=split( b[1], a, "[,()]" );
  if (n>2) {
    printf "%s %d %d\n", a[1], a[2], a[3];
  }else if (n>1) {
    printf "%s %d\n", a[1], a[2];
  } else {
    printf "%s\n", a[1];
  }
  n=split($0, c );
  if (c[n] == ");") { start = 0; intable = 0; }
}
{ next; }
