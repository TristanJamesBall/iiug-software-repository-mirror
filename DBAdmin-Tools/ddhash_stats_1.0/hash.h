/* @(#) $Id: hash.h,v 1.1 2007/12/07 15:44:02 richard Exp $ */

/*
    'hash.h'

    (C) Richard Harnden, 2007

    Please report bugs: <richard.harnden@lineone.net>

    This source is public domain.  Use/copy at will.  No warranties, etc.
*/

#ifndef HASH_H
	#define HASH_H

	typedef struct hash hash_t;

	hash_t	*create_hash(void);
	void	destroy_hash(hash_t *hash);

	const char *hash_insert_str(hash_t *hash, const char *s);

	const char *hash_str_exists(hash_t *hash, const char *s);

	void print_hash(hash_t *hash);
#endif
