/*
 * ak_launcher - utility to launch N commands throttled so that not more than M processes are active at any time. 
 *
 * Author: Art S. Kagel, Oninit, LLC
 * Created: 2007-12-04
 * 
 * $Revision: 3.2 $ $Date: 2014/08/19 18:37:32 $
 * $Header: /home/art/Desktop/GoogleDrive/iiug/myexport/RCS/ak_launcher.c,v 3.2 2014/08/19 18:37:32 art Exp $
 */

#include <stdlib.h>
#include <signal.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>
#include <errno.h>
#include <sys/types.h>
#include <sys/time.h>
#include <time.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <libgen.h>

#define INIT_QUEUE 100
#define ADD_QUEUE 100

typedef enum { NormalExit, AbortedExit } estat;

typedef struct children_s {
    pid_t pid;
    char *cmd;
    struct timeval startup, exited;
    estat exit_type;
    int exit_code;
} children_t;

/* Prototypes. */
void launch();
int whichpid( const void *left, const void *right );
void child_handler( );
char *timediff( struct timeval start, struct timeval end );


/* Globals. */
int max_children = 5;  /* Maximum concurrent children. */
int ramp_at = 0;	/* Minimum concurrent children if more are queued. */
children_t *queue = (children_t *)NULL, *running = (children_t *)NULL;
int queue_size = 0, have_root = 0, in_queue = 0, queue_waiting = 0;
int queue_cur = 0, running_cur = 0, active = 0, verbose = 0, have_shell = 0;
char shell[2049] = "";
char *RCSHeader = "$Header: /home/art/Desktop/GoogleDrive/iiug/myexport/RCS/ak_launcher.c,v 3.2 2014/08/19 18:37:32 art Exp $";

void usage( char *prog )
{
    fprintf( stderr, "Usage: %s [-v] [-i infile] [-m max_chuildren] [-r min_children] \n", prog );
    fprintf( stderr, "\t\t[-c cmd start|-s [shell]]\n" );
    fprintf( stderr, "\t-v - Enable verbose execution trace.\n" );
    fprintf( stderr, "\t-i - Read input lines from file instead of stdin.\n" );
    fprintf( stderr, "\t-m - Maximum number of concurrent children to permit. (Default: 5) \n" );
    fprintf( stderr, "\t-r - Minimum number of outstanding children before launching more. \n" );
    fprintf( stderr, "\t    (Default: max-1) \n" );
    fprintf( stderr, "\t-c - Command string to prepend to each line read from stdin to form \n" );
    fprintf( stderr, "\t-s - Run command strings under a shell.  Default shell: $SHELL.\n" );
    fprintf( stderr, "\t    command.\n" );
    fprintf( stderr, "\nExecutes each line read from stdin as an OS command.  Throttles the number of \n" );
    fprintf( stderr, "concurrent commands to limit system impact.  Optionally prepends a fixed \n" );
    fprintf( stderr, "command string to each line of variable input. \n" );
}

