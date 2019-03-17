/*
@(#)File:            setenv.c
@(#)Version:         1.3
@(#)Last changed:    95/06/27
@(#)Purpose:         setenv(3) -- an alternative to putenv(3)
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1995
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

/*
** SETENV(3) -- an alternative to putenv(3)
**
** The basic problems with putenv(3) are manifest in its definition.
** It is given a string which it makes into part of the environment.
** If you overwrite that string subsequently, you modify the environment.
** If the string was allocated and you subsequently reset the environment
** variable without modifying the previous string, you have a memory leak.
**
** setenv() deals with these problems in the following ways:
** 1.	It makes a copy of the string it is passed and places the copy in
**      the environment.
** 2.   It tracks the environment variables it has set and releases
**      previously allocated versions of the variable.
**
** setenv() is implemented in two flavours.  The default flavour is to
** completely replace putenv() by providing a putenv() entry point which is
** actually the same as setenv().  The alternative flavour continues to use
** putenv() to manage the environment but keeps separate records of what it
** has allocated.
*/

/* -- Include Files */

#include <string.h>
#include <stdlib.h>
#include <assert.h>
#include "setenv.h"

/* -- Constant Definitions */

#define SETENV_FAILURE	-1
#define SETENV_SUCCESS	0
#define INCREMENT_SIZE	16

/* -- Configuration Definitions */

/* If defined conservative, override radical; else define radical */
#ifdef CONSERVATIVE_SETENV
#undef RADICAL_SETENV
#else
#define RADICAL_SETENV
#endif	/* CONSERVATIVE_SETENV */

/* -- Macro Definitions */

#ifdef RADICAL_SETENV
#define PUTENV(val) fix_env(val)
#else
#define PUTENV(val) putenv(val)
#endif	/* RADICAL_SETENV */

#ifdef NDEBUG
#define ENV_CHECK() ((void)0)
#else
#define ENV_CHECK() env_check()
#endif	/* NDEBUG */

#ifdef PROFILING
#define NO_EXECUTE
#define PRINTF(x) ((void)0)
#else
#define PRINTF(x) printf x
#endif	/* PROFILING */

/* -- Declarations */

extern char   **environ;

#ifdef RADICAL_SETENV
static char   **env_base = (char **)0;
static int      env_size = 0;
static int      env_used = 0;
#endif	/* RADICAL_SETENV */

static char   **alloc_base = (char **)0;
static int      alloc_size = 0;
static int      alloc_used = 0;

#ifndef lint
static char     sccs[] = "@(#)setenv.c	1.3 95/06/27";
#endif

#ifdef RADICAL_SETENV

/* Environment comparison -- compare two environment entries by name */
static int      env_compare(char *s1, char *s2)
{
	char           *eq;
	char           *ref;
	size_t          len;
	int             rc;

	/* One of the strings comes from the environment and contains an '=' */
	ref = s1;
	eq = strchr(ref, '=');
	if (eq == (char *)0)
	{
		ref = s2;
		eq = strchr(ref, '=');
	}
	assert(eq != (char *)0);
	len = eq - ref;

	/* Compare up to but excluding equals sign */
	rc = strncmp(s1, s2, len);

	if (rc == 0)
	{
		/* Check that we are dealing with distinct variable names */
		if (s1[len] != '\0' && s1[len] != '=')
			rc = 1;
		else if (s2[len] != '\0' && s2[len] != '=')
			rc = -1;
	}
	return(rc);
}

/* Environment comparison -- for use by bsearch/qsort */
static int      env_cmp(const void *vp1, const void *vp2)
{
	return(env_compare(*(char **)vp1, *(char **)vp2));
}

#ifndef NDEBUG
/* Check that environment is correct */
static void     env_check()
{
	size_t          i;

	/* Check basic setup */
	if (env_base != (char **)0)
	{
		assert(env_base == environ);
		assert(env_used <= env_size);
	}
	else
		assert(env_size == 0);
	assert(environ[env_used] == (char *)0);

	/* Check sorting of environment */
	for (i = 1; i < env_used; i++)
		assert(env_compare(environ[i - 1], environ[i]) < 0);
}

#endif	/* NDEBUG */

/* Sort the environment (and check that the sort worked) */
static void     env_sort(char **env, size_t count)
{
	qsort(env, count, sizeof(char **), env_cmp);
	ENV_CHECK();
}

