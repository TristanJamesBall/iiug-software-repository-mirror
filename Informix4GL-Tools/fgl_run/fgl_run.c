/*   fgl_run.c
 *
 *
 *   Summary:  C Functions to run system commands from I4GL
 *
 *   Environment:  SunOS 4.1, Informix-4GL
 *
 *   Submitted by:  Harry Bochner <bochner@das.harvard.edu>
 *
 *
 *   Immeditately prior to executing a system command with the RUN statement,
 *   Informix-4GL sets up the terminal for "normal" processing.  This usually
 *   results in at least a screen clear, which is often unnecessary or
 *   unwanted.
 *
 *   These routines demonstrate one method of using C function calls to run
 *   system commands that will perform no terminal I/O.  They should be
 *   tailored for your specific application.
 *
 */


#include <sgtty.h>
#include <signal.h>
#include <sys/wait.h>


/* run_var: construct a cmd with two variable arguments, and pass it
 * to the shell.
 * This could be done in 4gl, using the 'run' cmd, but this leads to
 * unnecessary screen clearing and redisplay when the cmd is silent.
 */
run_var(argcnt)
int argcnt;
{
    run_x();
    return(0);
}


/* alternate entry point for run_var, for cases where you need to look at
 * the status returned by the system() call.
 */
run_status(argcnt)
int argcnt;
{
    retint((long) run_x());
    return(1);
}


run_x()
{   char from[201], to[201], name[101], cmd[400];
    struct sgttyb oldtty, newtty;
    void (*sig)();
    int ret_val;

    popquote(to, 200);
    popquote(from, 200);
    popquote(name, 100);

    trimstr(to);
    trimstr(from);
    trimstr(name);

    strcpy(cmd, name);
    strcat(cmd, " ");
    strcat(cmd, from);
    strcat(cmd, " ");
    strcat(cmd, to);

    /* make sure terminal settings are normal */
    ioctl(1, TIOCGETP, &oldtty);
    newtty = oldtty;
    newtty.sg_flags |= CRMOD|ECHO;
    newtty.sg_flags &= ~(RAW|CBREAK);
    ioctl(1, TIOCSETP, &newtty);

    /* save and restore handler for stop signal
     * so that ^Z is handled cleanly
     */
    sig = signal(SIGTSTP, SIG_DFL);

    ret_val = system(cmd);

    (void) signal(SIGTSTP, sig);
    ioctl(1, TIOCSETP, &oldtty);    /* restore settings */
    return(ret_val);                /* tell 4gl no values returned */
}


trimstr(p)
char *p;
{   register char *q;

    for (q=p+strlen(p); q > p; )
        if (*--q != ' ') {
            *++q = 0;
            break;
        }
}
