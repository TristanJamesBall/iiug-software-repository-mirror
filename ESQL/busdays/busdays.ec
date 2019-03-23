/*
@(#)File:            $RCSfile: busdays.ec,v $
@(#)Version:         $Revision: 1.2 $
@(#)Last changed:    $Date: 1998/05/18 17:32:22 $
@(#)Purpose:         Calculate Business Days from Date
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1998
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#include <sqlhdr.h>	/* rdayofweek() */

typedef long Date;

/* Declaration should be in a header for use elsewhere! */
extern Date AddNBusinessDays(Date indate, int ndays);
extern Date AddNBusinessDaysHolidays(Date indate, int ndays);
extern int HolidaysBetween(Date d1, Date d2);

#ifndef lint
static const char rcs[] = "@(#)$Id: busdays.ec,v 1.2 1998/05/18 17:32:22 jleffler Exp $";
#endif

Date AddNBusinessDays(Date indate, int ndays)
{
	Date	outdate;
	int	residue;
	int	dw;

	if (ndays == 0)
		return indate;
	dw = rdayofweek(indate);
	if (ndays > 0)
	{
		outdate = indate + (ndays / 5) * 7;
		residue = ndays % 5;
		if (dw == 0)
		{
			outdate -= 2;
			dw = 5;
		}
		else if (dw == 6)
		{
			outdate -= 1;
			dw = 5;
		}
		outdate += residue;
		if (dw + residue > 5)
			outdate += 2;
	}
	else
	{
		ndays = -ndays;
		outdate = indate - (ndays / 5) * 7;
		residue = ndays % 5;
		if (dw == 0)
		{
			outdate += 1;
			dw = 1;
		}
		else if (dw == 6)
		{
			outdate += 2;
			dw = 1;
		}
		outdate -= residue;
		if (dw - residue < 1)
			outdate -= 2;
	}
	return outdate;
}

int HolidaysBetween(Date d1, Date d2)
{
	return 0;
}

Date AddNBusinessDaysHolidays(Date indate, int ndays)
{
	Date outdate = AddNBusinessDays(indate, ndays);
	int nhols;

	if (ndays > 0)
	{
		while ((nhols = HolidaysBetween(indate, outdate)) > 0)
		{
			indate = outdate;
			outdate = AddNBusinessDays(indate, nhols);
		}
	}
	else if (ndays < 0)
	{
		while ((nhols = HolidaysBetween(outdate, indate)) > 0)
		{
			indate = outdate;
			outdate = AddNBusinessDays(indate, -nhols);
		}
	}
	return outdate;
}

#ifdef TEST

#include <stdio.h>

int main(void)
{
	Date refdate = 34567;	/* Mon 22 Aug 1994 */
	Date curdate;
	Date nxtdate;
	int offset;
	int daynum;
	char buffer[60];
	char *pad;

	printf("Start Date     ");
	for (offset = -8; offset < 9; offset++)
		printf("  %-6d", offset);
	putchar('\n');

	for (daynum = 0; daynum < 7; daynum++)
	{
		curdate = refdate + daynum;
		rfmtdate(curdate, "ddd dd mmm yyyy", buffer);
		printf("%s", buffer);
		pad = ": ";
		for (offset = -8; offset < 9; offset++)
		{
			nxtdate = AddNBusinessDays(curdate, offset);
			rfmtdate(nxtdate, "ddd dd", buffer);
			printf("%s%s", pad, buffer);
			pad = ", ";
		}
		putchar('\n');
	}
	return 0;
}

#endif /* TEST */