/* Copy the existing environment into locally controlled space and sort it */
static int      env_alloc()
{
	char          **envp = environ;
	char          **newp;
	size_t          count;
	int             rc;

	/* Work out how big the environment is */
	for (count = 0; *envp++ != (char *)0; count++)
		;

	env_base = (char **)malloc((count + 1) * sizeof(char *));

	if (env_base == (char **)0)
		rc = SETENV_FAILURE;
	else
	{
		env_size = count;
		newp = env_base;
		for (envp = environ; *envp; envp++)
			*newp++ = *envp;
		*newp = (char *)0;
		environ = env_base;
		rc = SETENV_SUCCESS;
	}

	env_used = count;

	/* Sort the environment */
	env_sort(environ, count);

	return(rc);
}

/* Add new value to environment (known not to be in environment) */
static int      add_env(char *newval)
{
	int             rc = SETENV_SUCCESS;
	char          **space;
	int             new_size;

	if (env_used >= env_size)
	{
		assert(env_used == env_size);
		new_size = (env_size + INCREMENT_SIZE + 1) * sizeof(char *);
		if (env_base == (char **)0)
			space = (char **)malloc(new_size);
		else
			space = (char **)realloc(env_base, new_size);
		if (space == (char **)0)
			rc = SETENV_FAILURE;
		else
		{
			env_base = space;
			env_size += INCREMENT_SIZE;
			environ = env_base;
		}
	}
	if (rc == SETENV_SUCCESS)
	{
		env_base[env_used++] = newval;
		env_base[env_used] = (char *)0;
		env_sort(environ, env_used);
	}
	return(rc);
}

/* Find pointer to environment variable in environment */
static char   **find_env(const char *newval)
{
	char          **env = (char **)0;

	if (env_base == (char **)0)
		env_alloc();
	env = bsearch(&newval, environ, env_used, sizeof(char **), env_cmp);
	return(env);
}

/* Add or insert newval into environment */
static int      fix_env(char *newval)
{
	char          **env;
	int             rc;

	env = find_env(newval);

	if (env == (char **)0)
	{
		/* Not in environment -- add it */
		rc = add_env(newval);
	}
	else
	{
		/* Value is already in environment -- replace it */
		assert(env_compare(*env, newval) == 0);
		*env = newval;
		rc = SETENV_SUCCESS;
	}
	return(rc);
}

#endif	/* RADICAL_SETENV */

/*
** Linear search for allocations deemed adequate because it is simple
** pointer comparison, whereas searching for values in environment is
** definitely not a question of simple pointer comparison.
*/

/* Determine whether value was previously allocated and mark it unallocated */
static int      was_allocated(char *val)
{
	int             i;

	if (val == (char *)0)
		return(SETENV_FAILURE);
	for (i = 0; i < alloc_used; i++)
	{
		if (alloc_base[i] == val)
		{
			alloc_base[i] = alloc_base[--alloc_used];
			return(SETENV_SUCCESS);
		}
	}
	return(SETENV_FAILURE);
}

/* Record that value was allocated */
static int      now_allocated(char *val)
{
	int             rc = SETENV_SUCCESS;
	char          **space;
	int             new_size;

	if (alloc_used >= alloc_size)
	{
		assert(alloc_used == alloc_size);
		new_size = (alloc_size + INCREMENT_SIZE) * sizeof(char *);
		if (alloc_base == (char **)0)
			space = (char **)malloc(new_size);
		else
			space = (char **)realloc(alloc_base, new_size);
		if (space == (char **)0)
			rc = SETENV_FAILURE;
		else
		{
			alloc_base = space;
			alloc_size += INCREMENT_SIZE;
		}
	}
	if (rc == SETENV_SUCCESS)
		alloc_base[alloc_used++] = val;
	return(rc);
}

/* Return pointer to start of environment variable or null */
static char    *env_value(const char *val)
{
	char           *equ;
	char           *env;
	char           *dup;
	char           *old;
	size_t		    len;

	equ = strchr(val, '=');
	if (equ == (char *)0)
	{
		dup = (char *)0;
		len = strlen(val);
		env = getenv(val);
	}
	else
	{
		len = (equ - val) + 1;
		dup = (char *)malloc(len + 1);
		strncpy(dup, val, len);
		dup[len] = '\0';
		env = getenv(dup);
	}
	if (env == (char *)0)
	{
		/* Value not in environment yet */
		old = (char *)0;
	}
	else
		old = env - len;
	if (dup != (char *)0)
		free(dup);
	return(old);
}

