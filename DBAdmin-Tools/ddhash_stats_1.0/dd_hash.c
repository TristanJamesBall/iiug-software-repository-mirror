static const char ident[] = "@(#) $Id: dd_hash.c,v 1.1 2007/12/07 15:43:13 richard Exp $";

/*
    'dd_hash.c'

    ddhash_stats - Dictonary Cache Statistics

    (C) Richard Harnden, 2007

    Please report bugs: <richard.harnden@lineone.net>

    This source is public domain.  Use/copy at will.  No warranties, etc.
*/


#include "dd_hash.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <math.h>

#include "hash.h"

#define MAX_LENGTH 1024 /* of input line */

/* for estimating memory usage */
#define AVG_COLS_PER_TABLE 16U

struct table
{
	const char *database;
	const char *instance;
	const char *owner;
	const char *tabname;
	unsigned long key;
};

struct table_list
{
	struct table *table;
	struct table_list *next;
};

struct tables
{
	int num_tables;
	struct table_list *head;
};

struct bucket
{
	const struct table *table;
	struct bucket *next;
};

struct dd_hashed_tables
{
	int num_buckets;
	ddhash_stats_t *ddhash_stats;
	struct bucket **buckets;
};

struct distribution
{
	int	length;
	int count;
	struct distribution *next;
};

struct stats
{
	int dd_hashsize;
	int target_hashmax;
	int num_tables;
	int num_empty;
	int num_full;
	int min_length;
	int max_length;
	int max_count;	/* longest list */
	double mean;
	double variance;
	double stdev;
	double non_zero_mean;
	double trunc_mean;
	double mode;
	int q1;
	double q2;
	int q3;
	double trimean;
	double over;
	double skew;
	unsigned int est_memory_lo;
	unsigned int est_memory_hi;
};

static struct stats stats_static_initializer;

struct ddhash_stats
{
	struct distribution *head;
	struct stats stats;
};

struct dup_key
{
	unsigned long key;
	unsigned long count;
	struct table **tables;
	struct dup_key *next;
};

struct dup_keys
{
	int max_dups;
	struct dup_key *head;
};

static unsigned long dd_key(const char *s)
{
	int pos=1;
	unsigned long key=0UL;

	while (*s)
	{
		key += *s * pos;

		s++;
		pos+=2;
	}

	key += (pos * pos);

	return key;
}

unsigned long dd_hash_new(const char *dbname, const char *tabname)
{
	return dd_key(dbname) + dd_key(tabname);
}

unsigned long dd_hash_old(const char *dbname, const char *tabname)
{
	(void) dbname;

	return dd_key(tabname);
}

unsigned long dd_hash_very_old(const char *dbname, const char *tabname)
{
	unsigned long key = 0;

	(void) dbname;

	while ( *tabname )
	{
		key += *tabname;
		tabname++;
	}

	return key;
}

static struct table *new_table(hash_t *hash, dd_hash_f dd_hash, const char *database, const char *instance, const char *owner, const char *tabname)
{
	struct table *table;

	table = malloc(sizeof *table);

	if	( table == NULL )
	{
		perror("new_table: cannot malloc");
		exit(EXIT_FAILURE);
	}

	table->database = hash_insert_str(hash, database);
	table->instance = hash_insert_str(hash, instance);
	table->owner = hash_insert_str(hash, owner);
	table->tabname = hash_insert_str(hash, tabname);

	table->key = dd_hash(table->database, table->tabname);

	return table;
}

static struct table_list *create_new_node(struct table *table)
{
	struct table_list *node;

	node = malloc(sizeof *node);

	if	( node == NULL )
	{
		perror("new_node: cannot malloc");
		exit(EXIT_FAILURE);
	}

	node->table = table;
	node->next = NULL;

	return node;
}

