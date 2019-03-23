From: markj@informix.com (Mark Jeske(Chicago Consultan)t)
Newsgroups: comp.databases.informix
Message-ID: <1992Mar5.051017.17231@informix.com>
Date: 5 Mar 92 05:10:17 GMT
References: <1992Mar3.233906.8757@dbsm.oz.au>
Sender: news@informix.com (Usenet News)
Organization: Informix Software, Inc.
Subject: Re: INFORMIX schemas -> C header files
X-Informix-List-Id: <newsgate.856>

In article <1992Mar3.233906.8757@dbsm.oz.au> ralph@thor (Ralph Michael Gyoery) writes:
>Does anyone know of a public domain utility that will generate for me
>C header files from an INFORMIX database schema?.

The following is now posted into the public domain.  Please feel
free to email me any comments or bugs.  This program will generate
an esql/c template program with c structures for the database and
tables listed.  For example,

  $ esqlutil stores items customers

All output goes to standard out.

mark


mark jeske (informix consulting)
mark@infmx.com
708-699-5850