/* Return pointer to space previously allocated by setenv() or null pointer */
static char    *old_value(char *val)
{
	char           *old;

	old = env_value(val);
	if (was_allocated(old) != SETENV_SUCCESS)
		old = (char *)0;
	return(old);
}

/* Primary interface function -- memory safe version of putenv(3) */
/* Efficiency could be improved if made to depend more on RADICAL_SETENV */
int             setenv(const char *newval)
{
	char           *dup;
	char           *old;
	int             len;
	int             rc;

	/* Check that value is properly formed */
	if (strchr(newval, '=') == (char *)0)
		return(SETENV_FAILURE);

	/* Copy value into allocated space */
	len = strlen(newval);
	if ((dup = (char *)malloc(len + 1)) == (char *)0)
		return(SETENV_FAILURE);
	strcpy(dup, newval);

	/* See if value was previously allocated by setenv() */
	old = old_value(dup);

	/* Mark new value as allocated */
	if (now_allocated(dup) != SETENV_SUCCESS)
	{
		free(dup);
		return(SETENV_FAILURE);
	}

	/* Install value in environment */
	if (PUTENV(dup) != 0)
	{
		rc = was_allocated(dup);
		assert(rc == SETENV_SUCCESS);
		free(dup);
		return(SETENV_FAILURE);
	}

	/* Release old value */
	if (old != (char *)0)
		free(old);

	return(SETENV_SUCCESS);
}

#ifdef RADICAL_SETENV

/* Simulate putenv(3) if setenv(3) has complete control over the environment */
int             putenv(const char *newval)
{
	return(setenv(newval));
}

/* Simulate getenv(3) if setenv(3) has complete control over the environment */
char           *getenv(const char *env)
{
	char          **envp;
	char           *val;

	envp = find_env(env);
	if (envp == (char **)0)
		val = (char *)0;
	else
		val = *envp + strlen(env) + 1;

	return(val);
}

#endif	/* RADICAL_SETENV */

#ifdef RADICAL_SETENV

/* Unset environment variable (possibly with value attached) */
/* If setenv(3) has complete control over the environment */
void            unsetenv(const char *env)
{
	char          **envp;
	char           *savp;
	int				rc;

	envp = find_env(env);
	if (envp != (char **)0)
	{
		savp = *envp;
		rc = was_allocated(savp);
		/* Copy environment down */
		for (; envp[1] != (char *)0; envp++)
			envp[0] = envp[1];
		envp[0] = (char *)0;
		env_used--;
		if (rc == SETENV_SUCCESS)
			free(savp);
		assert(env_used >= 0);
		assert(env_base[env_used] == (char *)0);
	}
}

#else

/* Unset environment variable (possibly with value attached) */
/* If setenv(3) has limited control over the environment */
void            unsetenv(const char *env)
{
	char          **envp;
	char           *savp;
	int				rc;

	savp = env_value(env);
	if (savp != (char *)0)
	{
		rc = was_allocated(savp);
		/* Copy environment down */
		for (envp = environ; *envp != (char *)0; envp++)
			{
			if (*envp == savp)
				break;
			}
		assert(*envp == savp);
		for (; envp[1] != (char *)0; envp++)
			envp[0] = envp[1];
		envp[0] = (char *)0;
		if (rc == SETENV_SUCCESS)
			free(savp);
	}
}

#endif	/* RADICAL_SETENV */

#ifdef TEST

#include <stdio.h>

#define DIM(x)		(sizeof(x)/sizeof(*(x)))
#define MIN(a, b)	(((a) < (b)) ? (a) : (b))
#define MAX(a, b)	(((a) > (b)) ? (a) : (b))

static char    *newenv[] =
{
	"HOME=/tmp/junk",
	"AARDVARK=\"abelone\"",
	"ZULU=Greenwich Mean Time",
	"TERM=junk",
	"WIDGET01=elephants",
	"WIDGET02=elephants01",
	"MAILER=femaler",
	"WIDGET01=elephants02",
	"WIDGET02=elephants03",
	"WIDGET01=elephants04",
	"HOME_01=/tmp/junk",
	"PATH_01=/junk:/junk2",
	"WIDGET01_01=elephants",
	"AARDVARK_01=\"abelone\"",
	"WIDGET02_01=elephants01",
	"MAILER_01=femaler",
	"WIDGET01_01=elephants02",
	"WIDGET02_01=elephants03",
	"WIDGET01_01=elephants04",
	"ZULU_01=Native of Natal, South Africa",
};

