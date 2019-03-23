/*
@(#)File:            ivconv.ec
@(#)Version:         1.4
@(#)Last changed:    97/05/21
@(#)Purpose:         Convert interval to decimal values
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1997
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#include <assert.h>
#include "ivconv.h"

#ifndef lint
static const char sccs[] = "@(#)ivconv.ec	1.4 97/05/21";
#endif

/*
** Convert a very large interval into a number of seconds.
**
** The basic conversion overflows if there are more than 1.0E9 seconds in
** the interval, which corresponds to 11574 days, or over 31 years.  The
** function iv_extra_seconds() caters for the overflow by calculating the
** number of whole days in the interval, multiplying that by 86400
** (24*60*60), and then calculating the number of seconds in the non-DAY
** portion of the interval.  This is incredibly messy, which is why it is
** only done if the initial conversion attempt fails.
*/
static int iv_extra_seconds(intrvl_t *iv, dec_t *result)
{
	intrvl_t i1;
	intrvl_t i2;
	int rc;
	dec_t t1;
	dec_t t2;

	/* Convert input interval to INTERVAL DAY(9) to DAY */
	i1.in_qual = TU_IENCODE(9, TU_DAY, TU_DAY);
	rc = invextend(iv, &i1);
	assert(rc == 0);
	/* 1000000 - Divisor to convert INTERVAL DAY TO DAY to number of days */
	/*   86400 - Multiplier to convert days to seconds */
	/* Hence composite multiplier is 0.086400 */
	rc = deccvasc("0.086400", sizeof("0.086400") - 1, &t1);
	assert(rc == 0);
	rc = decmul(&i1.in_dec, &t1, &t2);
	assert(rc == 0);
	/* t2 contains the number of seconds due to the number of days */
	/* Deduce interval corresponding to iv - i1 */
	rc = decsub(&iv->in_dec, &i1.in_dec, &i1.in_dec);
	assert(rc == 0);
	i1.in_qual = TU_IENCODE(2, TU_HOUR, TU_F5);
	/* i1 now contains the INTERVAL HOUR TO FRACTION(5) part of iv */
	/* Convert i1 into INTERVAL SECOND TO FRACTION(5) */
	i2.in_qual = TU_IENCODE(9, TU_SECOND, TU_F5);
	rc = invextend(&i1, &i2);
	assert(rc == 0);
	/* Add the two numbers of seconds together for the final answer. */
	rc = decadd(&t2, &i2.in_dec, result);
	assert(rc == 0);
	return(rc);
}

/*
** Convert a DAY..FRACTION interval to seconds.
** The basic conversion overflows if there are more than 1.0E9 seconds, but
** that corresponds to 11574 days, or over 31 years.  The error code
** generated for that is -1265 and the function iv_extra_seconds() caters
** for that.  Unfortunately, you can't cheat with invextend() by giving
** ni.in_qual a length of 20; that yields error -1268 (invalid qualifier).
*/
static int iv_total_seconds(intrvl_t *iv, dec_t *result)
{
	intrvl_t ni;
	int rc;

	ni.in_qual = TU_IENCODE(9, TU_SECOND, TU_F5);
	if ((rc = invextend(iv, &ni)) != 0)
	{
		if (rc == -1265)
			rc = iv_extra_seconds(iv, result);
		return(rc);
	}
	*result = ni.in_dec;
	return(0);
}

/* Convert a YEAR/MONTH interval to an integral number of months */
/*
** NB: The in_dec component of a YEAR/MONTH interval is a fixed point number
**     with 8 zeroes between the least significant digit of the interval and
**     the decimal point (corresponding to the missing fields dd hh:mm:ss).
*/
static int iv_total_months(intrvl_t *iv, dec_t *result)
{
	intrvl_t ni;
	int rc;
	dec_t divisor;

	ni.in_qual = TU_IENCODE(9, TU_MONTH, TU_MONTH);
	if ((rc = invextend(iv, &ni)) != 0)
		return(rc);
	if ((rc = deccvasc("100000000", sizeof("100000000")-1, &divisor)) != 0)
		return(rc);
	if ((rc = decdiv(&ni.in_dec, &divisor, &ni.in_dec)) != 0)
		return(rc);
	*result = ni.in_dec;
	return(0);
}

/* Convert DAY/FRACTION interval to units of seconds */
int iv_seconds(intrvl_t *iv, dec_t *seconds)
{
	int fr = TU_START(iv->in_qual);

	if (fr == TU_YEAR || fr == TU_MONTH)
		return(-1268);	/* Invalid datetime or interval qualifier. */

	return(iv_total_seconds(iv, seconds));
}

/* Convert DAY/FRACTION interval to units of minutes */
int iv_minutes(intrvl_t *iv, dec_t *minutes)
{
	int fr = TU_START(iv->in_qual);
	dec_t seconds;
	dec_t divisor;
	int rc;

	if (fr == TU_YEAR || fr == TU_MONTH)
		return(-1268);	/* Invalid datetime or interval qualifier. */

	if ((rc = iv_total_seconds(iv, &seconds)) != 0)
		return(rc);
	if ((rc = deccvint(60, &divisor)) != 0)
		return(rc);
	return(decdiv(&seconds, &divisor, minutes));
}

int iv_hours(intrvl_t *iv, dec_t *hours)
{
	int fr = TU_START(iv->in_qual);
	dec_t seconds;
	dec_t divisor;
	int rc;

	if (fr == TU_YEAR || fr == TU_MONTH)
		return(-1268);	/* Invalid datetime or interval qualifier. */

	if ((rc = iv_total_seconds(iv, &seconds)) != 0)
		return(rc);
	if ((rc = deccvint(60 * 60, &divisor)) != 0)
		return(rc);
	return(decdiv(&seconds, &divisor, hours));
}