int main( int argc, char **argv )
{
    int ch, rootlen = 0, shell_len = 0, have_file = 0;
    char line[10240], root_cmd[1024];
    FILE *infile = stdin;
    char filename[2049];

    while ((ch = getopt( argc, argv, "h?vm:r:c:s::" )) != EOF) {
	switch (ch) {
	case 'i':
	    snprintf( filename, sizeof filename, "%s", optarg );
	    break;
	case 'v':
	    verbose = 1;
	    fprintf( stderr, "-v processed.\n" );
	    have_file = 1;
	    break;
        case 's':
	    if (have_root) {
		fprintf( stderr, "-s & -c are mutually exclusive!\n" );
		usage( basename( argv[0] ) );
		return 7;
	    }
	    if (verbose) fprintf( stderr, "-s processed. optarg = %p (%s), optind = %d\n", optarg, optarg, optind );
	    if (optarg != (char *)NULL) {
		snprintf( shell, sizeof shell, "%s", optarg );
	    } else {
		snprintf( shell, sizeof shell, "%s", getenv( "SHELL" ) );
	    }
	    shell_len = strlen( (const char *)shell );
	    have_shell = 1;
	    break;
        case 'c':
	    if (have_shell) {
		fprintf( stderr, "-s & -c are mutually exclusive!\n" );
		usage( basename( argv[0] ) );
		return 8;
	    }
	    if (verbose) fprintf( stderr, "-c processed.\n" );
	    if (strlen( (const char *)optarg ) >= sizeof root_cmd) {
		fprintf( stderr, "Root command too long!\n" );
		usage( basename( argv[0] ) );
		return 1;
	    }
	    snprintf( root_cmd, sizeof root_cmd, "%s", optarg );
	    rootlen = strlen( (const char *)root_cmd );
	    have_root = 1;
	    break;
	case 'm':
	    if (verbose) fprintf( stderr, "-m processed.\n" );
	    max_children = atoi( optarg );
	    if (max_children <= 0) {
		fprintf( stderr, "-m argument out of range (>=1).\n" );
		usage( basename( argv[0] ) );
		return 2;
	    }
	    break;
	case 'r':
	    if (verbose) fprintf( stderr, "-r processed.\n" );
	    ramp_at = atoi( optarg );
	    if (ramp_at < 0) {
		fprintf( stderr, "-r argument out of range (>=1 <=max children).\n" );
		usage( basename( argv[0] ) );
		return 3;
	    }
	    break;
	default:
	    if (verbose) fprintf( stderr, "<default> processed.\n" );	
	    fprintf( stderr, "Invalid argument!\n" );
	case '?':
	case 'h':
	    usage( basename( argv[0] ) );
	    return 4;
	}
    }
    if (ramp_at == 0)
        ramp_at = max_children - 1;
    if (ramp_at >= max_children) {
        fprintf( stderr, "-r argument out of range (>=1 <=max children).\n" );
        usage( basename( argv[0] ) );
        return 5;
    }

    if (have_file == 1) {
	infile = fopen( filename, "r" );
	if (infile == (FILE *)NULL) {
	    fprintf( stderr, "Cannot open input file: %s.\n", filename );
	    exit(1);
	}
    }

    queue_size = INIT_QUEUE;
    queue = malloc( queue_size * sizeof (children_t) );
    for (;;in_queue++) {
        int len;

        fgets( line, sizeof line, infile );
    	if (!feof( infile )) {
	    len = (int)strlen( (const char *)line );
    	    line[len-1] = (char)0;
    	    if (have_shell)
    	        len += shell_len + 10;
    	    else
    	        len += rootlen + 10;
    	    if (verbose)
                fprintf( stderr, "Read: %s.  Len = %d.\n", line, len );
    	    if (in_queue >= queue_size) {
    	        queue_size += ADD_QUEUE;
    	        queue = realloc( queue, queue_size * sizeof (children_t) );
    	    }
    	    queue[in_queue].cmd = malloc( len );
    	    if (have_shell)
                snprintf( queue[in_queue].cmd, len, "%s -c \"%s\"", shell, line );
    	    else if (have_root)
                snprintf( queue[in_queue].cmd, len, "%s %s", root_cmd, line );
            else
                snprintf( queue[in_queue].cmd, len, "%s", line );
            if (verbose)
                fprintf( stderr, "Queued(%d): <%s>\n", in_queue, queue[in_queue].cmd );
	    queue[in_queue].pid = 0;
	    queue[in_queue].startup.tv_sec = 0;
	    queue[in_queue].startup.tv_usec = 0;
	    queue[in_queue].exited.tv_sec = 0;
	    queue[in_queue].exited.tv_usec = 0;
	    queue[in_queue].exit_code = -1;
        } else
            break;
    }
    if (in_queue == 0) {
        usage( basename( argv[0] ) );
        return 0;
    }
    queue_waiting = in_queue;
    running = malloc( in_queue * sizeof (children_t) );
    if (verbose) fprintf( stderr, "%d commands queued.\n", in_queue );

    signal( SIGCHLD, child_handler );
    for (queue_cur = 0; queue_cur < ((max_children < in_queue) ? max_children : in_queue); queue_cur++) {
        if (verbose)
            fprintf( stderr, "Launching child # %d.\n", queue_cur );
        launch( );
    }
    //    signal( SIGCHLD, child_handler );

    while (active)
        sleep(5);
    if (verbose)
        for (active= 0; active < running_cur; active++) {
            fprintf( stderr, 
		     "Task #%d: pid: %d runtime: %s, exit code: %d.\n",
		     active+1,
		     running[active].pid,
		     timediff( running[active].startup, running[active].exited ),
		     running[active].exit_code );
        }
}

char *timediff( struct timeval start, struct timeval end )
{
    static char string[1024];
    struct timeval diff;
    
    diff.tv_sec = end.tv_sec - start.tv_sec;
    diff.tv_usec = end.tv_usec - start.tv_usec;
    if (diff.tv_usec < 0) {
        diff.tv_sec -= 1;
        diff.tv_usec += 1000000;
    }
    snprintf( string, sizeof string, "%ld.%6.6ld seconds", (long)diff.tv_sec, (long)diff.tv_usec );
    
    return string;
}

