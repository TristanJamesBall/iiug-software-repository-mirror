static const char ident[] = "@(#) $Id: hash.c,v 1.1 2007/12/07 15:41:32 richard Exp $";

/*
    'hash.c'

    (C) Richard Harnden, 2007

    Please report bugs: <richard.harnden@lineone.net>

    This source is public domain.  Use/copy at will.  No warranties, etc.
*/

#include "hash.h"

#include <stdlib.h>
#include <stdio.h>
#include <string.h>

struct hash_item
{
	unsigned long key;
	int hits;
	char *s;
};

struct hash_list
{
	struct hash_item *item;
	struct hash_list *next;
};

struct hash_list_head
{
	struct hash_list *head;
	int depth;
};
	
struct bucket
{
	int is_rehashed;
	union rehashed
	{
		struct hash_list_head *head;
		struct hash *hash;
	} rehashed;
};

struct hash
{
	unsigned short salt;
	unsigned short num_buckets;
	struct bucket **buckets;
};

static struct hash *new_hash(unsigned short salt, unsigned short num_buckets)
{
	struct hash *hash;
	unsigned short i;

	hash = malloc(sizeof *hash);

	if	( hash == NULL )
	{
		perror("hash: cannot malloc hash");
		exit(EXIT_FAILURE);
	}

	hash->salt = salt;
	hash->num_buckets = num_buckets;

	hash->buckets = malloc(sizeof *hash->buckets * num_buckets);

	if	( hash->buckets == NULL )
	{
		perror("hash: cannot malloc hash->buckets");
		exit(EXIT_FAILURE);
	}

	for	(i=0; i<num_buckets; i++)
		hash->buckets[i] = NULL;

	return hash;
}

static unsigned long calc_key(struct hash *hash, const char *s)
{
	unsigned long key = 0UL;

	while (*s)
	{
		key = (key * hash->salt) + *s;
		s++;
	}

	return key;
}

static unsigned short calc_bucket(unsigned long key, unsigned short num_buckets)
{
	unsigned short bucket;

	bucket = key & (num_buckets - 1);

	return bucket;
}

static struct hash_list_head *new_list_head(void)
{
	struct hash_list_head *head;

	head = malloc(sizeof *head);

	if	( head == NULL )
	{
		perror("new_list_head: cannot malloc");
		exit(EXIT_FAILURE);
	}

	head->depth = 0;
	head->head = NULL;

	return head;
}

static struct bucket *new_bucket(void)
{
	struct bucket *bucket;

	bucket = malloc(sizeof *bucket);

	if	( bucket == NULL )
	{
		perror("hash: cannot malloc bucket");
		exit(EXIT_FAILURE);
	}

	bucket->is_rehashed = 0;
	bucket->rehashed.head = new_list_head();

	return bucket;
}

static char *str_dup(const char *s)
{
	char *x;

	x = malloc(strlen(s) + 1);

	if	( x != NULL )
		strcpy(x, s);

	return x;
}

static struct hash_item *new_hash_item(unsigned long key, const char *s)
{
	struct hash_item *item;

	item = malloc(sizeof *item);

	if	( item == NULL )
	{
		perror("hash: cannot malloc item");
		exit(EXIT_FAILURE);
	}

	item->key = key;
	item->hits = 1;
	item->s = str_dup(s);

	return item;
}

static struct hash_list *new_hash_list_node(unsigned long key, const char *s)
{
	struct hash_list *node;

	node = malloc(sizeof *node);

	if	( node == NULL )
	{
		perror("hash: cannot malloc hash_list");
		exit(EXIT_FAILURE);
	}

	node->item = new_hash_item(key, s);
	node->next = NULL;

	return node;
}

static const char *find_list(
						struct hash_list_head *head,
						unsigned long key,
						const char *s
							)
{
	struct hash_list *node = head->head;

	while (node != NULL)
	{
		if	( node->item->key == key && strcmp(node->item->s, s) == 0 )
			return node->item->s;

		if	( node->item->key > key )
			return NULL;

		node = node->next;
	}

	return NULL;
}

static void destroy_item(struct hash_item *item)
{
	free(item->s);
	free(item);
}