tables_t *parse_tables(hash_t *hash, dd_hash_f dd_hash, FILE *in)
{
	struct table_list *head = NULL, *node;
	struct table *table;
	struct tables *tables;
	char	buf[MAX_LENGTH];
	char	*s;
	char	*strudle, *colon, *dot;
	char	*start, *end;
	char	*database, *instance, *owner, *tabname;
	int		num_tables = 0;

	tables = malloc(sizeof *tables);

	if	( tables == NULL )
	{
		perror("parse_tables: cannot malloc");
		exit(EXIT_FAILURE);
	}

	while ( fgets(buf, MAX_LENGTH, in) )
	{
		s = strchr(buf, '\n');

		if	( s == NULL )
		{
			fputs("Line too long\n", stderr);
			exit(EXIT_FAILURE);
		}

		*s = '\0';

		strudle = strchr(buf, '@');
		colon = strchr(buf, ':');
		dot = strchr(buf, '.');

		if	( strudle == NULL || colon == NULL || dot == NULL )
		{
			/* can't be "database@instance:owner.tabname" */
			continue;
		}

		end = strpbrk(dot, " |\t\n");

		if	( end != NULL )
			*end = '\0';

		s = buf;
		start = NULL;

		while ( s < strudle )
		{
			if	( isspace((unsigned char) *s) || *s == '|' )
				start = s;

			s++;
		}

		if	( start == NULL )
			start = buf;
		else
			start++;

		database = start;
		*strudle = '\0';

		instance = strudle + 1;
		*colon = '\0';

		owner = colon + 1;
		*dot = '\0';

		tabname = dot + 1;

		num_tables++;
		table = new_table(hash, dd_hash, database, instance, owner, tabname);
		node = create_new_node(table);

		if	( head != NULL )
			node->next = head;

		head = node;
	}

	tables->num_tables = num_tables;
	tables->head = head;

	return tables;
}

void destroy_tables(tables_t *tables)
{
	struct table_list *node = tables->head, *next;

	while ( node )
	{
		next = node->next;
		free(node->table);
		node = next;
	}

	free(tables);
}

static struct bucket *new_bucket_node(const struct table *table)
{
	struct bucket *bucket;

	bucket = malloc(sizeof *bucket);

	if	( bucket == NULL )
	{
		perror("new_bucket_node: cannot malloc");
		exit(EXIT_FAILURE);
	}

	bucket->table = table;
	bucket->next = NULL;

	return bucket;
}

ddh_tables_t *dd_hash_tables(tables_t *tables, int dd_hashsize)
{
	struct dd_hashed_tables *ddh_tables;
	struct table_list *node = tables->head;
	struct bucket *bucket;
	int i;

	ddh_tables = malloc(sizeof *ddh_tables);

	if	( ddh_tables == NULL )
	{
		perror("dd_hash_tables: cannot malloc");
		exit(EXIT_FAILURE);
	}

	ddh_tables->num_buckets = dd_hashsize;
	ddh_tables->ddhash_stats = NULL;

	ddh_tables->buckets = malloc(sizeof *ddh_tables->buckets * dd_hashsize);

	if	( ddh_tables->buckets == NULL )
	{
		perror("dd_hash_tables: cannot malloc");
		exit(EXIT_FAILURE);
	}

	for	(i=0; i<dd_hashsize; i++)
		ddh_tables->buckets[i] = NULL;

	while ( node )
	{
		i = node->table->key % dd_hashsize;

		bucket = new_bucket_node(node->table);

		if	( ddh_tables->buckets[i] != NULL )
			bucket->next = ddh_tables->buckets[i];
		
		ddh_tables->buckets[i] = bucket;

		node = node->next;
	}

	return ddh_tables;
}

void destroy_ddhashed_tables(ddh_tables_t *ddh_tables)
{
	int i;
	struct bucket *node, *next;

	for	(i=0; i<ddh_tables->num_buckets; i++)
	{
		node = ddh_tables->buckets[i];

		while ( node )
		{
			next = node->next;
			free(node);
			node = next;
		}
	}

	if	( ddh_tables->ddhash_stats != NULL )
		destroy_ddhash_stats(ddh_tables->ddhash_stats);

	free(ddh_tables);
}

