#include <sys/types.h>
#include <stdio.h>
#include <errno.h>
#include <fcntl.h>
#include <memory.h>
#include <unistd.h>

#define ALIGN(x,y)      (((x)+(y)-1)&(-(y)))

char *Trunc();

char *disk;
long size_of_disk = 0x7fffffff/1024;
long blk_size = 60;		/* 32K */
long offset=0;
long nops=0;

int testread=0;
int testwrite=0;
int randomize=0;
int seed=0;

#include <sys/time.h>
 
#define START_CLOCK(t)\
        { struct timeval tval; \
          gettimeofday(&tval, (void *)0); \
          t = tval.tv_sec; }
 
#define ELAPSED_TIME(st, et)\
        { struct timeval tval; \
          gettimeofday(&tval, (void *)0); \
          et = 1000000 * (tval.tv_sec - st) + tval.tv_usec; }

int fd;
char *buf;
long nbytes;
char *malloc();
long start_time, end_time;
	
main(argc, argv)
    int argc;
    char *argv[];
{
    if (procopts(argc, argv))
	{
	pusage();
	exit(1);
	}
    
    buf = malloc((unsigned)(blk_size+1024));
    if (buf == NULL)
	{
	perror("Error malloc'ing buffer.\n");
	exit(1);
	}

    buf = (char *)ALIGN((long)buf, 1024);
    memset(buf, 0, blk_size);

    fd = open(disk, O_RDWR);
    if (fd < 0)
	{
	char err[80];
	sprintf(err, "Error opening device '%s'\n", disk);
	perror(err);
	exit(1);
	}

    if (testread) Read();
    if (testwrite) Write();
	
    close(fd);

done:
    exit(0) ;
}

procopts(argc, argv)
    int argc;
    char *argv[];
{
    char *ap;
    int cnt = 1;

    if (argc < 2)
	return -1;

    while (cnt < argc)
	{
	ap = argv[cnt];
	if (*ap != '-')
	    {
            disk = argv[cnt++];
	    continue;
	    }

	ap = argv[cnt]+1;
	switch (*ap)
	    {
	    case 's':
		sscanf(argv[cnt+1], "%d", &size_of_disk);
		cnt += 2;
		break;
	    case 'o':
		sscanf(argv[cnt+1], "%d", &offset);
		cnt += 2;
		break;
	    case 'b':
		sscanf(argv[cnt+1], "%d", &blk_size);
		cnt += 2;
		break;
	    case 'R':
	        if (!strcmp("RW",ap)) testread=testwrite=1;
	        else testread=1;
		cnt += 1;
		break;
	    case 'W':
	        if (!strcmp("WR",ap)) testread=testwrite=1;
	        else testwrite=1;
		cnt += 1;
		break;
            case 'r':
                if (!strcmp("random",ap)) {
                  randomize = 1;
                  sscanf(argv[cnt+1], "%d", &seed);
		  srand(seed);
                  cnt += 2;
                  break;
		}
	    default:
		printf("Huh? '%s'\n", ap);
		return -1;
	    }
	}

    offset *= 1024;
    blk_size *= 1024;
    size_of_disk *= 1024;

    if (!(testread || testwrite)) {
	printf("Specify one of -R,-W or -RW\n\n");
	return -1;
    }

    return 0;
}

pusage()
{
    printf("\n");
    printf("diskspeed [-R|-W|-RW] path -s disk_size -o offset -b blksize [-random seed]\n");
    printf("\t- at least one of -R,-W,-RW must be specified\n");
    printf("\t- disk size, offset, blksize are in Kbytes\n");
    printf("\t- specifying random is optional\n");
    printf("\n");
}

Write()
{
    int seekto = offset;
    nops = 0;
    nbytes = 0;

    START_CLOCK(start_time);

    lseek(fd, seekto, SEEK_SET);

    while (nbytes < size_of_disk)
	{
	int nb;
	
	if (randomize)
	  lseek(fd, seekto, SEEK_SET);

	do
	    {
	    nb = write(fd, buf, blk_size);
	    } while ((nb == -1) && (errno == EINTR));
	if (nb != blk_size)
	    {
	    perror("Error writing to disk.\n");
	    if (randomize) printf("seekto = %d\n", seekto);
	    return -1;
	    }
	nbytes+= blk_size;
	nops++;

	if (randomize) 
	  {
	  int nblks = size_of_disk / blk_size;
	  seekto = offset + (rand() % (nblks+1))*blk_size;
	  }
	}
    
    ELAPSED_TIME(start_time, end_time);

    printf("%s [W]:  %d MB in %.3f secs, Rate: %.3f MB/sec, IO: %.3f ios/sec\n", Trunc(disk),  nbytes/(1024*1024), ((float)end_time)/1000000.0, (nbytes/(1024*1024))/(((float)end_time)/1000000.0), nops/(((float)end_time)/1000000.0));
}

Read()
{
    int seekto = offset;
    START_CLOCK(start_time);

    nops = 0;
    nbytes = 0;

    lseek(fd, seekto, SEEK_SET);

    while (nbytes < size_of_disk)
	{
	int nb;

	if (randomize)
	  lseek(fd, seekto, SEEK_SET);

	do
	    {
	    nb = read(fd, buf, blk_size);
	    } while ((nb == -1) && (errno == EINTR));
	
	if (nb < 0)
	    {
	    perror("Error reading from disk.\n");
	    if (randomize) printf("seekto = %d\n", seekto);
	    return -1;
	    }

	nbytes += blk_size;
	nops++;

	if (randomize) {
	  int nblks = size_of_disk / blk_size;
	  seekto = offset + (rand() % (nblks+1))*blk_size;
        }
	else 
	  seekto += blk_size;
	}

    ELAPSED_TIME(start_time, end_time);

    printf("%s [R]:  %d MB in %.3f secs, Rate: %.3f MB/sec, IO: %.3f ios/sec\n", Trunc(disk),  nbytes/(1024*1024), ((float)end_time)/1000000.0, (nbytes/(1024*1024))/(((float)end_time)/1000000.0), nops/(((float)end_time)/1000000.0));
}

char *Trunc(pdisk)
char *pdisk;
{
  char* p=pdisk + strlen(pdisk)-1;
  while (*p != '/' && p != pdisk) p--;
  return p+1;
}
