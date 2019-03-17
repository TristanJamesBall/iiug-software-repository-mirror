#
# If multiple servers are to be monitored change SERVER to server name
# where the monitor database exists and run on each server.
# Make sure the instance can connect to the server where monitor has been created.
#
create synonym "informix".tabhist for monitor@SERVER:"informix".tabhist;
create synonym "informix".dbshist for monitor@SERVER:"informix".dbshist;
create synonym "informix".syshist for monitor@SERVER:"informix".syshist;
create synonym "informix".dbssumm for monitor@SERVER:"informix".dbssumm;
create synonym "informix".tabsumm for monitor@SERVER:"informix".tabsumm;
