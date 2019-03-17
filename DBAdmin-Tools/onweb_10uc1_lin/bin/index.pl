#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::index;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

sub option_row() {
    my ($option, $link, $ids, $ud, $adxp, $text) = @_;
    my $supported = 0;

    if ($Major_Version == 7 && $ids eq $UI::YES) { $supported = 1; }
    if ($Major_Version == 8 && $adxp eq $UI::YES) { $supported = 1; }
    if ($Major_Version == 9 && $ud eq $UI::YES) { $supported = 1; }

    if ($link eq "" || !$supported) {
	my $color = "#000000";
	if ($supported) {
	    $color = "#FF0000";
	}
	print &list_row(td(font({color=>$color}, $option)),
			td({-align=>'CENTER'}, $ids),
			td({-align=>'CENTER'},$ud),
			td({-align=>'CENTER'},$adxp),  
			td(font({color=>$color}, $text)));
    } else {
	print &list_row(td(a({-href=>$link}, $option)),
			td({-align=>'CENTER'}, $ids),
			td({-align=>'CENTER'},$ud),
			td({-align=>'CENTER'},$adxp),  
			td(a({-href=>$link}, $text)));
    }
}

sub show_dbaccess_options() {
    print &start_section($index::DBACCESS);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');
    &option_row(i($index::DBACCESS_OPTION), &std_sub_href("sql.pl", "query"),
		$UI::YES, $UI::YES, $UI::YES, $index::DBACCESS_OPTION_DESC);
    print &end_list();
    print &end_section();
}

sub show_dbschema_options() {
    print &start_section($index::DBSCHEMA);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');
    &option_row("-f", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, $UI::YES, $index::DBSCHEMA_F_DESC);
    &option_row("-hd", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, $UI::YES, $index::DBSCHEMA_HD_DESC);
    &option_row("-p", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, $UI::YES, $index::DBSCHEMA_P_DESC);
    &option_row("-s", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, $UI::YES, $index::DBSCHEMA_S_DESC);
    &option_row("-ss", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, $UI::YES, $index::DBSCHEMA_SS_DESC);
    &option_row("-t", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, $UI::YES, $index::DBSCHEMA_T_DESC);
    print &end_list();
    print &end_section();
}

