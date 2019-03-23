From: bergquis@gdc.com (Brett Bergquist)
Date: Fri, 29 Apr 1994 11:26:01 GMT
Newsgroups: comp.databases.informix

Here is a script that we use here to fix some of the problems with the
ESQL/C preprocessor.  As an added benifit, this script first preprocesses
the ESQL/C file through the C preprocessor.  This allows us to use all of
the C preprocessor capabilities such within our ESQL/C file, not just the
limited ones the the ESQL/C preprocessor provides.

This script works for us.  If it also works for anyone else, great.


Brett M. Bergquist, Principal Engineer | "Remind me" ... "to write an
General DataComm, Inc.,                | "article on the compulsive reading
Middlebury, CT 06762                   | of news." - Stranger in a Strange Land
Email: bergquis@gdc.com		Voice: (203) 758-1811 ext. 7635
