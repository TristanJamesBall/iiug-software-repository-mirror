#include <stdio.h>
#include <time.h>

extern	int	getopt	();
extern	char*	optarg;
extern	int	errno;

char*	print_date		();
int	read_tape_header 	();

#define ARCH_TAPE       99
#define LOG_TAPE        100
#define BADHEADER       101
#define BADBLOCKSIZE    102

#define PG_TAPEHDR      -1L                     /* tape header page     */
#define PG_LOGHDR       -2L                     /* logical log hdr page */
#define PG_TRAILER      -3L                     /* trailing hdr page    */
#define PG_BEGINBPG     -4L                     /* tape Blob log header */
#define PG_ENDBPG       -5L                     /* tape Blob log trailer*/

#define BSYSTEM         0x0000                  /* system backup        */
#define BAUTOLOG        0x0001                  /* auto back up of llog */
#define BPILOT          0x0002                  /* continuous back up   */
#define BLGCLOGS        0x0004                  /* logical log backup tape */
#define BINCARCH        0x0008                  /* incremental archive tape*/
#define BSYSMIRR        0x0010                  /* system mirror flag   */

typedef	long	int4;
typedef short	int2;

typedef struct page
    {
    int4 pg_addr;       /* physical page address        */
    int4 pg_stamp;      /* time stamp counter           */
    int2 pg_nslots;     /* number of slots used         */
    int2 pg_flags;      /* flag bits                    */
    int2 pg_frptr;      /* first free byte              */
    int2 pg_frcnt;      /* number of bytes free         */
    int4 pg_next;       /* for btrees = next node at same level */
    int4 pg_prev;
} page_t;

typedef struct archive
    {
    int4 ar_realtime;           /* real time when archive begins */
    int4 ar_timestamp;          /* timestamp when archive begins */
    int4 ar_logid;              /* log unique id when archive begins */
    int4 ar_logpos;             /* logical log pos at beginning of archive */
} archive_t;

#define PG_TYPE(x) (x & 0x1f)   /* Where to find the page type in pg_flags */

/************************************************************************/

main (int argc, char* argv[])
{
    char*	tape_dev = NULL;
    FILE*	tape_fd;
    int		ch, errflg = 0;

    while ((ch = getopt (argc, argv, "t:")) != -1) {
	switch (ch) {
	    case 't':	tape_dev = optarg;	break;

	    default:	errflg++;		break;
	}
    }

    if (errflg || !tape_dev) {
	fprintf (stderr, "Usage: tbheader -t <tape_dev>\n");
	exit (1);
    }

    if ((tape_fd = fopen (tape_dev, "r")) == NULL) {
	fprintf (stderr, "Failed: Opening tape device %s\n", tape_dev);
	exit (1);
    }

    exit (read_tape_header (tape_fd));
}

/************************************************************************/

int read_tape_header (FILE* tape_fd)
{
    short	tapetype;
    page_t	page;
    archive_t 	archive;
    int		i;

    if (fread (&page, sizeof (page), 1, tape_fd) != 1) {
	fprintf (stderr, "Failed: Reading page header - errno = %d\n", errno);
	return (-1);
    }

    if (page.pg_addr != PG_TAPEHDR) {
	fprintf (stderr, "Failed: Bad page header\n");
	return (-1);
    }

    printf ("TAPE HEADER INFO:\n");

    if (page.pg_flags&BSYSMIRR) {
	printf ("\tMirror flag is on.\n");
	page.pg_flags &= ~BSYSMIRR;
    }

    switch (page.pg_flags) {
	default:	printf ("\t-*-UNKNOWN-*-\n");
			return (-1);

	case BSYSTEM:	printf ("\tSystem Backup Tape\n");
			tapetype = ARCH_TAPE;
			break;

	case BAUTOLOG:	printf ("\tAuto Log Backup Tape\n");
			tapetype = LOG_TAPE;
			break;

	case BPILOT:	printf ("\tContinuous Log Backup Tape\n");
			tapetype = LOG_TAPE;
			break;

	case BLGCLOGS:	printf ("\tLog Backup Tape\n");
                        tapetype = LOG_TAPE;
                        break;

	case BINCARCH:
	    printf ("\tIncremental Archive Tape. Level %d, Part %d\n",
			page.pg_nslots, page.pg_frcnt);
	    for (i = 0; i <= page.pg_nslots; i++) {
		if (fread (&archive, sizeof (archive), 1, tape_fd) != 1) {
		    fprintf (stderr,
			     "Failed: Reading acrhive record - errno = %d\n",
			     errno);
		    return (-1);
		}
	    }

	    printf ("\tCreated on %s", print_date (archive.ar_realtime));
	    tapetype = ARCH_TAPE;
	    break;
    }

    printf ("\tTape block size is %dk\n", page.pg_next);
    printf ("\tTape size is %dk\n", page.pg_prev);

    if (tapetype == LOG_TAPE) {
	printf ("\tTape %d created on %s",	page.pg_frcnt,
						print_date (page.pg_stamp));
    }

    return (0);
}	

/************************************************************************/

char* print_date(long datetime)
{
    struct tm   *tm;
    struct tm   *localtime();
    static char  datestr[20];

    tm = localtime(&datetime);

/*    sprintf(datestr, "%02d/%02d/%02d", tm->tm_year, tm->tm_mon+1, tm->tm_mday);
    datestr[8] = datestr[9] = ' ';
    sprintf(&datestr[9], "%02d:%02d:%02d", tm->tm_hour, tm->tm_min, tm->tm_sec);

    return (datestr);
    */
    return (asctime (tm));
}

