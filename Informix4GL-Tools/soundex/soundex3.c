#include <stdio.h>
#include <ctype.h>

#define TRUE    1
#define FALSE   0

#define DEFAULT_DICT    "/usr/dict/words"
#define PATTERN_SIZE    6

#define my_toupper(x)   (islower(x) ? toupper(x) : (x))

static char     lookup[] = {
    '0',    /* A */
    '1',    /* B */
    '2',    /* C */
    '3',    /* D */
    '0',    /* E */
    '1',    /* F */
    '2',    /* G */
    '0',    /* H */
    '0',    /* I */
    '2',    /* J */
    '2',    /* K */
    '4',    /* L */
    '5',    /* M */
    '5',    /* N */
    '0',    /* O */
    '1',    /* P */
    '0',    /* Q */
    '6',    /* R */
    '2',    /* S */
    '3',    /* T */
    '0',    /* U */
    '1',    /* V */
    '0',    /* W */
    '2',    /* X */
    '0',    /* Y */
    '2',    /* Z */
};

char    *soundex();


main (argc, argv)
int argc;
char *argv[];
{
    int count;
    char pattern[PATTERN_SIZE];
    FILE *fp, *fopen();

    if (argc < 2)
    {
        fprintf (stderr, "Usage: %s word [ - | wordlist ...]\n",
        argv[0]);
        fprintf (stderr, "       use \"-\" to read from stdin.\n");
        exit (1);
    }

    strcpy (pattern, soundex(argv[1]));

    if (argc == 2)          /* use default dictionary */
    {
        if ((fp = fopen (DEFAULT_DICT, "r")) == NULL)
        {
            fprintf (stderr, "%s: Cannot open %s for reading\n",
            argv[0], DEFAULT_DICT);
        }
        else
        {
            match (fp, pattern);
            fclose(fp);
        }
    }
    else                    /* use specified dictionaries */
    {
        for (count = 2 ; count < argc ; count++)
        {
            if (strcmp (argv[count], "-") == 0)
            {
                match (stdin, pattern);
            }
            else if ((fp = fopen (argv[count], "r")) == NULL)
            {
                fprintf (stderr, "%s: Cannot open %s for reading\n",
                         argv[0], argv[count]);
            }
            else
            {
                match (fp, pattern);
                fclose(fp);
            }
        }
    }
    exit (0);
}

/************************************************************************
/*
/*
/************************************************************************/

int match (fp, pattern)
register FILE *fp;
register char *pattern;
{
    char    word[BUFSIZ];
    register char *wordp = &word[0];

    /* read all words before our stuff */
    while (fgets(wordp, BUFSIZ - 1,fp) != NULL && *pattern != my_toupper
    (*wordp))
    ;

    if (wordp == NULL)
        return (FALSE);

    word[strlen(word) - 1] = '\0';          /* remove the \n */
    if (the_same (pattern, soundex(wordp)))
    {
        puts (word);
    }

    while (fgets(wordp, BUFSIZ - 1,fp) != NULL)
    {
        if (*pattern != my_toupper (*wordp))    /* give it up */
        {
            break;
        }
        word[strlen(word) - 1] = '\0';          /* remove the \n */
        if (the_same (pattern, soundex(wordp)))
        {
            puts (word);
        }
    }
    return (TRUE);
}



/************************************************************************
/*
/*
/************************************************************************/

int the_same (str1, str2)
register char *str1;
register char *str2;
{
    while (*(str1++) == *(str2++))
        if (*str1 == '\0')
            return (TRUE);
    return (FALSE);
}


/*
**      SOUNDEX CODING
**
**      Rules:
**      1.      Retain the first letter; ignore non-alphabetic characters.
**      2.      Replace second and subsequent characters by a group code.
**              Group   Letters
**              1               BFPV
**              2               CGJKSXZ
**              3               DT
**              4               L
**              5               MN
**              6               R
**      3.      Do not repeat digits
**      4.      Truncate or ser-pad to 4-character result.
**
**      Originally formatted with tabstops set at 4 spaces -- you were
warned!
**
**      Code by: Jonathan Leffler (john@sphinx.co.uk)
**      This code is shareware -- I wrote it; you can have it for free
**      if you supply it to anyone else who wants it for free.
**
**      BUGS: Assumes ASCII
*/

/*
**      Soundex for arbitrary number of characters of information
*/
char    *soundex(str)
char    *str;   /* In: String to be converted */
{
    static  char    buff[PATTERN_SIZE +1];
    register char   *s;
    register char   *t;
    char    c;
    char    l;

    t = &buff[0];

    for (s = str; ((c = *s) != '\0') && t < &buff[PATTERN_SIZE]; s++)
    {
        if (!isascii(c))
            continue;
        if (!isalpha(c))
            continue;
        if (islower(c))
            c = toupper(c);
        if (t == &buff[0])
        {
            l = *t++ = c;
            continue;
        }
        c = lookup[c-'A'];
        if (c != '0' && c != l)
            l = *t++ = c;
    }
    while (t < &buff[PATTERN_SIZE])
        *t++ = '0';
    *t = '\0';
    return(&buff[0]);
}