static void print_bucket(const struct bucket *bucket, FILE *out)
{
	const struct bucket *node = bucket;

	if	( node == NULL )
	{
		puts("    <empty>");
		return;
	}

	while ( node )
	{
		fprintf(out, "    %s@%s:%s.%s (%lu)\n",
				node->table->database, node->table->instance, node->table->owner, node->table->tabname,
				node->table->key);

		node = node->next;
	}
}

void print_dd_hashed_tables(const ddh_tables_t *ddh_tables, FILE *out)
{
	int i;

	fprintf(out, "\nDD_HASHSIZE %d\n\n", ddh_tables->num_buckets);

	for (i=0; i<ddh_tables->num_buckets; i++)
	{
		fprintf(out, "Bucket: %d\n", i);

		print_bucket(ddh_tables->buckets[i], out);

		fputs("\n", out);
	}
}

int get_num_tables(tables_t *tables)
{
	return tables->num_tables;
}

static struct distribution *new_distribution(int bucket_length)
{
	struct distribution *distribution = malloc(sizeof *distribution);

	if	( distribution == NULL )
	{
		perror("new_distribution: cannot malloc");
		exit(EXIT_FAILURE);
	}

	distribution->length = bucket_length;
	distribution->count = 1;
	distribution->next = NULL;

	return distribution;
}

/* this is from Mark Jamison's post in the thread "DD_HASHSIZE/MAX on a Baan installation with more than 100,000 tables." */
/* http://groups.google.co.uk/group/comp.databases.informix/browse_frm/thread/3db0786739df892b */

static unsigned int est_memory(int dd_hashsize, int num_tables)
{
	unsigned int overhead = 24U + (40U * dd_hashsize);
	unsigned int per_table = 352U + (96U * AVG_COLS_PER_TABLE);

	return overhead + (per_table * num_tables);
}

static void estimate_memory(ddhash_stats_t *ddhash_stats)
{
	struct distribution *node = ddhash_stats->head;
	int fit_tables = 0;

	while ( node )
	{
		if	( node->length > ddhash_stats->stats.target_hashmax )
			fit_tables += (ddhash_stats->stats.target_hashmax * node->count);
		else
			fit_tables += (node->length * node->count);

		node = node->next;
	}

	ddhash_stats->stats.est_memory_lo = est_memory(ddhash_stats->stats.dd_hashsize, fit_tables);
	ddhash_stats->stats.est_memory_hi = est_memory(ddhash_stats->stats.dd_hashsize, ddhash_stats->stats.num_tables);
}

