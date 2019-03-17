:	"@(#)$Id: dbldfmt.tst,v 1.7 1997/09/03 20:50:19 johnl Exp $"
#
#	Test script to drive dbldfmt

data="dbldfmt.data"
trap 'rm -f $data.?; exit 1' 0 1 2 3 13 15

cat > $data.1 <<!
12345678901234567890
23456789012345678901
34567890123456789012
45678901234567890123
56789012345678901234
67890123456789012345
78901234567890123456
89012345678901234567
90123456789012345678
01234567890123456789
!

cat > $data.2 <<!
123456789012
234567890123
345678901234
45678901234523456789
567890123456
678901234567
789012345678
890123456789
901234567890
012345678901
!

cat > $data.3 <<!
1/2/97   2:34:56  abc
10/12/97 12:23:34 abc
!

cat > $data.4 <<!
Jan 30 1997 10:15PM
!

cat > $data.5 <<!
AbCdEfGhIjKlMnOpQrSt
bCdEfGhIjKlMnOpQrStA
CdEfGhIjKlMnOpQrStAb
!

trace(){
	echo "+ $*"
	"$@"
}

{

# usage
trace dbldfmt
# usage
trace dbldfmt -
# no -l option
trace dbldfmt --
# option -D requires an argument
trace dbldfmt -D
# option -P requires an argument
trace dbldfmt -P
# Print version information and exit
trace dbldfmt -V
# no -l option
trace dbldfmt -c const
# no argument for sub-option c
trace dbldfmt -f c
# no argument for sub-option c
trace dbldfmt -f c=
# line length not specified
trace dbldfmt -f c=\\\\,d=11-15.3 $data.1
# no argument for sub-option d
trace dbldfmt -f c=h,d=,r=
# no argument for sub-option r
trace dbldfmt -f c=h,d=11-15,r=
# invalid suboption g
trace dbldfmt -f c=h,g=,r=
# no argument for sub-option d
trace dbldfmt -f d=
# no argument for sub-option r
trace dbldfmt -f r=
# illegal option
trace dbldfmt -k
# -l option requires an argument
trace dbldfmt -l
# -l option requires a positive integer argument
trace dbldfmt -l -20
# no fields specified
trace dbldfmt -l 20
# Valid (read stdin, coming from /dev/null)
trace dbldfmt -l 20 -c const 
# Valid (read $data.1, produce same output line each time)
trace dbldfmt -l 20 -c const $data.1
# Valid (read stdin, coming from $data.1)
trace dbldfmt -l 20 -c const - < $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -d 1-10.4 $data.1
# extra data after decimal field specifier
trace dbldfmt -l 20 -d 1-10.4junk
# extra data after decimal field specifier
trace dbldfmt -l 20 -d 1-10junk
# extra data after decimal field specifier
trace dbldfmt -l 20 -d 1-4\\11=5-6/7-8 $data.1
# too many decimal places
trace dbldfmt -l 20 -d 1-8.9 $data.1
# extra data after decimal field specifier
trace dbldfmt -l 20 -d 1junk
# invalid range specifier
trace dbldfmt -l 20 -d junk
# octal value too big
trace dbldfmt -l 20 -f c='\112233'
# backslash must be follow by a character
trace dbldfmt -l 20 -f c=\\
# Valid (read $data.1)
trace dbldfmt -l 20 -f c=\\\\,d=11-15.3 $data.1
# backslash must be followed by a character
trace dbldfmt -l 20 -f c=abyssinia\\
# Valid (read $data.1)
trace dbldfmt -l 20 -f r=10- -r 1-3,11-13,-4,19- $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -f r=10-,c=@,r=1-3,c=@,d=11-16.3,c='\011\054\75',r=-4,c='\10',r=19- $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -f r=10-,c=@,r=1-3,c=@,d=11-16.3,c=@,r=-4,c='\10',r=19- $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -f r=10-,c=@,r=1-3,c=@,d=11-16.3,c=@,r=-4,c=@,r=19- $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -r 1-4/5-6/7-8 $data.1
# octal value too big
trace dbldfmt -l 20 -r 1-4\\11556
# Valid (read $data.1)
trace dbldfmt -l 20 -r 1-4\\11=5-6/7-8 $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -r 10- -r 1-3,11-13,-4,19- $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -r 12-15.16-17/18-19 $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -r 12-15.@@#@@16-17/18-19 $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -r 12-15/16-17/18-19 $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -r 12-15@@#@@16-17/18-19 $data.1
# Non-numeric range
trace dbldfmt -l 20 -r junk
# Non-numeric length
trace dbldfmt -l invalid
trace dbldfmt -l 20 -r -10 $data.2
trace dbldfmt -l 20 -d -10.3 $data.2
trace dbldfmt -l 12 -d -10.x $data.2
trace dbldfmt -l 12 -d -10.3 $data.2
trace dbldfmt -l 20 -f d=-10.3,c=@,r=1-3 $data.1
trace dbldfmt -l 20 -f d=-30.3 $data.1
trace dbldfmt -l 20 -f d=-10.3x $data.1
trace dbldfmt -l 20 -f d=-10.12 $data.1
# invalid character in decimal suboption
trace dbldfmt -l 20 -f d=-10x $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -f r=-10.3 $data.1
# invalid character in range suboption
trace dbldfmt -l 20 -f r=-10x $data.1
# Valid (read $data.1)
trace dbldfmt -l 20 -D '*' -P ',' -f d=-10.2 $data.1
# extra data after length specifier
trace dbldfmt -l 20x -D '*' -P ',' -f d=-10.2 $data.1

# time conversion  -- OK
trace dbldfmt -l 21 \
	-t r=1-8,i="%D",o="%Y-%m-%d" \
	-t r=1-17,i="%D%T",o="%Y-%m-%d %T" \
	-t r=1-17,i="%D%T",o="%Y-%m-%d %H:%M" \
	-t r=10-17,i="%T",o="%H:%M" \
	$data.3

# time conversion -- OK
trace dbldfmt -l 19 -t i="%b %d %Y %I:$RCSfile: dbldfmt.tst,v $p",o="%Y-%m-%d %H:%M",r=1-19 $data.4

# No value for suboption
trace dbldfmt -l 19 -t i=
# No value for suboption
trace dbldfmt -l 19 -t o=
# No value for suboption
trace dbldfmt -l 19 -t r=
# Non-numeric value for suboption
trace dbldfmt -l 19 -t r=x
# Extra data after range suboption
trace dbldfmt -l 19 -t r=-10x
# Decimal point not allowed in datetime suboption
trace dbldfmt -l 19 -t r=-10.4
# No % in input format
trace dbldfmt -l 19 -t i='abcde'
# No % in output format
trace dbldfmt -l 19 -t o='abcde'
# Double input format
trace dbldfmt -l 19 -t i='%M',i='%M'
# Double output format
trace dbldfmt -l 19 -t o='%M',o='%M'

trace dbldfmt -l 20 -f d=-10.x
trace dbldfmt -l 20 -f r=x

# Upper case and lower case ranges...
# Valid (read $data.5)
trace dbldfmt -l 20 -f r=1-,c=@,u=1-7,c=@,l=1-9,c=@ $data.5

} < /dev/null

rm $data.?
trap 0
