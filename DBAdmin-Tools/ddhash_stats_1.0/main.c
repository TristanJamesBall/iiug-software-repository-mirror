static const char ident[] = "@(#) $Id: main.c,v 1.1 2007/12/07 15:40:49 richard Exp $";

/*
    'main.c'

    ddhash_stats - Dictonary Cache Statistics

    (C) Richard Harnden, 2007

    Please report bugs: <richard.harnden@lineone.net>

    This source is public domain.  Use/copy at will.  No warranties, etc.
*/

#include "dd_hash.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <limits.h>

#include "hash.h"
#include "dd_hash.h"
#include "prime.h"

enum primes {primes_only, nearly_prime, composite};
enum mode {summary, detail, keys};
enum hash_method {very_old, old, new};

struct params
{
	enum primes primes;
	enum mode mode;
	int print_table;
	int print_hist;
	int dd_hashsize;
	int dd_hashmax;
	int min;
	int max;
	int guess;
	enum hash_method hash_method;
};

static struct params params_defaults = {primes_only, summary, 0, 0, 31, 10, -1, -1, 0, new};

static void usage(const char *prog, const char *bad_arg)
{
	if	( bad_arg != NULL )
		fprintf(stderr, "%s: Unknown parameter \"%s\"\n ", prog, bad_arg);

	puts("Usage:");
	printf("%s {--summary | -s} <args>\n", prog);
	printf("%s {--detail | -d} <args>\n", prog);
	printf("%s {--print-duplicate-keys | -k} \n\n", prog);

	puts("Summary args:");
	puts("    [--dd_hashmax <n>]");
	puts("    [{ --prime | --nearly_prime | --composite }]");
	puts("    [--min <n>] [--max <n>]\n");

	puts("Detail args:");
	puts("    --dd_hashsize <n>");
	puts("    [--dd_hashmax <n>]");
	puts("    [--print-table]");
	puts("    [--print-distributions]\n");

	puts("[{ --hash-new | --hash-old | --hash-very-old }]");
}

static int get_int(const char *prog, const char *param, const char *integer)
{
	char *end;
	unsigned long i;
	int r;

	errno = 0;
	i = strtoul(integer, &end, 0);

	if	( (i == 0 && errno == EINVAL) || *end != '\0' )
	{
		fprintf(stderr, "%s: --%s requires an integer. \"%s\" is invalid.\n", prog, param, integer);
		exit(EXIT_FAILURE);
	}

	if	( i > INT_MAX || (i == ULONG_MAX && errno == ERANGE) )
	{
		r = INT_MAX;
		fprintf(stderr, "%s: \"--%s %s\" is too large. Truncated to %d\n", prog, param, integer, r);
	}
	else
		r = i;

	return r;
}

static struct params parse_args(char **argv)
{
	struct params params = params_defaults;
	const char *prog = *argv;

	argv++;

	while ( *argv )
	{
		do
		{
			if	( strcmp(*argv, "--help") == 0 || strcmp(*argv, "--usage") == 0 || strcmp(*argv, "-?") == 0 )
			{
				usage(prog, NULL);
				exit(0);
			}

			if	( strcmp(*argv, "--hash-new") == 0 )
			{
				params.hash_method = new;
				break;
			}

			if	( strcmp(*argv, "--hash-old") == 0 )
			{
				params.hash_method = old;
				break;
			}

			if	( strcmp(*argv, "--hash-very-old") == 0 )
			{
				params.hash_method = very_old;
				break;
			}

			if	( strcmp(*argv, "--prime") == 0 )
			{
				params.primes = primes_only;
				break;
			}

			if	( strcmp(*argv, "--nearly-prime") == 0 )
			{
				params.primes = nearly_prime;
				break;
			}

			if	( strcmp(*argv, "--composite") == 0 )
			{
				params.primes = composite;
				break;
			}

			if	( strcmp(*argv, "--summary") == 0 || strcmp(*argv, "-s") == 0 )
			{
				params.mode = summary;
				break;
			}

			if	( strcmp(*argv, "--detail") == 0 || strcmp(*argv, "-d") == 0 )
			{
				params.mode = detail;
				break;
			}

			if	( strcmp(*argv, "--print-duplicate-keys") == 0 || strcmp(*argv, "-k") == 0 )
			{
				params.mode = keys;
				break;
			}

			if	( strcmp(*argv, "--print-table") == 0 )
			{
				params.print_table = 1;
				break;
			}

			if	( strcmp(*argv, "--print-distributions") == 0 )
			{
				params.print_hist = 1;
				break;
			}

			if	( strcmp(*argv, "--dd_hashsize") == 0 )
			{
				argv++;
				params.dd_hashsize = get_int(prog, "dd_hashsize", *argv);
				break;
			}

			if	( strcmp(*argv, "--dd_hashmax") == 0 )
			{
				argv++;
				params.dd_hashmax = get_int(prog, "dd_hashmax", *argv);
				break;
			}

			if	( strcmp(*argv, "--min") == 0 )
			{
				argv++;
				params.min = get_int(prog, "min", *argv);
				break;
			}

			if	( strcmp(*argv, "--max") == 0 )
			{
				argv++;
				params.max = get_int(prog, "max", *argv);
				break;
			}

			if	( strcmp(*argv, "--auto") == 0 )
			{
				params.guess = 1;
				break;
			}

			usage(prog, *argv);
			exit(EXIT_FAILURE);
		} while(0);

		argv++;
	}