static void finalize_stats(ddhash_stats_t *ddhash_stats)
{
	struct distribution *node;
	int trunc_count, trunc_tables;
	int mode_count, mode_tables;
	int pos;
	int tab_count = 0;
	double sum2 = 0.0;
	double sumc = 0.0;
	double diff, diff2;
	double sum_diff = 0;
	int q1_pos, mid_pos_lo, mid_pos_hi, q3_pos;
	int mid_lo = 0, mid_hi = 0;

	ddhash_stats->stats.mean = ddhash_stats->stats.num_tables / (double) ddhash_stats->stats.dd_hashsize;
	ddhash_stats->stats.non_zero_mean = ddhash_stats->stats.num_tables / (double) ddhash_stats->stats.num_full;

	node = ddhash_stats->head;

	while ( node )
	{
		diff = (double) node->length - ddhash_stats->stats.non_zero_mean;
		diff2 = diff * diff;

		sum_diff += (node->count * diff * diff * diff);

		sum2 += (node->count * diff2);
		sumc += (node->count * diff);

		if	( node->length != 0 && node->count > ddhash_stats->stats.max_count )
			ddhash_stats->stats.max_count = node->count;
		
		if	( node->length <= ddhash_stats->stats.target_hashmax )
			tab_count += node->length * node->count;

		node = node->next;
	}

	ddhash_stats->stats.variance = (sum2 - ((sumc * sumc) / (double) ddhash_stats->stats.num_full))
				/ (ddhash_stats->stats.num_full - 1.0);

	ddhash_stats->stats.stdev = sqrt(ddhash_stats->stats.variance);
	ddhash_stats->stats.skew = (sum_diff / (double) ddhash_stats->stats.num_full) / pow(ddhash_stats->stats.stdev, 3.0);

	ddhash_stats->stats.over = 100.0 - (tab_count * 100.0) / (double) ddhash_stats->stats.num_tables;

	trunc_count = 0;
	trunc_tables = 0;

	/* Statistics for Engineering and the Sciences_ -- Mendenhall and Sincich */
	/* <http://mathforum.org/library/drmath/view/60969.html> */
	q1_pos = ceil(ddhash_stats->stats.num_tables * 0.25);
	q3_pos = floor(ddhash_stats->stats.num_tables * 0.75);

	if	( (ddhash_stats->stats.num_tables % 2) == 0 )
	{
		mid_pos_lo = ddhash_stats->stats.num_tables / 2;
		mid_pos_hi = mid_pos_lo + 1;
	}
	else
	{
		mid_pos_lo = ceil(ddhash_stats->stats.num_tables / 2.0);
		mid_pos_hi = mid_pos_lo;
	}

	mode_count = 0;
	mode_tables = 0;

	pos = 0;

	node = ddhash_stats->head;

	while ( node )
	{
		pos += (node->count * node->length);

		if ( q1_pos <= pos && ddhash_stats->stats.q1 == 0 )
			ddhash_stats->stats.q1 = node->length;

		if ( mid_pos_lo <= pos && mid_lo == 0 )
			mid_lo = node->length;

		if ( mid_pos_hi <= pos && mid_hi == 0 )
			mid_hi = node->length;

		if ( q3_pos <= pos && ddhash_stats->stats.q3 == 0 )
			ddhash_stats->stats.q3 = node->length;

		if	( node->length > ddhash_stats->stats.min_length && node->length < ddhash_stats->stats.max_length )
		{
			trunc_count += node->count;
			trunc_tables += (node->count * node->length);
		}

		if	( node->count == ddhash_stats->stats.max_count )
		{
			mode_count++;
			mode_tables += node->length;
		}

		node = node->next;
	}

	ddhash_stats->stats.q2 = (mid_lo + mid_hi) / 2.0;
	ddhash_stats->stats.trunc_mean = trunc_tables / (double) trunc_count;
	ddhash_stats->stats.mode = mode_tables / (double) mode_count;

	ddhash_stats->stats.trimean = (ddhash_stats->stats.q1 + (2 * ddhash_stats->stats.q2) + ddhash_stats->stats.q3) / 4.0;

	estimate_memory(ddhash_stats);
}

static void add_distribution(ddhash_stats_t *ddhash_stats, int bucket_length)
{
	struct distribution *node = ddhash_stats->head, *prior = NULL, *new_node;
	int done = 0;

	ddhash_stats->stats.num_tables += bucket_length;

	if	( bucket_length == 0 )
		ddhash_stats->stats.num_empty++;
	else
	{
		ddhash_stats->stats.num_full++;

		if	( ddhash_stats->stats.min_length == 0 || ddhash_stats->stats.min_length > bucket_length )
			ddhash_stats->stats.min_length = bucket_length;


		if	( ddhash_stats->stats.max_length < bucket_length )
			ddhash_stats->stats.max_length = bucket_length;

		if	( node == NULL )
		{
			ddhash_stats->head = new_distribution(bucket_length);
			done = 1;
		}
		else
		{
			while ( node )
			{
				if	( node->length == bucket_length )
				{
					node->count += 1;
					done = 1;
					break;
				}

				if	( node->length > bucket_length )
				{
					new_node = new_distribution(bucket_length);
					new_node->next = node;

					if	( prior == NULL )
						ddhash_stats->head = new_node;
					else
						prior->next = new_node;

					done = 1;
					break;
				}

				prior = node;
				node = node->next;
			}

			if	( !done )
			{
				new_node = new_distribution(bucket_length);
				prior->next = new_node;
			}
		}
	}

}