sub show_onbar_options() {
    print &start_section($index::ONBAR);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');
    &option_row("-b", &std_sub_href("onbar.pl", "backup"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONBAR_B_DESC);
    &option_row("-b -F", &std_sub_href("onbar.pl", "backup"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONBAR_BF_DESC);
    &option_row("-b -l", &std_sub_href("onbar.pl", "backup"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONBAR_BL_DESC);
    &option_row("-l", &std_sub_href("onbar.pl", "backup"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONBAR_L_DESC);
    &option_row("-r", &std_sub_href("onbar.pl", "restore"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONBAR_R_DESC);
    &option_row("-r -l", &std_sub_href("onbar.pl", "restore"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONBAR_RL_DESC);
    &option_row("-r -p", &std_sub_href("onbar.pl", "restore"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONBAR_RP_DESC);
    &option_row("-r -w", &std_sub_href("onbar.pl", "restore"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONBAR_RW_DESC);
    &option_row("-RESTART", &std_sub_href("onbar.pl", "restore"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONBAR_RESTART_DESC);
    &option_row("-v", &std_sub_href("onbar.pl", "verify"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONBAR_V_DESC);
    &option_row("-d", &std_sub_href("onbar.pl", "activity"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONBAR_D_DESC);
    &option_row("off", &std_sub_href("onbar.pl", "activity"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONBAR_OFF_DESC);
    &option_row("on", &std_sub_href("onbar.pl", "activity"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONBAR_ON_DESC);
    print &end_list();
    print &end_section();
}

sub show_oncheck_options() {
    print &start_section($index::ONCHECK);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');

    &option_row("-cc", &std_sub_href("check.pl", "catalogs"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONCHECK_CC_DESC);
    &option_row("-cd, -cD", &std_sub_href("check.pl", "data"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONCHECK_CD_DESC);
    &option_row("-pe", &std_sub_href("check.pl", "space"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONCHECK_CE_DESC);
    &option_row("-pk, -pK", &std_sub_href("check.pl", "indexes"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONCHECK_PK_DESC);
    &option_row("-pr", &std_sub_href("check.pl", "reserved"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONCHECK_PR_DESC);
    &option_row("-cR", &std_sub_href("check.pl", "logs"),
		"&nbsp;", "$UI::YES", "&nbsp;", $index::ONCHECK_CR_DESC);
    &option_row("-ps, -pS", &std_sub_href("check.pl", "space"),
		"&nbsp;", $UI::YES, "&nbsp;", $index::ONCHECK_PS_DESC);
    &option_row("-pB", &std_sub_href("check.pl", "space"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONCHECK_PB_DESC);
    &option_row("-pp, -pP", &std_sub_href("check.pl", "logs"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONCHECK_PP_DESC);
    &option_row("-pt, -pT", &std_sub_href("check.pl", "info"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONCHECK_PT_DESC);
    &option_row("-u", "",
		"&nbsp;", "&nbsp;", "&nbsp;", $index::ONCHECK_U_DESC);
    print &end_list();
    print &end_section();
}

sub show_ondblog_options() {
    print &start_section($index::ONDBLOG);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');
    &option_row("ansi", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONDBLOG_ANSI_DESC);
    &option_row("buf", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONDBLOG_BUF_DESC);
    &option_row("cancel", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONDBLOG_CANCEL_DESC);
    &option_row("nolog", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONDBLOG_NOLOG_DESC);
    &option_row("unbuf", &std_sub_href("sql.pl", "schema"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONDBLOG_UNBUF_DESC);
    print &end_list();
    print &end_section();
    
}

sub show_oninit_options() {
    print &start_section($index::ONINIT);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');
    &option_row(i("None"), &std_href("mode.pl"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONINIT_DESC);
    &option_row("-i", &std_href("mode.pl"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONINIT_I_DESC);
    &option_row("-is", &std_href("mode.pl"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONINIT_IS_DESC);
    &option_row("-m", &std_href("mode.pl"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONINIT_M_DESC);
    &option_row("-p", &std_href("mode.pl"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONINIT_P_DESC);
    &option_row("-s", &std_href("mode.pl"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONINIT_S_DESC);
    
    print &end_list();
    print &end_section();
}

sub show_onmode_options() {
    print &start_section($index::ONMODE);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');
    &option_row("-a", &std_sub_href("shm.pl", "segments"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_a_DESC);
    &option_row("-c", &std_sub_href("log.pl", "logical"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_c_DESC);
    &option_row("-d", &std_sub_href("config.pl", "replication"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONMODE_d_DESC);
    &option_row("-k", &std_href("mode.pl"), 
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_k_DESC); 
    &option_row("-l", &std_sub_href("log.pl", "logical"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_l_DESC); 
    &option_row("-m", &std_href("mode.pl"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_m_DESC); 
    &option_row("-n", &std_sub_href("shm.pl", "res"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONMODE_n_DESC); 
    &option_row("-p", &std_sub_href("vp.pl", "global"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_p_DESC); 
    &option_row("-r", &std_sub_href("shm.pl", "res"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONMODE_r_DESC); 
    &option_row("-s", &std_href("mode.pl"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_s_DESC); 
    &option_row("-u", &std_href("mode.pl"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_u_DESC); 
    &option_row("-z", &std_sub_href("user.pl", "sessions"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_z_DESC); 
    &option_row("-D", &std_sub_href("config.pl", "ds"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_D_DESC); 
    &option_row("-F", &std_sub_href("shm.pl", "segments"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_F_DESC); 
    &option_row("-M", &std_sub_href("config.pl", "ds"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_M_DESC); 
    &option_row("-O", &std_sub_href("storage.pl", "spaces"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_O_DESC); 
    &option_row("-Q", &std_sub_href("config.pl", "ds"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_Q_DESC); 
    &option_row("-R", &std_sub_href("config.pl", "infos"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONMODE_R_DESC);
    &option_row("-S", &std_sub_href("config.pl", "ds"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONMODE_S_DESC);
    &option_row("-Z",  &std_sub_href("user.pl", "txns"),
		"&nbsp;", $UI::YES, "&nbsp;", $index::ONMODE_Z_DESC);

    print &end_list();
    print &end_section();
}

sub show_onparams_options() {
    print &start_section($index::ONPARAMS);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');
    &option_row("-a", &std_sub_href("log.pl", "logical"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONPARAMS_A_DESC);
    &option_row("-d", &std_sub_href("log.pl", "logical"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONPARAMS_D_DESC);
    &option_row("-p", &std_sub_href("log.pl", "physical"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONPARAMS_P_DESC);
    print &end_list();
    print &end_section();
}
    
sub show_onspaces_options() {
    print &start_section($index::ONSPACES);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');
    &option_row("-a", &std_sub_href("storage.pl", "spaces"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONSPACES_A_DESC);
    &option_row("-c", &std_sub_href("storage.pl", "spaces"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONSPACES_C_DESC);
    &option_row("-d", &std_sub_href("storage.pl", "spaces"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONSPACES_D_DESC);
    &option_row("-f", &std_sub_href("storage.pl", "dataskip"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONSPACES_F_DESC);
    &option_row("-m", &std_sub_href("storage.pl", "spaces"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONSPACES_M_DESC);
    &option_row("-r", &std_sub_href("storage.pl", "spaces"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONSPACES_R_DESC);
    &option_row("-s", &std_sub_href("storage.pl", "spaces"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONSPACES_S_DESC);

    print &end_list();
    print &end_section();
}

sub show_onstat_options() {
    print &start_section($index::ONSTAT);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');
    &option_row("-a", "",
		"&nbsp;", "&nbsp;", "&nbsp;", $index::ONSTAT_a);
    
    &option_row("-b", &std_sub_href("status.pl", "buffers", "&smenu=inuse"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_b);

    &option_row("-B", &std_sub_href("status.pl", "buffers", "&smenu=all"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_B);

    &option_row("-c", &std_sub_href("config.pl", "onconfig"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_c);

    &option_row("-C", &std_sub_href("status.pl", "buffers", "&smenu=btree"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_C);

    &option_row("-d", &std_sub_href("storage.pl", "spaces"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_d);

    &option_row("-D", &std_sub_href("storage.pl", "chunks"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_D);

    &option_row("-f", &std_sub_href("storage.pl", "dataskip"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_f);

    &option_row("-F", &std_sub_href("status.pl", "buffers", "&smenu=page"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_F);

    &option_row("-g", &std_sub_href("index.pl", "onstatg"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_g);

    &option_row("-h", &std_sub_href("status.pl", "buffers", "&smenu=hash"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_h);

    &option_row("-i", "",
		"&nbsp;", "&nbsp;", "&nbsp;", $index::ONSTAT_i);

    &option_row("-k", &std_sub_href("status.pl", "locks"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_k);

    &option_row("-l", &std_sub_href("log.pl", "logical"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_l);

    &option_row("-m", &std_href("summary.pl"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_m);

    &option_row("-o", "",
		"&nbsp;", "&nbsp;", "&nbsp;", $index::ONSTAT_o);

    &option_row("-O", &std_sub_href("status.pl", "cache", "&smenu=opt"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_O);

    &option_row("-p", &std_sub_href("status.pl", "profile"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_p);

    &option_row("-P", &std_sub_href("status.pl", "buffers", "&smenu=part"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONSTAT_P);

    &option_row("-r", "",
		"&nbsp;", "&nbsp;", "&nbsp;", $index::ONSTAT_r);

    &option_row("-R", &std_sub_href("status.pl", "buffers", "&smenu=lru"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_R);

    &option_row("-s", &std_sub_href("status.pl", "locks", "&smenu=latches"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_s);

    &option_row("-t", &std_sub_href("status.pl", "tblspaces"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_t);

    &option_row("-u", &std_sub_href("user.pl", "threads", "&smenu=flush"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_u);

    &option_row("-x", &std_sub_href("user.pl", "txns"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_x);

    &option_row("-X", &std_sub_href("status.pl", "buffers", "&smenu=shwt"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_X);

    &option_row("-z", &std_sub_href("status.pl", "profile"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_z);

    print &end_list();
    print &end_section();

}

sub show_onstatg_options() {
    print &start_section($index::ONSTAT_G);
    print &start_list("-g Option"=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');

    &option_row("act", &std_sub_href("status.pl", "threads", "&smenu=active"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_ACT);

    my $option = "afr " . i("pool");

    &option_row($option, &std_sub_href("shm.pl", "pools"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_AFR);

    &option_row("all", "",
		"&nbsp;", "&nbsp;", "&nbsp;", $index::ONSTAT_G_ALL);

    &option_row("ath", &std_sub_href("status.pl", "threads", "&smenu=ath"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_ATH);

    &option_row("bus", &std_sub_href("onbar.pl", "activity"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONSTAT_G_BUS);

    &option_row("bus_session", &std_sub_href("onbar.pl", "activity"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONSTAT_G_BUS_SESSION);

    &option_row("bus_sm", &std_sub_href("onbar.pl", "ism"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONSTAT_G_BUS_SM);

    &option_row("cac agg", &std_sub_href("status.pl", "cache", "&smenu=user"),
		"&nbsp;", $UI::YES, "&nbsp;", $index::ONSTAT_G_CAC_AGG);

    &option_row("cac stmt", &std_sub_href("status.pl", "cache", "&smenu=stmt"),
		"&nbsp;", $UI::YES, "&nbsp;", $index::ONSTAT_G_CAC_STMT);

    &option_row("con", &std_sub_href("status.pl", "mux", "&smenu=con"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_CON);

    &option_row("dfm", &std_sub_href("status.pl", "xps", "&smenu=dfm"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONSTAT_G_DFM);

    &option_row("dic", &std_sub_href("shm.pl", "dict"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_DIC);

    &option_row("dll", &std_sub_href("config.pl", "datablades"),
		"&nbsp;", $UI::YES, "&nbsp;", $index::ONSTAT_G_DLL);

    &option_row("dri", &std_sub_href("config.pl", "replication"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONSTAT_G_DRI);

    &option_row("dsc", &std_sub_href("status.pl", "cache", "&smenu=dsc"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_DSC);

    &option_row("ffr", &std_sub_href("shm.pl", "pools", "&smenu=flush"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_FFR);

    &option_row("glo", &std_sub_href("vp.pl", "global"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_GLO);

    &option_row("ioa", "",
		"&nbsp;", "&nbsp;", "&nbsp;", $index::ONSTAT_G_IOA);

    &option_row("iob", &std_sub_href("status.pl", "aio", "&smenu=iob"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_IOB);

    &option_row("iof", &std_sub_href("status.pl", "aio", "&smenu=iof"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_IOF);

    &option_row("iog", &std_sub_href("status.pl", "aio", "&smenu=iog"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_IOG);

    &option_row("ioq", &std_sub_href("status.pl", "aio", "&smenu=ioq"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_IOQ);

    &option_row("iov", &std_sub_href("status.pl", "aio", "&smenu=iov"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_IOV);

    &option_row("lmx", &std_sub_href("status.pl", "mux", "&smenu=lmx"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_LMX);

    &option_row("mem", &std_sub_href("shm.pl", "pools"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_MEM);

    &option_row("mgm", &std_sub_href("status.pl", "mgm"),
		$UI::YES, $UI::YES, "&nbsp;", $index::ONSTAT_G_MGM);

    &option_row("nbm", &std_sub_href("shm.pl", "nonres"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_NBM);

    &option_row("nsc", &std_sub_href("status.pl", "net", "&smenu=nsc"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_NSC);

    &option_row("nsd", &std_sub_href("status.pl", "net", "&smenu=nsd"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_NSD);

    &option_row("nss", &std_sub_href("status.pl", "net", "&smenu=nss"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_NSS);

    &option_row("nta", "",
		"&nbsp;", "&nbsp;", "&nbsp;", $index::ONSTAT_G_NTA);

    &option_row("ntd", &std_sub_href("status.pl", "net", "&smenu=ntd"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_NTD);

    &option_row("ntm", &std_sub_href("status.pl", "net", "&smenu=ntm"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_NTM);

    &option_row("ntt", &std_sub_href("status.pl", "net", "&smenu=ntt"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_NTT);

    &option_row("ntu", &std_sub_href("status.pl", "net", "&smenu=ntu"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_NTU);

    &option_row("pos", &std_sub_href("config.pl", "infos"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_POS);

    &option_row("ppf", &std_sub_href("status.pl", "partitions", "&smenu=profile"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_PPF);

    &option_row("prc", &std_sub_href("status.pl", "cache", "&smenu=proc"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_PRC);

    &option_row("rbm", &std_sub_href("shm.pl", "res"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_RBM);

    &option_row("rea", &std_sub_href("status.pl", "threads", "&smenu=ready"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_REA);

    &option_row("rgm", &std_sub_href("xps.pl", "resources"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONSTAT_G_RGM);

    &option_row("sch", &std_sub_href("vp.pl", "sched"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_SCH);

    &option_row("seg", &std_sub_href("shm.pl", "segments"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_SEG);

    &option_row("ses", &std_sub_href("user.pl", "sessions"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_SES);

    &option_row("sle", &std_sub_href("status.pl", "threads", "&smenu=sleeping"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_SLE);

    &option_row("spi", &std_sub_href("status.pl", "locks", "&smenu=spin"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_SPI);

    &option_row("sql", &std_sub_href("user.pl", "sessions"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_SQL);

    &option_row("stk", &std_sub_href("status.pl", "threads"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_STK);

    &option_row("sts", &std_sub_href("status.pl", "threads", "&smenu=sts"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_STS);

    &option_row("tpf", &std_sub_href("status.pl", "threads", "&smenu=profiles"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_TPF);

    &option_row("ufr", &std_sub_href("shm.pl", "pools", ""),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_UFR);

    &option_row("wai", &std_sub_href("status.pl", "threads", "&smenu=waiting"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_WAI);

    &option_row("wmx", &std_sub_href("status.pl", "mux", "&smenu=wmx"),
		$UI::YES, $UI::YES, $UI::YES, $index::ONSTAT_G_WMX);

    &option_row("xmf", &std_sub_href("status.pl", "xps", "&smenu=xmf"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONSTAT_G_XMF);

    &option_row("xmp", &std_sub_href("status.pl", "xps", "&smenu=xmp"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONSTAT_G_XMP);

    &option_row("xqp", &std_sub_href("status.pl", "xps", "&smenu=xmp"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONSTAT_G_XQP);

    &option_row("xqs", &std_sub_href("status.pl", "xps", "&smenu=xmp"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONSTAT_G_XQS);

    print &end_list();
    print &end_section();
    
}

sub show_onutil_options() {
    print &start_section($index::ONUTIL);
    print &start_list($index::OPTION=>'LEFT',
		      $index::I7=>'CENTER',
		      $index::I9=>'CENTER',
		      $index::I8=>'CENTER',
		      $index::FUNCTION=>'LEFT');
    &option_row("alter dbslice", &std_sub_href("xps.pl", "dbslices"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_ALTER_DBSLICE);
    &option_row("alter dbspace", &std_sub_href("storage.pl", "spaces"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_ALTER_DBSPACE);
    &option_row("check catalogs", &std_sub_href("check.pl", "catalogs"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CHECK_CATALOGS);
    &option_row("check data", &std_sub_href("check.pl", "data"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CHECK_DATA);
    &option_row("check index", &std_sub_href("check.pl", "indexes"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CHECK_INDEX);
    &option_row("check index keys with data", &std_sub_href("check.pl", "indexes"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CHECK_INDEX_KEYS);
    &option_row("check info", &std_sub_href("check.pl", "info"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CHECK_INFO);
    &option_row("check logs", &std_sub_href("check.pl", "logs"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CHECK_LOGS);
    &option_row("check reserved", &std_sub_href("check.pl", "reserved"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CHECK_RESERVED);
    &option_row("check space", &std_sub_href("check.pl", "space"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CHECK_SPACE);
    &option_row("create cogroup", &std_sub_href("xps.pl", "cogroups"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CREATE_COGROUP);
    &option_row("create dbslice", &std_sub_href("xps.pl", "dbslices"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CREATE_DBSLICE);
    &option_row("create dbspace", &std_sub_href("storage.pl", "spaces"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CREATE_DBSPACE);
    &option_row("create logical log", &std_sub_href("log.pl", "logical"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CREATE_LOGICAL_LOG);
    &option_row("create logical logslice", &std_sub_href("xps.pl", "logslices"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_CREATE_LOGICAL_LOGSLICE);
    &option_row("drop cogroup", &std_sub_href("xps.pl", "cogroups"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_DROP_COGROUP);
    &option_row("drop dbslice", &std_sub_href("xps.pl", "dbslices"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_DROP_DBSLICE);
    &option_row("drop dbspace", &std_sub_href("storage.pl", "spaces"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_DROP_DBSPACE);
    &option_row("drop logical log", &std_sub_href("log.pl", "logical"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_DROP_LOGICAL_LOG);
    &option_row("drop logical logslice", &std_sub_href("xps.pl", "logslices"),
		"&nbsp;", "&nbsp;", $UI::YES, $index::ONUTIL_DROP_LOGICAL_LOGSLICE);
    print &end_list();
    print &end_section();
}

sub main {

    &print_normal_start($index::TITLE, "index.pl");

    if ($Submenu eq "dbaccess") {
	&show_dbaccess_options();
    } elsif ($Submenu eq "dbschema") {
	&show_dbschema_options();
    } elsif ($Submenu eq "onbar") {
	&show_onbar_options();
    } elsif ($Submenu eq "oncheck") {
	&show_oncheck_options();
    } elsif ($Submenu eq "ondblog") {
	&show_ondblog_options();
    } elsif ($Submenu eq "oninit") {
	&show_oninit_options();
    } elsif ($Submenu eq "onmode") {
	&show_onmode_options();
    } elsif ($Submenu eq "onparams") {
	&show_onparams_options()
    } elsif ($Submenu eq "onspaces") {
	&show_onspaces_options();
    } elsif ($Submenu eq "onstat") {
	&show_onstat_options();
    } elsif ($Submenu eq "onstatg") {
	&show_onstatg_options();
    } elsif ($Submenu eq "onutil") {
	&show_onutil_options();
    }
    else {
	print em("Unknown option");
    }
    &print_normal_end($Page::NO_MAGIC);
};