static const char *insert_list_node(
						struct hash_list_head *head,
						unsigned long key,
						const char *s,
						struct hash_list *node
							)
{
	struct hash_list *work = head->head, *prior = NULL;
	struct hash_list *new_node = node;

	if	( work == NULL )
	{
		if	( new_node == NULL )
			new_node = new_hash_list_node(key, s);

		head->head = new_node;
		head->depth = 1;

		return new_node->item->s;
	}

	while (work)
	{
		if	( work->item->key == key && strcmp(work->item->s, s) == 0 )
		{
			work->item->hits += 1;

			return work->item->s;
		}

		if	( work->item->key > key )
		{
			if	( new_node == NULL )
				new_node = new_hash_list_node(key, s);

			new_node->next = work;
			head->depth += 1;

			if	( prior == NULL )
				head->head = new_node;
			else
				prior->next = new_node;

			return new_node->item->s;
		}

		if	( work->next == NULL )
		{
			if	( new_node == NULL )
				new_node = new_hash_list_node(key, s);

			work->next = new_node;
			head->depth += 1;

			return new_node->item->s;
		}

		prior = work;
		work = work->next;
	}

	/* not reached */
	return NULL;
}

static const char *insert_list(
						struct hash_list_head *head,
						unsigned long key,
						const char *s
							)
{
	return insert_list_node(head, key, s, NULL);
}

static void rehash_bucket(struct hash *hash, struct bucket *bucket)
{
	struct hash_list *node = bucket->rehashed.head->head, *next, *prior, *work;
	unsigned short n;

	while (node)
	{
		next = node->next;

		node->next = NULL;
		node->item->key = calc_key(hash, node->item->s);

		n = calc_bucket(node->item->key, hash->num_buckets);

		if	( hash->buckets[n] == NULL )
		{
			hash->buckets[n] = new_bucket();
			hash->buckets[n]->rehashed.head->head = node;
			hash->buckets[n]->rehashed.head->depth = 1;
		}
		else
		{
			hash->buckets[n]->rehashed.head->depth += 1;

			prior = NULL;
			work = hash->buckets[n]->rehashed.head->head;

			while (work)
			{
				if	( work->item->key > node->item->key )
				{
					node->next = work;

					if	( prior == NULL )
						hash->buckets[n]->rehashed.head->head = node;
					else
						prior->next = node;

					break;
				}

				if	( work->next == NULL )
				{
					work->next = node;
					break;
				}

				prior = work;
				work = work->next;
			}
		}

		node = next;
	}

	bucket->is_rehashed = 1;
	free(bucket->rehashed.head);
	bucket->rehashed.hash = hash;
}

static const char *find_bucket(
						struct hash *hash,
						unsigned short bucket,
						unsigned long key,
						const char *s
							)
{
	struct bucket *work = hash->buckets[bucket];

	if	( work->is_rehashed )
		return hash_str_exists(work->rehashed.hash, s);
	else
		return find_list(work->rehashed.head, key, s);
}

static void explode_bucket(struct bucket *old, struct bucket **new, unsigned short n)
{
	struct hash_list *node, *next;
	unsigned long key;
	unsigned short bucket;

	if	( old == NULL )
		return;

	if	( old->is_rehashed )
	{
		perror("explode_bucket: has been rehashed!");
		exit(EXIT_FAILURE);
	}

	node = old->rehashed.head->head;

	while (node != NULL)
	{
		next = node->next;

		node->next = NULL;

		key = node->item->key;
		bucket = calc_bucket(key, n);

		if	( new[bucket] == NULL )
			new[bucket] = new_bucket();
		
		insert_list_node(new[bucket]->rehashed.head, node->item->key, node->item->s, node);

		node = next;
	}

}

static void expand_buckets(struct hash *hash)
{
	struct bucket **new_buckets;
	unsigned short i, n;

	n = hash->num_buckets * 2;

	new_buckets = malloc(sizeof *new_buckets * n);

	if  ( hash->buckets == NULL )
	{
		perror("expand_buckets: cannot malloc new_buckets");
		exit(EXIT_FAILURE);
	}

	for (i=0; i<n; i++)
		new_buckets[i] = NULL;

	for (i=0; i<hash->num_buckets; i++)
	{
		explode_bucket(hash->buckets[i], new_buckets, n);
		free(hash->buckets[i]);
	}

	free(hash->buckets);

	hash->buckets = new_buckets;
	hash->num_buckets = n;
}

