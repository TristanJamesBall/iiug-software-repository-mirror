/* @(#) $Id: prime.h,v 1.1 2007/12/07 15:43:45 richard Exp $ */

/*
    'prime.h'

    (C) Richard Harnden, 2007

    Please report bugs: <richard.harnden@lineone.net>

    This source is public domain.  Use/copy at will.  No warranties, etc.
*/

#ifndef PRIME_H
	#define PRIME_H

	typedef struct sieve sieve_t;

	sieve_t *create_sieve(unsigned long max);
	void destroy_sieve(sieve_t *sieve);

	int is_prime(const sieve_t *sieve, unsigned long n);		/* returns: 1 = yes, 0 = no, -1 probably - sqrt(n) > max */
	int is_nearly_prime(const sieve_t *sieve, unsigned long n); /* no prime factors <= 13 */
	int is_composite(const sieve_t *dummy, unsigned long n); /* always true */

	int get_factors(const sieve_t *sieve, unsigned long n, unsigned long **factors);	/* returns number of factors */

	unsigned long next_prime(const sieve_t *sieve, unsigned long n);
	unsigned long next_near_prime(const sieve_t *sieve, unsigned long n);	/* no prime factors <= 13 */
	unsigned long next_composite(const sieve_t *dummy, unsigned long n);	/* returns n+1 */
#endif