ddhash_stats_t *create_ddhash_stats(tables_t *tables, int dd_hashsize, int target_hashmax)
{
	struct table_list *node = tables->head;
	int *work = calloc(dd_hashsize, sizeof *work); 
	int bucket;
	struct ddhash_stats *ddhash_stats = malloc(sizeof *ddhash_stats);

	if	( ddhash_stats == NULL )
	{
		perror("create_ddhash_stats: cannot malloc ddhash_stats");
		exit(EXIT_FAILURE);
	}

	if	( work == NULL )
	{
		perror("create_ddhash_stats: cannot malloc work");
		fprintf(stderr, "dd_hashsize: %d\n", dd_hashsize);
		exit(EXIT_FAILURE);
	}

	while ( node )
	{
		bucket = node->table->key % dd_hashsize;
		work[bucket] += 1;

		node = node->next;
	}

	ddhash_stats->head = NULL;
	ddhash_stats->stats = stats_static_initializer;
	ddhash_stats->stats.dd_hashsize = dd_hashsize;
	ddhash_stats->stats.target_hashmax = target_hashmax;

	for (bucket=0; bucket<dd_hashsize; bucket++)
	{
		add_distribution(ddhash_stats, work[bucket]);
	}

	free(work);

	finalize_stats(ddhash_stats);

	return ddhash_stats;
}

void destroy_ddhash_stats(ddhash_stats_t *ddhash_stats)
{
	struct distribution *node = ddhash_stats->head, *next;

	while ( node )
	{
		next = node->next;
		free(node);
		node = next;
	}

	free(ddhash_stats);
}

static void print_stats_header(FILE *out)
{
	/*          .    1    .    2    .    3    .    4    .    5    .    6    .    7    .    8 */
	/*      12345678901234567890123456789012345678901234567890123456789012345789012345667890 */

	fputs("Size Used%  Min  Mid  Max Mean Stdev Skew Tavg 3avg Mode EstKB Over%\n", out);
	fputs("---- ----- ---- ---- ---- ---- ----- ---- ---- ---- ---- ----- -----\n", out);
}

void print_stats_summary(const ddhash_stats_t *ddhash_stats, FILE *out)
{
	static short line = 0;

	if	( line == 0 )
	{
		print_stats_header(out);
		line += 2;
	}


	fprintf(out, "%4d %5.1f %4d %4.1f %4d %4.1f %5.1f %+4.1f %4.1f %4.1f %4.1f %5.0f %5.1f\n",
			ddhash_stats->stats.dd_hashsize,
			(100.00 * ddhash_stats->stats.num_full) / (double) ddhash_stats->stats.dd_hashsize,
			ddhash_stats->stats.min_length,
			ddhash_stats->stats.q2,
			ddhash_stats->stats.max_length,
			ddhash_stats->stats.non_zero_mean,
			ddhash_stats->stats.stdev,
			ddhash_stats->stats.skew,
			ddhash_stats->stats.trunc_mean,
			ddhash_stats->stats.trimean,
			ddhash_stats->stats.mode,
			(ddhash_stats->stats.est_memory_lo + ddhash_stats->stats.est_memory_hi) / 2048.0,
			ddhash_stats->stats.over
		);

	line++;
	line %= 24;
}

