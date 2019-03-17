#include <stdio.h>
#include <stdarg.h>
#include <time.h>
#include <unistd.h>
#include <sys/types.h>

FILE *GSERVLOG = stderr;
char *GSPARG = "Unknown";

void gservlog(char *fmt, ...)
{
  va_list args;
  static char *mon[] = {"Jan","Feb","Mar","Apr","May","Jun",
                        "Jul","Aug","Sep","Oct","Nov","Dec"};

  long x = time(NULL);
  struct tm *tml;
  
  tml = localtime(&x);
  lockf(fileno(GSERVLOG),F_LOCK,0);
  fprintf(GSERVLOG,"%s %.2d %.2d:%.2d:%.2d %s:",mon[tml->tm_mon],
    tml->tm_mday,tml->tm_hour,tml->tm_min,tml->tm_sec,GSPARG);
  va_start(args,fmt);
  vfprintf(GSERVLOG,fmt,args);
  va_end(args);
  rewind(GSERVLOG);
  lockf(fileno(GSERVLOG),F_ULOCK,0);
}

