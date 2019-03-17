/* @(#) $Id: dd_hash.h,v 1.1 2007/12/07 15:44:41 richard Exp $ */

/*
    'dd_hash.h'

    ddhash_stats - Dictonary Cache Statistics

    (C) Richard Harnden, 2007

    Please report bugs: <richard.harnden@lineone.net>

    This source is public domain.  Use/copy at will.  No warranties, etc.
*/

#ifndef DD_HASH_H
	#define DD_HASH_H

	#include <stdio.h>
	#include "hash.h"
	#include "prime.h"

	typedef struct tables tables_t;
	typedef struct dup_keys dup_keys_t;
	typedef struct dd_hashed_tables ddh_tables_t;
	typedef struct ddhash_stats ddhash_stats_t;

	typedef unsigned long (dd_hash_f)(const char *dbname, const char *tabname);
	unsigned long dd_hash_very_old(const char *dbname, const char *tabname);
	unsigned long dd_hash_old(const char *dbname, const char *tabname);
	unsigned long dd_hash_new(const char *dbname, const char *tabname);

	tables_t *parse_tables(hash_t *hash, dd_hash_f dd_hash, FILE *in);
	void destroy_tables(tables_t *tables);

	int get_num_tables(tables_t *tables);

	dup_keys_t *get_dup_keys(tables_t *tables);
	void destroy_dup_keys(dup_keys_t *dup_keys);

	void print_dup_keys(const dup_keys_t *dup_keys, FILE *out);

	ddh_tables_t *dd_hash_tables(tables_t *tables, int dd_hashsize);
	void destroy_ddhashed_tables(ddh_tables_t *ddh_tables);
	
	void print_dd_hashed_tables(const ddh_tables_t *ddh_tables, FILE *out);

	ddhash_stats_t *create_ddhash_stats(tables_t *tables, int dd_hashsize, int target_hashmax);
	void destroy_ddhash_stats(ddhash_stats_t *ddhash_stats);

	void print_distributions(const ddhash_stats_t *ddhash_stats, FILE *out);
	void print_distributions_hist(const ddhash_stats_t *ddhash_stats, FILE *out);

	void print_stats_summary(const ddhash_stats_t *ddhash_stats, FILE *out);
	void print_stats_detail(const ddhash_stats_t *ddhash_stats, FILE *out);
#endif