static void print_stats_lengths(const ddhash_stats_t *ddhash_stats, FILE *out)
{
	struct distribution *node = ddhash_stats->head;
	int under_count = 0, under_tables = 0;
	int over_count = 0, over_tables = 0;
	int over_under_tables = 0;
	int done_under_sub_total = 0, done_over_sub_total = 1;

	fputs("Lists\n", out);
	fputs("=====          <= DD_HASHMAX    > DD_HASHMAX           Total\n", out);
	fputs("             --------------- --------------- ---------------\n", out);
	fputs("Length Count # Tables      % # Tables      % # Tables      %\n", out);
	fputs("------ ----- -------- ------ -------- ------ -------- ------\n\n", out);

	while ( node )
	{
		if	( node->length > ddhash_stats->stats.target_hashmax )
		{
			over_count += node->count;
			over_tables += (node->length - ddhash_stats->stats.target_hashmax) * node->count;
			over_under_tables += ddhash_stats->stats.target_hashmax * node->count;
		}
		else
		{
			under_count += node->count;
			under_tables += node->length * node->count;
		}

		if	( node->length > ddhash_stats->stats.target_hashmax && !done_under_sub_total )
		{
			done_under_sub_total = 1;
			done_over_sub_total = 0;

			fputs("------ ----- -------- ------ -------- ------ -------- ------\n", out);
			fprintf(out, "    <= %5d %8d %6.2f %8d %6.2f %8d %6.2f\n\n",
					under_count,
					under_tables,
					(100.00 * under_tables) / (double) ddhash_stats->stats.num_tables,
					0, 0.0,
					under_tables,
					(100.00 * under_tables) / (double) ddhash_stats->stats.num_tables
					);
		}

		if	( node->length <= ddhash_stats->stats.target_hashmax )
		{
			fprintf(out, "%6d %5d %8d %6.2f %8d %6.2f %8d %6.2f\n",
					node->length,
					node->count,
					node->length * node->count,
					(100.00 * node->length * node->count) / (double) ddhash_stats->stats.num_tables,
					0, 0.0,
					node->length * node->count,
					(100.00 * node->length * node->count) / (double) ddhash_stats->stats.num_tables
					);

		}
		else
		{
			fprintf(out, "%6d %5d %8d %6.2f %8d %6.2f %8d %6.2f\n",
					node->length,
					node->count,
					ddhash_stats->stats.target_hashmax * node->count,
					(100.00 * ddhash_stats->stats.target_hashmax * node->count) / (double) ddhash_stats->stats.num_tables,
					(node->length - ddhash_stats->stats.target_hashmax) * node->count,
					(100.00 * (node->length - ddhash_stats->stats.target_hashmax) * node->count) / (double) ddhash_stats->stats.num_tables,
					node->length * node->count,
					(100.00 * node->length * node->count) / (double) ddhash_stats->stats.num_tables
					);
		}
		
		node = node->next;
	}

	if	( !done_over_sub_total )
	{
		fputs("------ ----- -------- ------ -------- ------ -------- ------\n", out);
		fprintf(out, "     > %5d %8d %6.2f %8d %6.2f %8d %6.2f\n\n",
				over_count,
				over_under_tables,
				(100.00 * over_under_tables) / (double) ddhash_stats->stats.num_tables,
				over_tables,
				(100.00 * over_tables) / (double) ddhash_stats->stats.num_tables,
				(over_under_tables + over_tables),
				(100 * (over_under_tables + over_tables)) / (double) ddhash_stats->stats.num_tables);
	}

	fputs("====== ===== ======== ====== ======== ====== ======== ======\n", out);
	fprintf(out, "     * %5d %8d %6.2f %8d %6.2f %8d %6.2f\n\n",
			(under_count + over_count),
			(under_tables + over_under_tables),
			(100.00 * (under_tables + over_under_tables)) / (double) ddhash_stats->stats.num_tables,
			over_tables,
			(100.00 * over_tables) / (double) ddhash_stats->stats.num_tables,
			(under_tables + over_under_tables + over_tables),
			(100.00 * (under_tables + over_under_tables + over_tables)) / (double) ddhash_stats->stats.num_tables
			);
}