int iv_days(intrvl_t *iv, dec_t *days)
{
	int fr = TU_START(iv->in_qual);
	dec_t seconds;
	dec_t divisor;
	int rc;

	if (fr == TU_YEAR || fr == TU_MONTH)
		return(-1268);	/* Invalid datetime or interval qualifier. */

	if ((rc = iv_total_seconds(iv, &seconds)) != 0)
		return(rc);
	if ((rc = deccvint(24 * 60 * 60, &divisor)) != 0)
		return(rc);
	return(decdiv(&seconds, &divisor, days));
}


/* Require input INTERVAL in the YEAR-MONTH class */
int iv_months(intrvl_t *iv, dec_t *months)
{
	int fr = TU_START(iv->in_qual);

	if (fr != TU_YEAR && fr != TU_MONTH)
		return(-1268);	/* Invalid datetime or interval qualifier. */

	return(iv_total_months(iv, months));
}

int iv_years(intrvl_t *iv, dec_t *years)
{
	int fr = TU_START(iv->in_qual);
	dec_t months;
	dec_t divisor;
	int rc;

	if (fr != TU_YEAR && fr != TU_MONTH)
		return(-1268);	/* Invalid datetime or interval qualifier. */

	if ((rc = iv_total_months(iv, &months)) != 0)
		return(rc);
	if ((rc = deccvint(12, &divisor)) != 0)
		return(rc);
	return(decdiv(&months, &divisor, years));
}

#ifdef TEST
#include <stdio.h>
#include "sqlhdr.h"

#define DIM(x)	(sizeof(x)/sizeof(*(x)))

static char *df_intervals[] =
{
	"0 0:0:0.0",
	"0 0:0:0.1",
	"0 0:0:1.0",
	"0 0:1:0.0",
	"0 1:0:0.0",
	"1 0:0:0.0",
	"1234 23:32:43.98765",		/* Seconds =      +106702363.98765 */
	"12345 23:32:43.98765",		/* Seconds =     +1066692763.98765 */
	"-1234 23:32:43.98765",		/* Seconds =      -106702363.98765 */
	"-12345 23:32:43.98765",	/* Seconds =     -1066692763.98765 */
	"999999999 23:59:59.99999",	/* Seconds = +86399999999999.99999 */
};

static char *ym_intervals[] =
{
	"0-0",
	"0-1",
	"1-0",
	"2000-03",
	"-2000-03",
};

static char ofmt[] = "++++++++++++++&.&&&&&&&&&&&&&&&";

static void int_error(const char *s, int i)
{
	fprintf(stderr, "%s: rc = %d\n", s, i);
	exit(1);
}

static void test_df_interval(char *str)
{
	intrvl_t iv;
	dec_t dp;
	int n;
	char	buffer[BUFSIZ];

	printf("initial string     = %s\n", str);
	iv.in_qual = TU_IENCODE(9, TU_DAY, TU_F5);
	if ((n = incvasc(str, &iv)) != 0)
		int_error("initial conversion failed", n);
	intoasc(&iv, buffer);
	printf("DAY/FRACTION value = %s\n", buffer);

	if ((n = iv_seconds(&iv, &dp)) != 0)
		int_error("conversion to seconds failed", n);
	n = rfmtdec(&dp, ofmt, buffer);
	printf("converted seconds  = %s\n", buffer);

	if ((n = iv_minutes(&iv, &dp)) != 0)
		int_error("conversion to minutes failed", n);
	n = rfmtdec(&dp, ofmt, buffer);
	printf("converted minutes  = %s\n", buffer);

	if ((n = iv_hours(&iv, &dp)) != 0)
		int_error("conversion to hours failed", n);
	n = rfmtdec(&dp, ofmt, buffer);
	printf("converted hours    = %s\n", buffer);

	if ((n = iv_days(&iv, &dp)) != 0)
		int_error("conversion to days failed", n);
	n = rfmtdec(&dp, ofmt, buffer);
	printf("converted days     = %s\n", buffer);

}

static void test_ym_interval(char *str)
{
	intrvl_t iv;
	dec_t dp;
	int n;
	char	buffer[BUFSIZ];

	printf("initial string   = %s\n", str);
	iv.in_qual = TU_IENCODE(9, TU_YEAR, TU_MONTH);
	if ((n = incvasc(str, &iv)) != 0)
		int_error("initial conversion failed", n);
	intoasc(&iv, buffer);
	printf("YEAR/MONTH value = %s\n", buffer);

	if ((n = iv_months(&iv, &dp)) != 0)
		int_error("conversion to months failed", n);
	n = rfmtdec(&dp, ofmt, buffer);
	printf("converted months = %s\n", buffer);

	if ((n = iv_years(&iv, &dp)) != 0)
		int_error("conversion to years failed", n);
	n = rfmtdec(&dp, ofmt, buffer);
	printf("converted years  = %s\n", buffer);
}

int main(int argc, char **argv)
{
	int i;

	printf("\nTesting INTERVAL DAY/FRACTION values\n");
	for (i = 0; i < DIM(df_intervals); i++)
		test_df_interval(df_intervals[i]);

	printf("\nTesting INTERVAL YEAR/MONTH values\n");
	for (i = 0; i < DIM(ym_intervals); i++)
		test_ym_interval(ym_intervals[i]);

	return(0);
}

#endif /* TEST */
