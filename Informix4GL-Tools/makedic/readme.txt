Subject: (makedic.4gl) Columns info for tables!
From: lesco@guate.net (Mario Estrada)
Newsgroups: comp.databases.informix
Date: 10 Oct 1996 14:33:27 -0400

This is a multi-part message in MIME format.

--------------47046CAB3449
Content-Type: text/plain; charset=us-ascii
Content-Transfer-Encoding: 7bit

Hi, this is the one containing the makedic.4gl, sorry i made a mistake,
 
 Somebody asked about obtaining information from tables, I as thinking
 if he wanted it for documentation pourpose like:
 
  <Put the Project Name here>    DICCTIONARY STRUCTURE
  <Put your company name here>
 

------------------------------------------------------------------------
 
      Entity: ALUXBOL            Type : TABLE
      Description:
        Sequence    ColName        ColType  Length  Scale   Allow Null
            1   numboleta           INTEGER       4    0        N
            2   codpersona          INTEGER       4    0        N
            3   calificacion        CHAR          1    0        N
 .
 .
 .
 
 If you want this type of documentation, here is a 4gl program i wrote
 2 years ago, i hope this help.(4gl attached as file makedic.4gl).
 
 I hope this help,
 
 Regards,
 
 --------------------------------------------------------------------
 Mario Estrada Rosa  | LESCO, S.A. (Guatemala City ,Central America)
   Systems Engineer  | lesco@guate.net
                     | Phone (502) 3318116
                     | Fax   (502) 3348447
                     |
                     | SISTECO, S.A.
                     | sisteco@guate.net
                     | Phone (502) 3340214
                     | Fax   (502) 3344835
                     | INFORMIX & SUN MicroSystems
                     | Support Department
 ---------------------------------------------------------------------