int whichpid( const void *left, const void *right )
{
    children_t *l= (children_t *)left, *r = (children_t *)right;

    if (l->pid > r->pid)
        return -1;
    else if (r->pid > l->pid)
        return 1;
    else 
        return 0;
}

#define MAXARGS 1024

void parse( char *line_in, char *file, char **args, int *nargs )
{
    char *token, hold, *next;
    int arg = 0;
    char line[2049];
    
    snprintf( line, sizeof line, "%s", line_in );
    token = strtok( line, " \t\n\r" );
    strncpy( file, token, 2048 );
    file[2048] = (char)0;
    do {
        if (!have_shell && (token[0] == '"' || token[0] == '\'')) {
            hold = token[0];
            if (!have_shell) {
                token++;
                next = token;
            } else
                next = token + 1;
            token[strlen( token )] = ' ';  /* put the delimiter back. */
            while (*next && *next != hold)
                next++;
            if (have_shell) {
                fprintf( stderr, "Next: %s.\n", next );
                next++; 
            }
            next++;
            *next = (char)0;
        } else
            next = (char *)NULL;
        args[*nargs] = token;
        (*nargs)++;
        if (*nargs >= MAXARGS) break;
        token = strtok( next, " \t\n\r" );
    } while (token != (char *)NULL);
    args[*nargs] = (char *)NULL;
}


void launch()
{
    pid_t pid;
    char *args[MAXARGS + 1];
    char file[2049];
    int nargs;

    memcpy( (void *)&running[running_cur], (const void *)&queue[queue_cur], sizeof (children_t) );
    parse( running[running_cur].cmd, file, args, &nargs );
    pid = fork();
    if (pid == 0) {
        /* Child block */
        if (verbose)
            fprintf( stderr, "Launching: <%s>\n", running[running_cur].cmd );
        signal( SIGCHLD, SIG_IGN );
        execvp( file, args );
        if (verbose)
            fprintf( stderr, 
                     "Error (%d) encountered execing queue id %d: %s\n", 
                     errno,
                     running_cur,
                     running[running_cur].cmd );
        if (verbose)
            fprintf( stderr, 
                     "Command: %s\n", 
                     file );
        exit( 6 );
    } else {
        if (verbose)
            fprintf( stderr, "In parent.  Launched child #%ld.\n", (long)pid );
        running[running_cur].pid = pid;
        gettimeofday( &running[running_cur].startup, NULL );
        running_cur++;
        active++;
        queue_waiting--;
        qsort( running, running_cur, sizeof (children_t), whichpid );
    }
}

void child_handler( int sig )
{
    children_t *found, key;
    int status, options;
    pid_t pid;

    if (verbose) fprintf( stderr, "Entering child_handler.\n" );
    options = WNOHANG;
    while ((pid = waitpid( -1, &status, options )) > 0) {
        if (verbose) 
            fprintf( stderr, 
                     "Pid: %d caught. %s %d.  Active = %d.\n",
                     pid,
                     WIFEXITED( status ) ? "exited" : WIFSIGNALED( status ) ? "killed" : "unknown",
                     WIFEXITED( status ) ? WEXITSTATUS( status ) : WIFSIGNALED( status ) ?  WTERMSIG( status ): -1,
                     active );
        if (!WIFEXITED( status ) && !WIFSIGNALED( status )) {
            if (verbose) fprintf( stderr, "Pid %d signaled status %d.  Still active.\n", pid, status );
            continue;  /* Still running.  Perhaps suspended. */
        }
        key.pid = pid;
    	found = bsearch( &key, running, running_cur, sizeof (children_t), whichpid );
        if (found == (children_t *)NULL) {
            fprintf( stderr, "Child pid %d not found in running queue.\n", pid );
            continue;
        }
	    
        gettimeofday( &found->exited, NULL );
        if (WIFEXITED( status )) {
            found->exit_code = WEXITSTATUS( status );  //ASK need to fix this
            found->exit_type = NormalExit;
        } else {
            found->exit_code = WTERMSIG( status );
            found->exit_type = AbortedExit;
        }
        active--;
        if (verbose) fprintf( stderr, "Decrimenting active = %d.\n", active );
    }
    if (active < ramp_at)  {
    	if (active < 0) active = 0;
	while (active < max_children && queue_cur < in_queue) {
	    if (verbose)
		fprintf( stderr, "child_handler launching child # %d.\n", queue_cur );
	    launch();
	    queue_cur++;
	}
    }
    if (verbose)
        fprintf( stderr, 
                 "Leaving child_handler.  Active = %d, queue_cur = %d.\n", 
                 active,
                 queue_cur );
    signal( SIGCHLD, child_handler );
}