void print_stats_detail(const ddhash_stats_t *ddhash_stats, FILE *out)
{
	fprintf(out, "DD_HASHSIZE           %5d\n", ddhash_stats->stats.dd_hashsize);
	fprintf(out, "DD_HASHMAX            %5d\n\n", ddhash_stats->stats.target_hashmax);

	fprintf(out, "Number of tables      %5d\n\n", ddhash_stats->stats.num_tables);

	fprintf(out, "Estimated Memory (KB) %5.0f..%.0f\n\n",
			ddhash_stats->stats.est_memory_lo / 1024.0,
			ddhash_stats->stats.est_memory_hi / 1024.0);

	fputs("Buckets\n", out);
	fputs("=======\n", out);

	fputs(" Used      % Empty      % Total\n", out);
	fputs("----- ------ ----- ------ -----\n", out);
	fprintf(out, "%5d %6.2f %5d %6.2f %5d\n\n", 
			ddhash_stats->stats.num_full,
			(100.00 * ddhash_stats->stats.num_full) / (double) ddhash_stats->stats.dd_hashsize,
			ddhash_stats->stats.num_empty,
			(100.00 * ddhash_stats->stats.num_empty) / (double) ddhash_stats->stats.dd_hashsize,
			ddhash_stats->stats.dd_hashsize);

	print_stats_lengths(ddhash_stats, out);

	fputs("Averages\n", out);
	fputs("========\n", out);
	fputs(" Min   Q1  Mid   Q3  Max  Mean Stdev Skew  Tavg 3avg  Mode\n", out);
	fputs("---- ---- ---- ---- ----  ---- ----- ----  ---- ----  ----\n", out);
	fprintf(out, "%4d %4d %4.1f %4d %4d  %4.1f %5.1f %+4.1f  %4.1f %4.1f  %4.1f\n",
			ddhash_stats->stats.min_length,
			ddhash_stats->stats.q1,
			ddhash_stats->stats.q2,
			ddhash_stats->stats.q3,
			ddhash_stats->stats.max_length,
			ddhash_stats->stats.non_zero_mean,
			ddhash_stats->stats.stdev,
			ddhash_stats->stats.skew,
			ddhash_stats->stats.trunc_mean,
			ddhash_stats->stats.trimean,
			ddhash_stats->stats.mode
		);
}

void print_distributions(const ddhash_stats_t *ddhash_stats, FILE *out)
{
	struct distribution *node = ddhash_stats->head;

	while ( node )
	{
		fprintf(out, "Length: %d, Count: %d\n", node->length, node->count);
		node = node->next;
	}
}

void print_distributions_hist(const ddhash_stats_t *ddhash_stats, FILE *out)
{
	int n, c;
	struct distribution *node = ddhash_stats->head;

	fprintf(out, "\nDistribution for %d tables with a DD_HASHSIZE %d\n\n",
			ddhash_stats->stats.num_tables, ddhash_stats->stats.dd_hashsize);

	fputs("lists ", out);
	for (n=1; n<=ddhash_stats->stats.max_length; n++)
	{
		if	( (n % 10 ) == 0 )
			fprintf(out, "%1d", n / 10);
		else if ( (n % 5) == 0 )
			fputc('.', out);
		else
			fputc(' ', out);
	}

	fputs("\n      ", out);

	for (n=1; n<=ddhash_stats->stats.max_length; n++)
		fprintf(out, "%1d", n % 10);

	fputs(" - length\n", out);

	for (c=ddhash_stats->stats.max_count; c>0; c--)
	{
		fprintf(out, "%3d:  ", c);

		for (n=1; n<=ddhash_stats->stats.max_length; n++)
		{
			node = ddhash_stats->head;

			while ( node )
			{
				while ( n < node->length )
				{
					fputc(' ', out);
					n++;
				}

				if	( node->length != n )
					continue;

				if	( node->count >= c )
					fputc('*', out);
				else
					fputc(' ', out);
		
				node = node->next;
				n++;
			}
		
			fputc('\n', out);
		}
	}

	fputs("      ", out);

	for (n=1; n<=ddhash_stats->stats.max_length; n++)
	{
		if	( (n % 10 ) == 0 )
			fprintf(out, "%1d", n / 10);
		else if ( (n % 5) == 0 )
			fputc('.', out);
		else
			fputc(' ', out);
	}

	fputs("\n      ", out);

	for (n=1; n<=ddhash_stats->stats.max_length; n++)
		fprintf(out, "%1d", n % 10);

	fputs(" - length\n", out);
}

static struct dup_key *new_dup_key(struct table *table)
{
	struct dup_key *dup_key;

	dup_key = malloc(sizeof *dup_key);

	if	( dup_key == NULL )
	{
		perror("new_dup_key: cannot malloc dup_key");
		exit(EXIT_FAILURE);
	}

	dup_key->key = table->key;
	dup_key->count = 1;
	dup_key->next = NULL;