static const char *insert_bucket(
						struct hash *hash,
						unsigned short bucket,
						unsigned long key,
						const char *s
							)
{
	struct bucket *work = hash->buckets[bucket];
	struct hash *rehash;

	if	( work->is_rehashed )
		return hash_insert_str(work->rehashed.hash, s);
	else
	{
		if	( work->rehashed.head->depth > 8 )
		{
			if	( hash->num_buckets < 1024 )
			{
				expand_buckets(hash);

				return hash_insert_str(hash, s);
			}
			else
			{
				rehash = new_hash(hash->salt + 1, 4);
				rehash_bucket(rehash, work);

				return hash_insert_str(work->rehashed.hash, s);
			}
		}

		return insert_list(work->rehashed.head, key, s);
	}
}

static const char *insert_item(
						struct hash *hash,
						unsigned long key,
						unsigned short bucket,
						const char *s
							)
{
	const char *x;

	if	( hash->buckets[bucket] == NULL )
		hash->buckets[bucket] = new_bucket();

	x = insert_bucket(hash, bucket, key, s);

	if	( x == NULL )
		exit(EXIT_FAILURE);

	return x;
}

static const char *find_item(
						struct hash *hash,
						unsigned long key,
						unsigned short bucket,
						const char *s
							)
{
	if	( hash->buckets[bucket] == NULL )
		return NULL;

	return find_bucket(hash, bucket, key, s);

}

static void print_list(struct hash_list *head)
{
	struct hash_list *node = head;

	while (node)
	{
		printf("    str:\"%s\", key: %lu, hits: %d, addr: 0x%p\n", node->item->s, node->item->key, node->item->hits, (void*) node->item->s);
		node = node->next;
	}
}

static void destroy_list(struct hash_list *head)
{
	struct hash_list *node = head, *next;

	while (node)
	{
		next = node->next;

		destroy_item(node->item);
		free(node);

		node = next;
	}
}

static void print_bucket(struct bucket *bucket)
{
	if	( bucket == NULL )
	{
		printf("depth: 0\n");
		printf("    (empty)\n");
		return;
	}

	if	( bucket->is_rehashed )
	{
		printf("(rehashed)\n");
		print_hash(bucket->rehashed.hash);
	}
	else
	{
		printf("depth: %d\n", bucket->rehashed.head->depth);
		print_list(bucket->rehashed.head->head);
	}
}

static void destroy_bucket(struct bucket *bucket)
{
	if	( bucket == NULL )
		return;

	if	( bucket->is_rehashed )
		destroy_hash(bucket->rehashed.hash);
	else
	{
		destroy_list(bucket->rehashed.head->head);
		free(bucket->rehashed.head);
	}
}
	

/* interface ... */

hash_t	*create_hash(void)
{
	return new_hash(33, 128);
}

void	destroy_hash(hash_t *hash)
{
	unsigned short i;

	for	(i=0; i<hash->num_buckets; i++)
		destroy_bucket(hash->buckets[i]);

	free(hash);
}

const char *hash_insert_str(hash_t *hash, const char *s)
{
	unsigned long key = calc_key(hash, s);
	unsigned short bucket = calc_bucket(key, hash->num_buckets);

	return insert_item(hash, key, bucket, s);
}

const char *hash_str_exists(hash_t *hash, const char *s)
{
	unsigned long key = calc_key(hash, s);
	unsigned short bucket = calc_bucket(key, hash->num_buckets);

	return find_item(hash, key, bucket, s);
}

void	print_hash(hash_t *hash)
{
	unsigned short i;

	printf("hash: 0x%p\n", (void*) hash);
	printf("Number of buckets: %hu\n", hash->num_buckets);

	for	(i=0; i<hash->num_buckets; i++)
	{
		printf("bucket: %hu\n", i);
		print_bucket(hash->buckets[i]);
	}
}

