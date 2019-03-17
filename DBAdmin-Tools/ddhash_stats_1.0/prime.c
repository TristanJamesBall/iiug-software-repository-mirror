static const char ident[] = "@(#) $Id: prime.c,v 1.1 2007/12/07 15:42:00 richard Exp $";

/*
    'prime.c'

    (C) Richard Harnden, 2007

    Please report bugs: <richard.harnden@lineone.net>

    This source is public domain.  Use/copy at will.  No warranties, etc.
*/

#include "prime.h"

/* Sieve of Eratosthenes */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <limits.h>

struct sieve
{
	unsigned long max;
	unsigned char *bits;
};

#define GET_BYTE(n) ((((n) - 3UL) / 2UL) - 1UL) / CHAR_BIT
#define GET_BIT(n) ((((n) - 3UL) / 2UL) - 1UL) % CHAR_BIT
#define IS_BIT_SET(sieve, n) (sieve)[GET_BYTE((n))] & (1 << GET_BIT((n)))

static void unset_bit(unsigned char *sieve, unsigned long n)
{
	if	( n >= 5UL && (n % 2UL) != 0UL )
		sieve[GET_BYTE(n)] &= ((unsigned char) -1 - (1 << GET_BIT(n)));
}

#define UNSET_BIT(sieve, n) unset_bit(sieve, n);

static unsigned char *new_sieve(unsigned long max)
{
	size_t sieve_sz = GET_BYTE(max) + 1;
	unsigned char *sieve = malloc(sieve_sz);
	unsigned long n, m;

	if	( sieve == NULL )
		return NULL;

	/* everythings prime to begin with */
	memset(sieve, (unsigned char) -1, sieve_sz);

	/* multiples of 3 are not prime */
	for (m=9; m<=max; m+=3)
		UNSET_BIT(sieve, m);

	for (n=5; n<=max; n+=2)
	{
		if	( IS_BIT_SET(sieve, n) )
		{
			/* n is prime, multiples of n are not prime */
			for (m=n*n; m<=max; m+=n)
				UNSET_BIT(sieve, m);
		}
	}

	return sieve;
}

sieve_t *create_sieve(unsigned long max)
{
	struct sieve *sieve = malloc(sizeof *sieve);

	if	( sieve != NULL )
	{
		sieve->max = max;
		sieve->bits = new_sieve(max);

		if	( sieve->bits == NULL )
		{
			free(sieve);
			sieve = NULL;
		}
	}

	return sieve;
}

void destroy_sieve(sieve_t *sieve)
{
	free(sieve->bits);
	free(sieve);
}

int is_prime(const sieve_t *sieve, unsigned long n)
{
	unsigned long i;

	if	( n == 0UL )
		return 0;

	if	( n == 1UL )
		return 1;

	if	( n == 2UL || n == 3UL )
		return 1;

	if	( (n % 2UL) == 0UL )
		return 0;	/* even numbers >2 are not prime */

	if	( n <= sieve->max )
	{
		if	( IS_BIT_SET(sieve->bits, n) )
			return 1;

		return 0;
	}

	if	( (n - 1UL) % 6UL != 0UL && (n + 1UL) % 6UL != 0 )
		return 0;	/* not prime */

	/* n is greater than the sieve, look for factors ... */

	if	( n >= 9UL && (n % 3UL) == 0UL )
		return 0;

	for (i=5UL; i<=sieve->max; i+=2UL)
	{
		if	( (i*i) > n )
			break;

		if	( IS_BIT_SET(sieve->bits, i) && (n % i) == 0 )
			return 0;	/* i is a factor of n, so n is composite */
	}

	if	( (sieve->max * sieve->max) >= n )
		return 1;	/* it would have divided, so must be prime */

	if	( (n - 1UL) % 6UL == 0UL || (n + 1UL) % 6UL == 0UL )
		return -1; /* cannot tell for sure, but probably */

	return 0;	/* not prime */
}