	dup_key->tables = malloc(sizeof *dup_key->tables * dup_key->count);

	if	( dup_key->tables == NULL )
	{
		perror("new_dup_key: cannot malloc dup_key->tables");
		exit(EXIT_FAILURE);
	}

	dup_key->tables[0] = table;

	return dup_key;
}

dup_keys_t *get_dup_keys(tables_t *tables)
{
	struct dup_keys *dup_keys;
	struct dup_key *dup_node, *prior_node, *tmp_dup_key;
	struct table_list *table_node = tables->head;
	struct table **tmp_tables;
	struct table *table;
	int inserted;

	dup_keys = malloc(sizeof *dup_keys);

	if	( dup_keys == NULL )
	{
		perror("get_dup_keys: cannot malloc dup_keys");
		exit(EXIT_FAILURE);
	}

	dup_keys->max_dups = 0;
	dup_keys->head = NULL;

	while ( table_node )
	{
		table = table_node->table;

		if	( dup_keys->head == NULL )
		{
			dup_keys->head = new_dup_key(table);
			table_node = table_node->next;
			continue;
		}

		inserted = 0;

		prior_node = NULL;
		dup_node = dup_keys->head;

		while ( dup_node )
		{
			if	( dup_node->key == table->key )
			{
				dup_node->count += 1;

				tmp_tables = realloc(dup_node->tables, sizeof *dup_node->tables * dup_node->count);

				if	( tmp_tables == NULL )
				{
					perror("get_dup_keys: cannot realloc dup_key->tables");
					exit(EXIT_FAILURE);
				}

				dup_node->tables = tmp_tables;
				dup_node->tables[dup_node->count - 1] = table;

				inserted = 1;
				break;
			}

			if	( dup_node->key > table->key )
			{
				tmp_dup_key = new_dup_key(table);

				if	( prior_node == NULL )
				{
					tmp_dup_key->next = dup_keys->head;
					dup_keys->head = tmp_dup_key;
				}
				else
				{
					tmp_dup_key->next = dup_node;
					prior_node->next = tmp_dup_key;
				}

				inserted = 1;
				break;;
			}

			prior_node = dup_node;
			dup_node = dup_node->next;
		}

		if	( !inserted )
			prior_node->next = new_dup_key(table);

		table_node = table_node->next;
	}

	return dup_keys;
}

void destroy_dup_keys(dup_keys_t *dup_keys)
{
	struct dup_key *node = dup_keys->head, *next;

	while ( node )
	{
		next = node->next;

		free(node->tables);
		free(node);

		node = next;
	}

	free(dup_keys);
}

void print_dup_keys(const dup_keys_t *dup_keys, FILE *out)
{
	struct dup_key *node = dup_keys->head;
	unsigned long num_keys = 0, num_uniq = 0, num_tables = 0, dup_tables = 0;
	unsigned long max_dups = 0;
	unsigned long i;

	while ( node )
	{
		num_tables += node->count;
		num_keys++;

		if	( node->count > 1 )
		{
			dup_tables += node->count;

			if	( node->count > max_dups)
				max_dups = node->count;

			fprintf(out, "Key: %lu is used %lu times:\n", node->key, node->count);

			for	(i=0; i<node->count; i++)
				fprintf(out, "    %s@%s:%s.%s\n",
					node->tables[i]->database, node->tables[i]->instance, node->tables[i]->owner, node->tables[i]->tabname);

			fputs("\n", out);
		}
		else
			num_uniq++;
		
		node = node->next;
	}

	fprintf(out, "\nNumber of tables: %lu\n\n", num_tables);

	if	( max_dups == 0 )
		fputs("No tables have duplicate keys\n", out);
	else
	{
		fprintf(out, "%lu tables have duplicate keys\n", dup_tables);
		fprintf(out,"Total Keys: %lu of which %lu are unique and %lu have duplicates\n", num_keys, num_uniq, num_keys - num_uniq);
		fprintf(out,"Worst key(s) are used %lu times\n", max_dups);
	}
}
