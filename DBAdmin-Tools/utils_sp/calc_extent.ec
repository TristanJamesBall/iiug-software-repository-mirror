/*
 * calc_extent.ec
 *
 * Calculates table size for tables needed for allocation of intial EXTENT 
 * SIZE and NEXT EXTENT sizes. Also calculates the upper limit on the number 
 * of extents for the table. Outputs recommended EXTENT SIZE and NEXT EXTENT,
 * TBLSpace * 1.2 and TBLSpace * 0.6 respectively.
 *
 */
#include <stdio.h>
#include <math.h>

#define KPERPAGE 2


main(argc, argv)
int argc;
char *argv[];
{
   $char p_dbname[19], p_tabname[19], p_idxtype[2];
   $long int p_ncols, p_nindexes, p_nrows, p_tabid, p_rowsize;
   $long int p_part1, p_part2, p_part3, p_part4, p_part5, p_part6,
	     p_part7, p_part8, p_part9, p_part10, p_part11, p_part12,
	     p_part13, p_part14, p_part15, p_part16;
   $long int p_colno, p_collength, p_coltype, p_colmin, p_colmax,
	     p_estrows;
   $float p_pctuniq;
   $int p_varlen, i, j;
   long int p_pagesize, p_colspace, p_ixspace, p_ixparts, p_extspace,
	    p_numextents, p_pageuse, p_homerow, p_expages,
	    p_spcneeded, p_overpage, p_datrows, p_datpages, p_entsize,
	    p_pagents, p_leaves, p_branches, p_keysize, p_fextsize,
	    p_nextsize; 
   long int p_colarr[16];
   float p_defpct;

   printf("********************************************\n");
   printf("*                                          *\n");
   printf("* TBLSpace requirements calculator         *\n");
   printf("* version 1.0                              *\n");
   printf("*                                          *\n");
   printf("********************************************\n");
   if (argc != 2)
   {
      printf("Usage: calc_extent -i|-s|-d\n");
      printf("       -i - interactive mode\n");
      printf("       -s - silent mode using defaults\n");
      printf("       -d - get inputs from database table\n");
      printf("               tblspcdat\n");
      printf("                  tabname CHAR(18)\n");
      printf("                  estrows INTEGER\n");
      printf("                  idxuniqlvl FLOAT\n");
      exit(1);
   }
   printf("Enter database name: ");
   scanf("%s", p_dbname);
   $DATABASE $p_dbname;
   if (sqlca.sqlcode != 0)
   {
      printf("Cant stat database %s\n", p_dbname);
      exit(1);
   }
   p_pagesize = KPERPAGE * 1024;
   p_pageuse = p_pagesize - 28;
   printf("Enter table name (wildcards allowed): ");
   scanf("%s", p_tabname);
   $DECLARE q_tables CURSOR FOR
      SELECT tabid, tabname, ncols, nindexes, nrows, rowsize 
      FROM systables
      WHERE tabid >= 100
      AND tabtype = "T"
      AND tabname MATCHES $p_tabname;
   $OPEN q_tables;
   for (;;)
   {
      $FETCH q_tables INTO $p_tabid, $p_tabname, $p_ncols, 
	 $p_nindexes, $p_nrows, $p_rowsize;
      if (sqlca.sqlcode == 100) break;
      p_colspace = 4 * p_ncols;
      p_ixspace = 12 * p_nindexes;
      $DECLARE q_indexes CURSOR FOR 
	 SELECT idxtype, part1, part2, part3, part4, part5, part6, part7,
	    part8, part9, part10, part11, part12, part13, part14,
	    part15, part16
	    FROM sysindexes
	    WHERE tabid = $p_tabid;
      $OPEN q_indexes;
      p_ixparts = 0;
      p_keysize = 0;
      p_pctuniq = 0.0;
      j = 0;
      for (;;)
      {
	 $FETCH q_indexes INTO $p_idxtype, $p_part1, $p_part2, $p_part3, 
	    $p_part4, $p_part5, $p_part6, $p_part7, $p_part8, $p_part9, 
	    $p_part10, $p_part11, $p_part12, $p_part13, $p_part14, 
	    $p_part15, $p_part16;
	 if (sqlca.sqlcode == 100) break;
	 j++;
	 if (strncmp(p_idxtype, "U", 1) == 0) p_pctuniq += 1.0;
	 p_colarr[1] = p_part1;
	 p_colarr[2] = p_part2;
	 p_colarr[3] = p_part3;
	 p_colarr[4] = p_part4;
	 p_colarr[5] = p_part5;
	 p_colarr[6] = p_part6;
	 p_colarr[7] = p_part7;
	 p_colarr[8] = p_part8;
	 p_colarr[9] = p_part9;
	 p_colarr[10] = p_part10;
	 p_colarr[11] = p_part11;
	 p_colarr[12] = p_part12;
	 p_colarr[13] = p_part13;
	 p_colarr[14] = p_part14;
	 p_colarr[15] = p_part15;
	 p_colarr[16] = p_part16;
	 for (i = 1; i <= 16; i++)
	 {
	    if (p_colarr[i] > 0) 
	    {
	       p_ixparts++;
	       p_colno = p_colarr[i];
	       $SELECT coltype, collength, colmin, colmax
		  INTO $p_coltype, $p_collength, $p_colmin, $p_colmax
		  FROM syscolumns
		  WHERE colno = $p_colno
		  AND tabid = $p_tabid;
	       if (p_coltype == 0) p_keysize += p_collength;
	       if (p_coltype == 1) p_keysize += sizeof(short);
	       if (p_coltype == 2) p_keysize += sizeof(int);
	       if (p_coltype == 3) p_keysize += sizeof(double);
	       if (p_coltype == 4) p_keysize += sizeof(int);
	       if (p_coltype == 5) p_keysize += 1 + (p_collength/512);
	       if (p_coltype == 6) p_keysize += sizeof(int);
	       if (p_coltype == 7) p_keysize += 8;
	       if (p_coltype == 8) p_keysize += 1 + (p_collength/512);
	       if (p_coltype == 10) p_keysize += 56;
	       if (p_coltype == 11) p_keysize += 56;
	       if (p_coltype == 12) p_keysize += p_collength / 256;
	       if (p_coltype == 13) p_keysize += 256;
	       if (p_coltype == 14) p_keysize += 56;
	    }
	 }
      }
      $CLOSE q_indexes;
      if (j == 0) 
      {
	 p_pctuniq = 1.0;
      }
      else 
      {
	 p_pctuniq /= j;
      }
      p_ixparts = p_ixparts * 4;
      p_extspace = p_pagesize - (p_colspace + p_ixspace + p_ixparts + 84);
      p_numextents = p_extspace / 8;
      printf("\nTable: %s\n", p_tabname);
      printf("=========================\n");
      /*
       * Data pages calculation
       */
      if (strncmp(argv[1], "-i", 2) == 0)      /* Interactive mode */
      {
         printf("Enter estimated number of rows for table %s (%d): ", 
	    p_tabname, p_nrows);
         scanf("%ld", &p_estrows);
      }
      if (strncmp(argv[1], "-d", 2) == 0)      /* Table mode */
      {
	 $SELECT estrows INTO $p_estrows
	     FROM tblspcdat
	     WHERE tabname = $p_tabname;
	 if (sqlca.sqlcode == 100) continue;
      }
      if (strncmp(argv[1], "-s", 2) == 0)      /* Silent mode */
      {
	 p_estrows = p_nrows;
      }
      if (p_rowsize <= p_pageuse) 
      {
	 p_homerow = p_rowsize;
	 p_overpage = 0;
      }
      else 
      {
	 p_homerow = 4 + (p_rowsize % p_pageuse);
	 p_overpage = p_rowsize / p_pageuse;
      }
      p_datrows = p_pageuse / p_homerow;
      if (p_datrows > 255) p_datrows = 255;
      p_datpages = (p_estrows / p_datrows) + 1;
      p_expages = p_estrows * p_overpage;
      p_spcneeded = p_datpages + p_expages;
      /*
       * Index pages calculation
       */
      if (strncmp(argv[1], "-i", 2) == 0)       /* Interactive mode */
      {
         printf("Estimate uniqueness of index (0=dups to 1=uniq) default %3.1f: ",
	    p_pctuniq);   
         scanf("%f", &p_pctuniq);
      }
      if (strncmp(argv[1], "-d", 2) == 0)      /* Table mode */
      {
	 $SELECT idxuniqlvl INTO $p_pctuniq
	     FROM tblspcdat
	     WHERE tabname = $p_tabname;
	 if (sqlca.sqlcode == 100) continue;
      }
      p_entsize = (p_keysize * p_pctuniq) + 4;
      p_pagents = p_pageuse / p_entsize;
      p_leaves = (p_estrows / p_pagents) + 1;
      p_branches = (p_leaves / p_pagents) + 1;
      p_spcneeded += p_leaves + p_branches;
      p_fextsize = p_spcneeded * 1.2;
      p_nextsize = p_spcneeded * 0.6;

      printf(">> Estimated TBLSpace needed       = %d pages\n", p_spcneeded);
      printf(">> Recommended EXTENT SIZE         = %d pages\n", p_fextsize);
      printf(">> Recommended NEXT EXTENT         = %d pages\n", p_nextsize);
      printf(">> Total number of extents allowed = %d extents\n", p_numextents);
   }
   $CLOSE q_tables;
}
