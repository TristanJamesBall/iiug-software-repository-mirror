# NOTE: Derived from ../../lib/POSIX.pm.
# Changes made here will be lost when autosplit again.
# See AutoSplit.pm.
package POSIX;

#line 912 "../../lib/POSIX.pm (autosplit into ../../lib/auto/POSIX/sleep.al)"
sub sleep {
    usage "sleep(seconds)" if @_ != 1;
    sleep($_[0]);
}

# end of POSIX::sleep
1;