	return params;
}

static void do_summary(tables_t *tables, struct params params)
{
	sieve_t *sieve = NULL;
	ddhash_stats_t *ddhash_stats;
	int dd_hashsize;
	int num_tables;
	int (*ddhash_is_prime)(const sieve_t*, unsigned long) = is_prime;
	unsigned long (*ddhash_next_prime)(const sieve_t*, unsigned long) = next_prime;

	switch ( params.primes )
	{
		case primes_only :
			sieve = create_sieve(4096UL);
			ddhash_is_prime = is_prime;
			ddhash_next_prime = next_prime;
			break;

		case nearly_prime :
			sieve = create_sieve(4096UL);
			ddhash_is_prime = is_nearly_prime;
			ddhash_next_prime = next_near_prime;
			break;

		case composite :
			sieve = NULL;
			ddhash_is_prime = is_composite;
			ddhash_next_prime = next_composite;
			break;
	}

	num_tables = get_num_tables(tables);

	if	( params.min == -1 || params.max == -1 )
		params.guess = 1;

	if	( params.guess )
	{
		if	( params.min == -1 )
		{
			params.min = num_tables / params.dd_hashmax;

			if	( params.min < 31 )
				params.min = 31;
		}

		if	( params.max == -1 )
			params.max = 4 * params.min;
	}

	if	( params.min > params.max )
	{
		dd_hashsize = params.min;
		params.min = params.max;
		params.max = dd_hashsize;
	}

	if	( params.max < 31 )
		params.max = 31;

	if	( ddhash_is_prime(sieve, params.min) )
		dd_hashsize = params.min;
	else
		dd_hashsize = ddhash_next_prime(sieve, params.min);
			
	while ( dd_hashsize <= params.max )
	{
		ddhash_stats = create_ddhash_stats(tables, dd_hashsize, params.dd_hashmax);
		print_stats_summary(ddhash_stats, stdout);
		destroy_ddhash_stats(ddhash_stats);

		dd_hashsize = ddhash_next_prime(sieve, dd_hashsize);
	}

	if	( params.primes != composite )
		destroy_sieve(sieve);
}

static void do_detail(tables_t *tables, struct params params)
{
	ddhash_stats_t *ddhash_stats;
	ddh_tables_t *ddh_tables;

	ddhash_stats = create_ddhash_stats(tables, params.dd_hashsize, params.dd_hashmax);

	print_stats_detail(ddhash_stats, stdout);

	if	( params.print_hist )
		print_distributions_hist(ddhash_stats, stdout);

	destroy_ddhash_stats(ddhash_stats);

	if	( params.print_table )
	{
		ddh_tables = dd_hash_tables(tables, params.dd_hashsize);
		print_dd_hashed_tables(ddh_tables, stdout);
		destroy_ddhashed_tables(ddh_tables);
	}
}

static void do_keys(tables_t *tables)
{
	dup_keys_t *dup_keys;

	dup_keys = get_dup_keys(tables);
	print_dup_keys(dup_keys, stdout);
	destroy_dup_keys(dup_keys);
}

int main(int argc, char **argv)
{
	hash_t *hash;
	tables_t *tables;
	struct params params;
	dd_hash_f *dd_hash = dd_hash_new;

	(void) argc; /* not used */

	params = parse_args(argv);

	hash = create_hash();

	switch ( params.hash_method )
	{
		case very_old :
			dd_hash = dd_hash_very_old;
			break;

		case old :
			dd_hash = dd_hash_old;
			break;

		case new :
			dd_hash = dd_hash_new;
			break;
	}

	tables = parse_tables(hash, dd_hash, stdin);

	switch ( params.mode )
	{
		case summary :
			do_summary(tables, params);
			break;

		case detail :
			do_detail(tables, params);
			break;

		case keys :
			do_keys(tables);
			break;
	}

	destroy_tables(tables);
	destroy_hash(hash);

	return 0;
}