int get_factors(const sieve_t *sieve, unsigned long n, unsigned long **factors)
{
	unsigned long *work = malloc(sizeof *work * 8);
	unsigned long *tmp;
	size_t sz = 8, c=0;
	unsigned long i, x;

	if	( work == NULL )
	{
		perror("get_factors: cannot malloc");
		exit(EXIT_FAILURE);
	}

	while (1)
	{
		if	( c == sz )
		{
			sz = sz * 2;
			tmp = realloc(work, sizeof * work * sz);

			if	( tmp != NULL )
				work = tmp;
			else
			{
				perror("get_factors: cannot realoc");
				exit(EXIT_FAILURE);
			}
		}

		if	( n == 0UL || n == 1UL )
			break;

		if	( n == 2UL || n == 3UL )
		{
			work[c] = n;
			c++;
			break;
		}

		if	(  (n % 2UL) != 0 && n>= 5UL && n <= sieve->max && IS_BIT_SET(sieve->bits, n) )
		{
			work[c] = n;
			c++;
			break;
		}

		if ( n>=4UL && (n % 2UL) == 0 )
		{
			work[c] = 2UL;
			c++;
			n = n / 2UL;
			continue;
		}

		if ( n>=9UL && (n % 3UL) == 0 )
		{
			work[c] = 3UL;
			c++;
			n = n / 3UL;
			continue;
		}

		x = n;

		for (i=5UL; i<=sieve->max; i+=2UL)
		{
			if	( (i*i) > n )
				break;

			if	( IS_BIT_SET(sieve->bits, i) && (n % i) == 0 )
			{
				work[c] = i;
				c++;
				n = n / i;
				break;
			}
		}

		if	( x == n )
		{
			work[c] = n;
			c++;
			break;
		}
	}

	tmp = realloc(work, sizeof * work * (c + 1));

	if	( tmp != NULL )
	{
		work = tmp;
		work[c] = 0UL;
	}
	else
	{
		perror("get_factors: cannot realloc");
		exit(EXIT_FAILURE);
	}

	*factors = work;
	return c;
}

unsigned long next_prime(const sieve_t *sieve, unsigned long n)
{
	unsigned long m;

	if	( n == 0 )
		return 1;

	if	( n == 1 )
		return 2;

	if	( n == 2 )
		return 3;

	if	( (n % 2) == 0 )
		n = n - 1;

	for (m=n+2; m<ULONG_MAX; m+=2)
	{
		if	( is_prime(sieve, m) != 0 )
			return m;
	}

	return 0;
}

unsigned long next_near_prime(const sieve_t *sieve, unsigned long n)
{
	static const unsigned long small_primes[] = {2UL,3UL,5UL,7UL,11UL,13UL};
	size_t i, p;
	int f;
	unsigned long m;

	if	( n <= 13 )
		return next_prime(sieve, n);

	p = sizeof small_primes / sizeof small_primes[0];

	if	( (n % 2) == 0 )
		n = n - 1;

	for (m=n+2; m<ULONG_MAX; m+=2)
	{
		f = 0;

		for (i=0; i<p; i++ )
		{
			if	( m % small_primes[i] == 0 )
			{
				f = 1;
				break;
			}
		}

		if	( !f )
			return m;
	}

	return 0;
}

int is_nearly_prime(const sieve_t *sieve, unsigned long n)
{
	static const unsigned long small_primes[] = {2UL,3UL,5UL,7UL,11UL,13UL};
	size_t i, p;

	if	( n <= 13 )
		return is_prime(sieve, n);

	p = sizeof small_primes / sizeof small_primes[0];

	for (i=0; i<p; i++ )
	{
		if	( n % small_primes[i] == 0 )
			return 0;
	}

	return 1;
}

int is_composite(const sieve_t *dummy, unsigned long n)
{
	(void) dummy;
	(void) n;

	return 1;
}

unsigned long next_composite(const sieve_t *dummy, unsigned long n)
{
	(void) dummy;

	return n + 1;
}

