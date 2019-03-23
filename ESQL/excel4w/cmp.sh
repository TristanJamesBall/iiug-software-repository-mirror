#!/usr/bin/ksh
# This is for 64 bit system compilation.
# For 32 bit system, remove the "-DV64" switch
. c4gl -DV64 -w testxls.4gl xlsfuncs.ec -o testxls