static char    *oldenv[] =
{
	"HOME",
	"PATH",
	"AARDVARK",
	"ZULU",
};

struct Bounds
{
	int             lo;
	int             hi;
};

struct Bounds   bounds[] =
{
	{0, 8},
	{4, 12},
	{7, 20},
};

static void     chk_environ()
{
	char          **envp;

	PRINTF(("** DUMP ENVIRONMENT **\n"));
	for (envp = environ; *envp != (char *)0; envp++)
		PRINTF(("%s\n", *envp));
	PRINTF(("\n"));
	fflush(stdout);
}

/* Checking getenv() */
static void     chk_getenv()
{
	int             i;
	char           *s;

	for (i = 0; i < DIM(oldenv); i++)
	{
		s = getenv(oldenv[i]);
		if (s == (char *)0)
			PRINTF(("getenv(%s) did not find it\n", oldenv[i]));
		else
			PRINTF(("getenv(%s)=<<%s>>\n", oldenv[i], s));
	}
	PRINTF(("getenv() OK\n\n"));
	fflush(stdout);
}

static void chk_compare()
{
#ifdef RADICAL_SETENV
	/* Check comparison code */
	PRINTF(("compare equals: %d\n",
		   env_compare(newenv[0], newenv[0])));
	PRINTF(("compare non-equals: %d\n",
		   env_compare(newenv[0], newenv[1])));
	PRINTF(("compare non-equals (reversed): %d\n",
		   env_compare(newenv[1], newenv[0])));
	PRINTF(("compare sub-string: %d\n",
		   env_compare("AAAA=aaa", "AAA=aaa")));
	PRINTF(("compare sub-string (reversed): %d\n",
		   env_compare("AAA=aaa", "AAAA=aaa")));
	PRINTF(("compare getenv-style (==): %d\n",
		   env_compare("AAAA", "AAAA=aaa")));
	PRINTF(("compare getenv-style (!=): %d\n",
		   env_compare("BAAA", "AAAA=aaa")));
	PRINTF(("compare getenv-style (sub-str): %d\n",
		   env_compare("AAA", "AAAA=aaa")));
	PRINTF(("compare getenv-style (sup-str): %d\n",
		   env_compare("AAAAA", "AAAA=aaa")));
	PRINTF(("compare sub-string: %d (should be negative)\n",
		   env_compare("TERM=aaa", "TERMCAP=aaa")));
	PRINTF(("Comparisons OK\n\n"));
	fflush(stdout);
#endif	/* RADICAL_SETENV */
}

static void     chk_unsetenv()
{
	int             j;
	int             k;
	int             n;

	k = 0;
	n = MIN(DIM(newenv), bounds[0].hi);
	for (j = bounds[0].lo; j < n; j++)
	{
		unsetenv(newenv[j]);
		PRINTF(("%d -- unsetenv(\"%s\")\n", ++k, newenv[j]));
	}

	PRINTF(("%d unsetenv() calls complete\n\n", k));
	fflush(stdout);
	chk_environ();
}

static void     chk_setenv()
{
	int             i;
	int             j;
	int             k;
	int             n;
	int             fails;

	fails = 0;
	k = 0;
	for (i = 0; i < DIM(bounds); i++)
	{
		n = MIN(DIM(newenv), bounds[i].hi);
		for (j = bounds[i].lo; j < n; j++)
		{
			k++;
			if (setenv(newenv[j]) != 0)
			{
				fails++;
				PRINTF(("Failed -- %d setenv(\"%s\")\n", k, newenv[j]));
			}
			else
				PRINTF(("OK     -- %d setenv(\"%s\")\n", k, newenv[j]));
		}
	}

	PRINTF(("setenv() calls complete -- %d failures\n\n", fails));
	fflush(stdout);
}

static void chk_execute()
{
#ifdef NO_EXECUTE
	PRINTF(("\nChecking environment for executed programs -- suppressed!\n"));
#else
	PRINTF(("\nChecking environment for executed programs\n"));
	fflush(stdout);
	if (system("env") != 0)
		PRINTF(("** Failed to exec env program\n"));
	else
		PRINTF(("Executed 'env' program OK\n"));
#endif	/* NO_EXECUTE */
}

int             main(int argc, char **argv)
{
	chk_compare();
	chk_environ();
	chk_getenv();
	chk_setenv();
	chk_unsetenv();
	chk_getenv();
	chk_environ();
	chk_execute();
	PRINTF(("All tests completed OK\n"));
	return(0);
}

#endif	/* TEST */
