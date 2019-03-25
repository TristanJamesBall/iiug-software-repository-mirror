/*
 * Program to do disk writes for performance measurements
 * Usage: writer [-b bufsize] [-n nloops] [-m min] [-M max]
 *        [-v] [-s seed|=seq|file] file
 * The three write modes are:
 *  -s seed  --do random writes, seed the generator using seed
 *  -s =seq  --do sequential writes
 *  -s file  --write file to get buffer numbers to write
 * The default is random writes with seed of 0.
 */

#include <stdio.h>

int bufsize = 2048;     /* write buffer size */
long nloops = 1000;     /* number of writes */
long min = 0;           /* minimum buffer offset to write */
long max = 51200;       /* maximum buffer offset to write */
char *file;             /* file to write from */
int verbose;            /* if set, print buffer numbers being written */
int sequential;         /* if set, do sequential writes */
FILE *sfile;            /* if set, file sfile to get buffer numbers */
int seed;               /* otherwise use seed to do random writes */

extern long atol();

void
perror_exit(s)
    char *s;
{
    perror(s);
    exit(2);
}

void
usage()
{
    fprintf(stderr,
    "usage: writer [-b bufsize] [-n nloops] [-m min] [-M max] [-v] [-s seed|=seq|file] file\n");
    exit(1);
}

long
scaled_atol(s)
    char *s;
{
    int sl;
    long n;

    n = atol(s);
    sl = strlen(s);
    if (sl)
        {
        switch (s[sl-1])
            {
            case 'b':
                n *= 512;
                break;
            case 'k':
                n *= 1024;
                break;
            }
        }
    return n;
}

void
getargs(argc, argv)
    char **argv;
{
    extern char *optarg;
    extern int optind;
    int i;

    while ((i = getopt(argc, argv, "b:n:m:M:vs:")) != -1)
        {
        switch (i)
            {
            case 'h':
            case '?':
                usage();
                break;
            case 'b':
                bufsize = scaled_atol(optarg);
                break;
            case 'n':
                nloops = atol(optarg);
                break;
            case 'm':
                min = atol(optarg);
                break;
            case 'M':
                max = atol(optarg);
                break;
            case 'v':
                verbose = 1;
                break;
            case 's':
                if (sequential || sfile)
                    usage();
                if (strcmp(optarg, "=seq") == 0)
                    sequential = 1;
                else if (sfile = fopen(optarg, "r"))
                    ;
                else
                    seed = atoi(optarg);
                break;
            }
        }

    if (optind != (argc-1))
        usage();
    file = argv[optind];
}

main(argc, argv)
    char **argv;
{
    long i, n;
    int fd;
    char *buf, *malloc();

    getargs(argc, argv);

    if ((fd = open(file, 1)) < 0)
        perror_exit("open");

    if ((buf = malloc(bufsize)) == 0)
        perror_exit("malloc");

    if (!sequential && !sfile)
        srand(seed);

    n = min;
    for (i = 0; i < nloops; i++)
        {
        int nwrite;

        /*
         * Do a write
         */
        if (verbose)
            printf("%ld\n", n);

        if (lseek(fd, (long) n * bufsize, 0) < 0)
            perror_exit("lseek");

        nwrite = write(fd, buf, bufsize);

        if (nwrite < 0)
            perror_exit("write");
        if (nwrite != bufsize)
            perror_exit("short write");

        /*
         * Determine next buffer to write
         */
        if (sequential)
            {
            n = (n+1) % max;
            if (n == 0)
                n = min;
            }
        else if (sfile)
            {
            if (fscanf(sfile, "%d\n", &n) != 1)
                break;
            }
        else
            {
            n = rand() % max + min;
            }
        }
    return 0;
}
