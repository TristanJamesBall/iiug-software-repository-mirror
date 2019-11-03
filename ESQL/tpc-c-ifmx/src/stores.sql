grant dba to "informix";
grant resource to "public";









create opaque type 'informix'.sysbldsqltext  
	(
	internallength=variable, 
	maxlen=24000, 
	alignment=1
	);

grant usage on type 'informix'.sysbldsqltext to 'public' as 'informix';

create opaque type 'informix'.calendarpattern  
	(
	internallength=variable, 
	maxlen=8192, 
	alignment=4
	);

grant usage on type 'informix'.calendarpattern to 'public' as 'informix';

create opaque type 'informix'.calendar  
	(
	internallength=variable, 
	maxlen=8192, 
	alignment=4
	);

grant usage on type 'informix'.calendar to 'public' as 'informix';

create distinct type 'informix'.tspartitiondesc_t as  lvarchar ;

grant usage on type 'informix'.tspartitiondesc_t to 'public' as 'informix';

create constructor type 'informix'.timeseries  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8
	);

grant usage on type 'informix'.timeseries to 'public' as 'informix';

create opaque type 'informix'.timeseriesmeta  
	(
	internallength=variable, 
	maxlen=512, 
	alignment=4
	);

grant usage on type 'informix'.timeseriesmeta to 'public' as 'informix';

create opaque type 'informix'.timeseriesaggstate  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8
	);

grant usage on type 'informix'.timeseriesaggstate to 'public' as 'informix';

create opaque type 'informix'.tsrollup_t  
	(
	internallength=48, 
	alignment=8 
	);

grant usage on type 'informix'.tsrollup_t to 'public' as 'informix';

create row type 'informix'.meter_data 
	(
	tstamp datetime year to fraction(5),
	value decimal(14,3)
	);
grant usage on type 'informix'.meter_data to 'public' as 'informix';

create row type 'informix'.meter_data2 
	(
	tstamp datetime year to fraction(5),
	value decimal(14,3),
	value2 decimal(14,3)
	);
grant usage on type 'informix'.meter_data2 to 'public' as 'informix';

create opaque type 'informix'.se_metadata  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8
	);

grant usage on type 'informix'.se_metadata to 'public' as 'informix';

create opaque type 'informix'.st_geometry  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_geometry to 'public' as 'informix';

create opaque type 'informix'.st_curve  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_curve to 'public' as 'informix';

create opaque type 'informix'.st_multicurve  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_multicurve to 'public' as 'informix';

create opaque type 'informix'.st_surface  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_surface to 'public' as 'informix';

create opaque type 'informix'.st_multisurface  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_multisurface to 'public' as 'informix';

create opaque type 'informix'.st_point  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_point to 'public' as 'informix';

create opaque type 'informix'.st_multipoint  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_multipoint to 'public' as 'informix';

create opaque type 'informix'.st_linestring  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_linestring to 'public' as 'informix';

create opaque type 'informix'.st_multilinestring  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_multilinestring to 'public' as 'informix';

create opaque type 'informix'.st_polygon  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_polygon to 'public' as 'informix';

create opaque type 'informix'.st_multipolygon  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_multipolygon to 'public' as 'informix';

create opaque type 'informix'.st_geomcollection  
	(
	internallength=variable, 
	maxlen=2048, 
	alignment=8, 	
cannothash 
	);

grant usage on type 'informix'.st_geomcollection to 'public' as 'informix';

create row type 'informix'.address_t 
	(
	address1 char(64),
	city char(32),
	state char(32),
	zipcode integer
	);

create implicit cast (lvarchar as sysbldsqltext with 'informix'.sysbldsqltextin);

create explicit cast (sysbldsqltext as lvarchar with 'informix'.sysbldsqltextout);

create explicit cast (sysbldsqltext as sendrecv with 'informix'.sysbldsqltextsend);

create implicit cast (sendrecv as sysbldsqltext with 'informix'.sysbldsqltextrecv);

create implicit cast (impexp as sysbldsqltext with 'informix'.sysbldsqltextimpt);

create explicit cast (sysbldsqltext as impexp with 'informix'.sysbldsqltextexpt);

create implicit cast (impexpbin as sysbldsqltext with 'informix'.sysbldsqltextimpb);

create explicit cast (sysbldsqltext as impexpbin with 'informix'.sysbldsqltextexpb);

create implicit cast (lvarchar as calendarpattern with 'informix'.calendarpatternin);

create explicit cast (calendarpattern as lvarchar with 'informix'.calendarpatternout);

create explicit cast (calendarpattern as sendrecv with 'informix'.calendarpatternsend);

create implicit cast (sendrecv as calendarpattern with 'informix'.calendarpatternrecv);

create implicit cast (lvarchar as calendar with 'informix'.calendarin);

create explicit cast (calendar as lvarchar with 'informix'.calendarout);

create explicit cast (calendar as sendrecv with 'informix'.calendarsend);

create implicit cast (sendrecv as calendar with 'informix'.calendarrecv);

create implicit cast (lvarchar as timeseries with 'informix'.timeseriesin);

create explicit cast (timeseries as lvarchar with 'informix'.timeseriesout);

create explicit cast (timeseries as sendrecv with 'informix'.timeseriessend);

create implicit cast (sendrecv as timeseries with 'informix'.timeseriesrecv);

create explicit cast (tspartitiondesc_t as impexp with 'informix'.partitionexport);

create implicit cast (impexp as tspartitiondesc_t with 'informix'.partitionimport);

create implicit cast (timeseriesaggstate as list with 'informix'.statetolist);

create explicit cast (se_metadata as lvarchar with 'informix'.se_metadataout);

create explicit cast (se_metadata as sendrecv with 'informix'.se_metadatasend);

create explicit cast (se_metadata as impexp with 'informix'.se_metadataexpt);

create explicit cast (se_metadata as impexpbin with 'informix'.se_metadataexpb);

create implicit cast (lvarchar as se_metadata with 'informix'.se_metadatain);

create implicit cast (sendrecv as se_metadata with 'informix'.se_metadatarecv);

create implicit cast (impexp as se_metadata with 'informix'.se_metadataimpt);

create implicit cast (impexpbin as se_metadata with 'informix'.se_metadataimpb);

create implicit cast (lvarchar as st_geometry with 'informix'.st_geomin);

create explicit cast (st_geometry as lvarchar with 'informix'.st_geomout);

create explicit cast (st_geometry as sendrecv with 'informix'.st_geomsend);

create implicit cast (sendrecv as st_geometry with 'informix'.st_geomrecv);

create implicit cast (impexp as st_geometry with 'informix'.st_geomimpt);

create explicit cast (st_geometry as impexp with 'informix'.st_geomexpt);

create implicit cast (impexpbin as st_geometry with 'informix'.st_geomimpb);

create explicit cast (st_geometry as impexpbin with 'informix'.st_geomexpb);

create implicit cast (lvarchar as st_point with 'informix'.st_pointin);

create explicit cast (st_point as lvarchar with 'informix'.st_pointout);

create explicit cast (st_point as sendrecv with 'informix'.st_pointsend);

create implicit cast (sendrecv as st_point with 'informix'.st_pointrecv);

create implicit cast (impexp as st_point with 'informix'.st_pointimpt);

create explicit cast (st_point as impexp with 'informix'.st_pointexpt);

create implicit cast (impexpbin as st_point with 'informix'.st_pointimpb);

create explicit cast (st_point as impexpbin with 'informix'.st_pointexpb);

create implicit cast (lvarchar as st_polygon with 'informix'.st_polyin);

create explicit cast (st_polygon as lvarchar with 'informix'.st_polyout);

create explicit cast (st_polygon as sendrecv with 'informix'.st_polysend);

create implicit cast (sendrecv as st_polygon with 'informix'.st_polyrecv);

create implicit cast (impexp as st_polygon with 'informix'.st_polyimpt);

create explicit cast (st_polygon as impexp with 'informix'.st_polyexpt);

create implicit cast (impexpbin as st_polygon with 'informix'.st_polyimpb);

create explicit cast (st_polygon as impexpbin with 'informix'.st_polyexpb);

create implicit cast (lvarchar as st_linestring with 'informix'.st_linein);

create explicit cast (st_linestring as lvarchar with 'informix'.st_lineout);

create explicit cast (st_linestring as sendrecv with 'informix'.st_linesend);

create implicit cast (sendrecv as st_linestring with 'informix'.st_linerecv);

create implicit cast (impexp as st_linestring with 'informix'.st_lineimpt);

create explicit cast (st_linestring as impexp with 'informix'.st_lineexpt);

create implicit cast (impexpbin as st_linestring with 'informix'.st_lineimpb);

create explicit cast (st_linestring as impexpbin with 'informix'.st_lineexpb);

create implicit cast (lvarchar as st_multilinestring with 'informix'.st_mlinein);

create explicit cast (st_multilinestring as lvarchar with 'informix'.st_mlineout);

create explicit cast (st_multilinestring as sendrecv with 'informix'.st_mlinesend);

create implicit cast (sendrecv as st_multilinestring with 'informix'.st_mlinerecv);

create implicit cast (impexp as st_multilinestring with 'informix'.st_mlineimpt);

create explicit cast (st_multilinestring as impexp with 'informix'.st_mlineexpt);

create implicit cast (impexpbin as st_multilinestring with 'informix'.st_mlineimpb);

create explicit cast (st_multilinestring as impexpbin with 'informix'.st_mlineexpb);

create implicit cast (lvarchar as st_multipoint with 'informix'.st_mpointin);

create explicit cast (st_multipoint as lvarchar with 'informix'.st_mpointout);

create explicit cast (st_multipoint as sendrecv with 'informix'.st_mpointsend);

create implicit cast (sendrecv as st_multipoint with 'informix'.st_mpointrecv);

create implicit cast (impexp as st_multipoint with 'informix'.st_mpointimpt);

create explicit cast (st_multipoint as impexp with 'informix'.st_mpointexpt);

create implicit cast (impexpbin as st_multipoint with 'informix'.st_mpointimpb);

create explicit cast (st_multipoint as impexpbin with 'informix'.st_mpointexpb);

create implicit cast (lvarchar as st_multipolygon with 'informix'.st_mpolyin);

create explicit cast (st_multipolygon as lvarchar with 'informix'.st_mpolyout);

create explicit cast (st_multipolygon as sendrecv with 'informix'.st_mpolysend);

create implicit cast (sendrecv as st_multipolygon with 'informix'.st_mpolyrecv);

create implicit cast (impexp as st_multipolygon with 'informix'.st_mpolyimpt);

create explicit cast (st_multipolygon as impexp with 'informix'.st_mpolyexpt);

create implicit cast (impexpbin as st_multipolygon with 'informix'.st_mpolyimpb);

create explicit cast (st_multipolygon as impexpbin with 'informix'.st_mpolyexpb);

create implicit cast (lvarchar as st_surface with 'informix'.st_surfacein);

create explicit cast (st_surface as lvarchar with 'informix'.st_surfaceout);

create explicit cast (st_surface as sendrecv with 'informix'.st_surfacesend);

create implicit cast (sendrecv as st_surface with 'informix'.st_surfacerecv);

create implicit cast (impexp as st_surface with 'informix'.st_surfaceimpt);

create explicit cast (st_surface as impexp with 'informix'.st_surfaceexpt);

create implicit cast (impexpbin as st_surface with 'informix'.st_surfaceimpb);

create explicit cast (st_surface as impexpbin with 'informix'.st_surfaceexpb);

create implicit cast (lvarchar as st_multisurface with 'informix'.st_msurfacein);

create explicit cast (st_multisurface as lvarchar with 'informix'.st_msurfaceout);

create explicit cast (st_multisurface as sendrecv with 'informix'.st_msurfacesend);

create implicit cast (sendrecv as st_multisurface with 'informix'.st_msurfacerecv);

create implicit cast (impexp as st_multisurface with 'informix'.st_msurfaceimpt);

create explicit cast (st_multisurface as impexp with 'informix'.st_msurfaceexpt);

create implicit cast (impexpbin as st_multisurface with 'informix'.st_msurfaceimpb);

create explicit cast (st_multisurface as impexpbin with 'informix'.st_msurfaceexpb);

create implicit cast (lvarchar as st_curve with 'informix'.st_curvein);

create explicit cast (st_curve as lvarchar with 'informix'.st_curveout);

create explicit cast (st_curve as sendrecv with 'informix'.st_curvesend);

create implicit cast (sendrecv as st_curve with 'informix'.st_curverecv);

create implicit cast (impexp as st_curve with 'informix'.st_curveimpt);

create explicit cast (st_curve as impexp with 'informix'.st_curveexpt);

create implicit cast (impexpbin as st_curve with 'informix'.st_curveimpb);

create explicit cast (st_curve as impexpbin with 'informix'.st_curveexpb);

create implicit cast (lvarchar as st_multicurve with 'informix'.st_mcurvein);

create explicit cast (st_multicurve as lvarchar with 'informix'.st_mcurveout);

create explicit cast (st_multicurve as sendrecv with 'informix'.st_mcurvesend);

create implicit cast (sendrecv as st_multicurve with 'informix'.st_mcurverecv);

create implicit cast (impexp as st_multicurve with 'informix'.st_mcurveimpt);

create explicit cast (st_multicurve as impexp with 'informix'.st_mcurveexpt);

create implicit cast (impexpbin as st_multicurve with 'informix'.st_mcurveimpb);

create explicit cast (st_multicurve as impexpbin with 'informix'.st_mcurveexpb);

create implicit cast (lvarchar as st_geomcollection with 'informix'.st_geomcollin);

create explicit cast (st_geomcollection as lvarchar with 'informix'.st_geomcollout);

create explicit cast (st_geomcollection as sendrecv with 'informix'.st_geomcollsend);

create implicit cast (sendrecv as st_geomcollection with 'informix'.st_geomcollrecv);

create implicit cast (impexp as st_geomcollection with 'informix'.st_geomcollimpt);

create explicit cast (st_geomcollection as impexp with 'informix'.st_geomcollexpt);

create implicit cast (impexpbin as st_geomcollection with 'informix'.st_geomcollimpb);

create explicit cast (st_geomcollection as impexpbin with 'informix'.st_geomcollexpb);

create implicit cast (st_curve as st_geometry);

create explicit cast (st_curve as st_linestring);

create explicit cast (st_geometry as st_curve);

create explicit cast (st_geometry as st_geomcollection);

create explicit cast (st_geometry as st_linestring);

create explicit cast (st_geometry as st_multicurve);

create explicit cast (st_geometry as st_multilinestring);

create explicit cast (st_geometry as st_multipoint);

create explicit cast (st_geometry as st_multipolygon);

create explicit cast (st_geometry as st_multisurface);

create explicit cast (st_geometry as st_point);

create explicit cast (st_geometry as st_polygon);

create explicit cast (st_geometry as st_surface);

create implicit cast (st_geomcollection as st_geometry);

create explicit cast (st_geomcollection as st_multicurve);

create explicit cast (st_geomcollection as st_multilinestring);

create explicit cast (st_geomcollection as st_multipoint);

create explicit cast (st_geomcollection as st_multipolygon);

create explicit cast (st_geomcollection as st_multisurface);

create implicit cast (st_linestring as st_curve);

create implicit cast (st_linestring as st_geometry);

create implicit cast (st_multicurve as st_geometry);

create implicit cast (st_multicurve as st_geomcollection);

create explicit cast (st_multicurve as st_multilinestring);

create implicit cast (st_multilinestring as st_geometry);

create implicit cast (st_multilinestring as st_geomcollection);

create implicit cast (st_multilinestring as st_multicurve);

create implicit cast (st_multipoint as st_geometry);

create implicit cast (st_multipoint as st_geomcollection);

create implicit cast (st_multipolygon as st_geometry);

create implicit cast (st_multipolygon as st_geomcollection);

create implicit cast (st_multipolygon as st_multisurface);

create implicit cast (st_multisurface as st_geometry);

create implicit cast (st_multisurface as st_geomcollection);

create explicit cast (st_multisurface as st_multipolygon);

create implicit cast (st_point as st_geometry);

create implicit cast (st_polygon as st_geometry);

create implicit cast (st_polygon as st_surface);

create implicit cast (st_surface as st_geometry);

create explicit cast (st_surface as st_polygon);


create aggregate "informix".tssettolist with 
	(
	INIT = ts_agg_init,
	ITER = ts_agg_iter,
	COMBINE = ts_agg_combine,
	FINAL = ts_agg_final
	);

create aggregate "informix".tscolnumtolist with 
	(
	INIT = ts_agg_colnum_init,
	ITER = ts_agg_colnum_iter,
	COMBINE = ts_agg_colnum_comb,
	FINAL = ts_agg_colnum_fin,
	handlesnulls
	);

create aggregate "informix".tscolnametolist with 
	(
	INIT = ts_agg_colnam_init,
	ITER = ts_agg_colnam_iter,
	COMBINE = ts_agg_colnam_comb,
	FINAL = ts_agg_colnam_fin,
	handlesnulls
	);

create aggregate "informix".tsrowtolist with 
	(
	INIT = ts_agg_row_init,
	ITER = ts_agg_row_iter,
	COMBINE = ts_agg_row_comb,
	FINAL = ts_agg_row_fin,
	handlesnulls
	);

create aggregate "informix".tsrownumtolist with 
	(
	INIT = ts_agg_rownum_init,
	ITER = ts_agg_rownum_iter,
	COMBINE = ts_agg_rownum_comb,
	FINAL = ts_agg_rownum_fin,
	handlesnulls
	);

create aggregate "informix".tsrownametolist with 
	(
	INIT = ts_agg_rownam_init,
	ITER = ts_agg_rownam_iter,
	COMBINE = ts_agg_rownam_comb,
	FINAL = ts_agg_rownam_fin,
	handlesnulls
	);

create aggregate "informix".tsrollup with 
	(
	INIT = tsrollup_init,
	ITER = tsrollup_iter,
	COMBINE = tsrollup_combine,
	FINAL = tsrollup_final,
	handlesnulls
	);

create aggregate "informix".se_dissolve with 
	(
	INIT = se_dissolve_init,
	ITER = se_dissolve_iter,
	COMBINE = se_dissolve_combine,
	FINAL = se_dissolve_final
	);

create function "informix".sysbldsqltextin (lvarchar)
returns SYSBldSQLText
external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSQLTextIn)'
language c;

create function "informix".sysbldsqltextout (SYSBldSQLText)
returns lvarchar
external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSQLTextIn)'
language c;

create function "informix".sysbldsqltextsend (SYSBldSQLText)
returns sendrecv
external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSQLTextOut)'
language c;

create function "informix".sysbldsqltextrecv (sendrecv)
returns SYSBldSQLText
external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSQLTextIn)'
language c;

create function "informix".sysbldsqltextimpt (impexp)
returns SYSBldSQLText
external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSQLTextIn)'
language c;

create function "informix".sysbldsqltextexpt (SYSBldSQLText)
returns impexp
external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSQLTextOut)'
language c;

create function "informix".sysbldsqltextimpb (impexpbin)
returns SYSBldSQLText
external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSQLTextIn)'
language c;

create function "informix".sysbldsqltextexpb (SYSBldSQLText)
returns impexpbin
external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSQLTextOut)'
language c;

create function "informix".equal (SYSBldSQLText,SYSBldSQLText)
returns boolean
external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSQLTextEqual)'
language c;

create function "informix".sysbldlike (SYSBldSQLText,SYSBldSQLText)
returns boolean
external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSQLTextLike)'
language c;

create function "informix".sysbldprepare() returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldPrepare2)' 
				language C variant;

create function "informix".sysbldregister(CHAR(64), CHAR(18)) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldRegister)' 
				language C variant;

create function "informix".sysbldregister(CHAR(64)) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldRegister2)' 
				language C variant;

create function "informix".sysbldunregister(CHAR(64), CHAR(18)) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldUnregister)' 
				language C variant;

create function "informix".sysbldunregister(CHAR(64)) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldUnregister2)' 
				language C variant;

create function "informix".sysbldtrace(CHAR(64), integer) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSetTraceFile)' 
				language C variant;

create function "informix".sysbldtrace(integer) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldSetTraceFile2)' 
				language C variant;

create function "informix".sysbldcleanuptables() returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldCleanupTables)' 
				language C variant;

create function "informix".sysbldrelease() returns lvarchar 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(MackRelease)' 
				language C not variant;

create function "informix".sysbldgetsrvrfile(lvarchar, lvarchar) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(FetchSrvrFile)' 
				language C variant;

create function "informix".sysbldlstbldtoprep() returns lvarchar 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(LstBldToPrep)' 
				language C variant;

create function "informix".sysbldprepblade(lvarchar) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(PrepBlade)' 
				language C variant;

create function "informix".sysbldtstsbspace (lvarchar) returns integer
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldTstSBSpace)'
				language c variant;

create function "informix".sysbldtstvp (lvarchar) returns integer
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldTstVP)'
				language c variant;

create function "informix".sysbldunprepare() returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldUnPrepare)' 
				language C variant;

create function "informix".sysbldaddblddir(lvarchar, lvarchar) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldAddBldDir)' 
				language C variant;

create function "informix".sysbldputsrvrfile(lvarchar, lvarchar) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldPutSrvrFile)' 
				language C variant;

create function "informix".sysbldgetanysrvrfile(lvarchar, lvarchar) returns integer 
				external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldGetAnySrvrFile)' 
				language C variant;

create function "informix".sysbldhtmltableize(lvarchar,lvarchar) returns integer
	external name '$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldHTMLTableize)' language c;

create function "informix".sysbldhtmlobjdependents(lvarchar,lvarchar) returns integer
	external name "$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldHTMLObjDependents)" language c;

create function "informix".sysbldhtmlobjdependencies(lvarchar,lvarchar) returns integer
	external name "$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldHTMLObjDependencies)" language c;

create function "informix".sysbldhtmlblddependencies(lvarchar,lvarchar) returns integer
	external name "$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldHTMLBldDependencies)" language c;

create function "informix".sysbldhtmlbeginfile(lvarchar,lvarchar) returns integer
	external name "$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldHTMLBeginFile)" language c;

create function "informix".sysbldhtmlendfile(lvarchar) returns integer
	external name "$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldHTMLEndFile)" language c;

create function "informix".sysbldhtmlbldobjs(lvarchar,lvarchar) returns integer
	external name "$INFORMIXDIR/extend/ifxmngr/ifxmngr.bld(SYSBldHTMLBldObjs)" language c;

create function "informix".calendarpatternin (lvarchar)
returns CalendarPattern
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_input)" language c;
alter routine  "informix".calendarpatternin (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_input)");
alter routine  "informix".calendarpatternin (lvarchar)
	with (add not variant);

create function "informix".calendarpatternout (CalendarPattern)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_output)" language c;
alter routine  "informix".calendarpatternout (CalendarPattern)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_output)");
alter routine  "informix".calendarpatternout (CalendarPattern)
	with (add not variant);

create function "informix".calendarpatternsend (CalendarPattern)
returns sendrecv
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_swap)" language c;
alter routine  "informix".calendarpatternsend (CalendarPattern)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_swap)");
alter routine  "informix".calendarpatternsend (CalendarPattern)
	with (add not variant);

create function "informix".calendarpatternrecv (sendrecv)
returns CalendarPattern
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_swap)" language c;
alter routine  "informix".calendarpatternrecv (sendrecv)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_swap)");
alter routine  "informix".calendarpatternrecv (sendrecv)
	with (add not variant);

create function "informix".calendarin (lvarchar)
returns Calendar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_input)" language c;
alter routine  "informix".calendarin (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_input)");
alter routine  "informix".calendarin (lvarchar)
	with (add not variant);

create function "informix".calendarout (Calendar)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_output)" language c;
alter routine  "informix".calendarout (Calendar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_output)");
alter routine  "informix".calendarout (Calendar)
	with (add not variant);

create function "informix".calendarsend (Calendar)
returns sendrecv
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_swap)" language c;
alter routine  "informix".calendarsend (Calendar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_swap)");
alter routine  "informix".calendarsend (Calendar)
	with (add not variant);

create function "informix".calendarrecv (sendrecv)
returns Calendar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_swap)" language c;
alter routine  "informix".calendarrecv (sendrecv)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_swap)");
alter routine  "informix".calendarrecv (sendrecv)
	with (add not variant);

create function "informix".timeseriesin (lvarchar)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(timeseries_datain)" language c;
alter routine  "informix".timeseriesin (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(timeseries_datain)");
alter routine  "informix".timeseriesin (lvarchar)
	with (add not variant);

create function "informix".timeseriesout (TimeSeries)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(timeseries_out)" language c;
alter routine  "informix".timeseriesout (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(timeseries_out)");
alter routine  "informix".timeseriesout (TimeSeries)
	with (add not variant);

create function "informix".timeseriessend (TimeSeries)
returns sendrecv
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_send)" language c;
alter routine  "informix".timeseriessend (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_send)");
alter routine  "informix".timeseriessend (TimeSeries)
	with (add not variant);

create function "informix".timeseriesrecv (sendrecv)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_receive)" language c;
alter routine  "informix".timeseriesrecv (sendrecv)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_receive)");
alter routine  "informix".timeseriesrecv (sendrecv)
	with (add not variant);

create function "informix".ts_vtam_beginscan (pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_beginscan)" language c;
alter routine  "informix".ts_vtam_beginscan (pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_beginscan)");
alter routine  "informix".ts_vtam_beginscan (pointer)
	with (add not variant);

create function "informix".ts_vtam_check (pointer,int)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_check)" language c;
alter routine  "informix".ts_vtam_check (pointer,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_check)");
alter routine  "informix".ts_vtam_check (pointer,int)
	with (add not variant);

create function "informix".ts_vtam_close (pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_close)" language c;
alter routine  "informix".ts_vtam_close (pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_close)");
alter routine  "informix".ts_vtam_close (pointer)
	with (add not variant);

create function "informix".ts_vtam_create (pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_create)" language c;
alter routine  "informix".ts_vtam_create (pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_create)");
alter routine  "informix".ts_vtam_create (pointer)
	with (add not variant);

create function "informix".ts_vtam_delete (pointer,int)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_delete)" language c;
alter routine  "informix".ts_vtam_delete (pointer,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_delete)");
alter routine  "informix".ts_vtam_delete (pointer,int)
	with (add not variant);

create function "informix".ts_vtam_drop (pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_drop)" language c;
alter routine  "informix".ts_vtam_drop (pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_drop)");
alter routine  "informix".ts_vtam_drop (pointer)
	with (add not variant);

create function "informix".ts_vtam_endscan (pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_endscan)" language c;
alter routine  "informix".ts_vtam_endscan (pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_endscan)");
alter routine  "informix".ts_vtam_endscan (pointer)
	with (add not variant);

create function "informix".ts_vtam_getbyid (pointer,pointer,int)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_getbyid)" language c;
alter routine  "informix".ts_vtam_getbyid (pointer,pointer,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_getbyid)");
alter routine  "informix".ts_vtam_getbyid (pointer,pointer,int)
	with (add not variant);

create function "informix".ts_vtam_getnext (pointer,pointer,pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_getnext)" language c;
alter routine  "informix".ts_vtam_getnext (pointer,pointer,pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_getnext)");
alter routine  "informix".ts_vtam_getnext (pointer,pointer,pointer)
	with (add not variant);

create function "informix".ts_vtam_insert (pointer,pointer,pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_insert)" language c;
alter routine  "informix".ts_vtam_insert (pointer,pointer,pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_insert)");
alter routine  "informix".ts_vtam_insert (pointer,pointer,pointer)
	with (add not variant);

create function "informix".ts_vtam_open (pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_open)" language c;
alter routine  "informix".ts_vtam_open (pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_open)");
alter routine  "informix".ts_vtam_open (pointer)
	with (add not variant);

create function "informix".ts_vtam_rescan (pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_rescan)" language c;
alter routine  "informix".ts_vtam_rescan (pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_rescan)");
alter routine  "informix".ts_vtam_rescan (pointer)
	with (add not variant);

create function "informix".ts_vtam_scancost (pointer,pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_scancost)" language c;
alter routine  "informix".ts_vtam_scancost (pointer,pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_scancost)");
alter routine  "informix".ts_vtam_scancost (pointer,pointer)
	with (add not variant);

create function "informix".ts_vtam_stats (pointer,pointer)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_stats)" language c;
alter routine  "informix".ts_vtam_stats (pointer,pointer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_stats)");
alter routine  "informix".ts_vtam_stats (pointer,pointer)
	with (add not variant);

create function "informix".ts_vtam_update (pointer,pointer,int)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_update)" language c;
alter routine  "informix".ts_vtam_update (pointer,pointer,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_update)");
alter routine  "informix".ts_vtam_update (pointer,pointer,int)
	with (add not variant);

create function "informix".update (tsPartitionDesc_t,tsPartitionDesc_t)
returns tsPartitionDesc_t
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_partition_update)" language c;
alter routine  "informix".update (tsPartitionDesc_t,tsPartitionDesc_t)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_partition_update)");

create function "informix".getpartitiondesc (tsPartitionDesc_t)
returns integer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_partition_sql)" language c;
alter routine  "informix".getpartitiondesc (tsPartitionDesc_t)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_partition_sql)");
alter routine  "informix".getpartitiondesc (tsPartitionDesc_t)
	with (add not variant);

create function "informix".assign (Calendar)
returns Calendar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_assign)" language c;
alter routine  "informix".assign (Calendar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_assign)");
alter routine  "informix".assign (Calendar)
	with (add not variant);

create function "informix".expand (CalendarPattern,lvarchar)
returns CalendarPattern
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_expand_sql)" language c;
alter routine  "informix".expand (CalendarPattern,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_expand_sql)");
alter routine  "informix".expand (CalendarPattern,lvarchar)
	with (add not variant);

create function "informix".collapse (CalendarPattern,lvarchar)
returns CalendarPattern
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_collapse_sql)" language c;
alter routine  "informix".collapse (CalendarPattern,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_collapse_sql)");
alter routine  "informix".collapse (CalendarPattern,lvarchar)
	with (add not variant);

create function "informix".notop (CalendarPattern)
returns CalendarPattern
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_not)" language c;
alter routine  "informix".notop (CalendarPattern)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_not)");
alter routine  "informix".notop (CalendarPattern)
	with (add not variant);

create function "informix".andop (CalendarPattern,CalendarPattern)
returns CalendarPattern
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_and)" language c;
alter routine  "informix".andop (CalendarPattern,CalendarPattern)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_and)");
alter routine  "informix".andop (CalendarPattern,CalendarPattern)
	with (add not variant);

create function "informix".orop (CalendarPattern,CalendarPattern)
returns CalendarPattern
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_or)" language c;
alter routine  "informix".orop (CalendarPattern,CalendarPattern)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattern_or)");
alter routine  "informix".orop (CalendarPattern,CalendarPattern)
	with (add not variant);

create function "informix".andop (Calendar,Calendar)
returns Calendar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_and)" language c;
alter routine  "informix".andop (Calendar,Calendar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_and)");
alter routine  "informix".andop (Calendar,Calendar)
	with (add not variant);

create function "informix".orop (Calendar,Calendar)
returns Calendar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_or)" language c;
alter routine  "informix".orop (Calendar,Calendar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calendar_or)");
alter routine  "informix".orop (Calendar,Calendar)
	with (add not variant);

create function "informix".calstamp (lvarchar,datetime year to fraction(5),int)
returns datetime year to fraction(5)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_stamp_sql)" language c;
alter routine  "informix".calstamp (lvarchar,datetime year to fraction(5),int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_stamp_sql)");
alter routine  "informix".calstamp (lvarchar,datetime year to fraction(5),int)
	with (add not variant);

create function "informix".calindex (lvarchar,datetime year to fraction(5),datetime year to fraction(5))
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_intervals)" language c;
alter routine  "informix".calindex (lvarchar,datetime year to fraction(5),datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_intervals)");
alter routine  "informix".calindex (lvarchar,datetime year to fraction(5),datetime year to fraction(5))
	with (add not variant);

create function "informix".calrange (lvarchar,datetime year to fraction(5),datetime year to fraction(5))
returns list (datetime year to fraction(5) not null)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_range_sql)" language c;
alter routine  "informix".calrange (lvarchar,datetime year to fraction(5),datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_range_sql)");
alter routine  "informix".calrange (lvarchar,datetime year to fraction(5),datetime year to fraction(5))
	with (add not variant);

create function "informix".calrange (lvarchar,datetime year to fraction(5),int)
returns list (datetime year to fraction(5) not null)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_range_num)" language c;
alter routine  "informix".calrange (lvarchar,datetime year to fraction(5),int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_range_num)");
alter routine  "informix".calrange (lvarchar,datetime year to fraction(5),int)
	with (add not variant);

create function "informix".assign (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(timeseries_assign)" language c;
alter routine  "informix".assign (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(timeseries_assign)");

create function "informix".update (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(timeseries_update)" language c;
alter routine  "informix".update (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(timeseries_update)");
alter routine  "informix".update (TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".update (TimeSeries,TimeSeries)
	with (add not variant);

create function "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,int,lvarchar,TimeSeriesMeta)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_short_meta_sql)" language c;
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,int,lvarchar,TimeSeriesMeta)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_short_meta_sql)");
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,int,lvarchar,TimeSeriesMeta)
	with (add handlesnulls);
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,int,lvarchar,TimeSeriesMeta)
	with (add not variant);

create function "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,lvarchar,TimeSeriesMeta,multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_reg_set_meta_sql)" language c;
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,lvarchar,TimeSeriesMeta,multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_reg_set_meta_sql)");
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,lvarchar,TimeSeriesMeta,multiset)
	with (add handlesnulls);
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,lvarchar,TimeSeriesMeta,multiset)
	with (add not variant);

create function "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,int,lvarchar,TimeSeriesMeta)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_short_irr_meta_sql)" language c;
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,int,lvarchar,TimeSeriesMeta)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_short_irr_meta_sql)");
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,int,lvarchar,TimeSeriesMeta)
	with (add handlesnulls);
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,int,lvarchar,TimeSeriesMeta)
	with (add not variant);

create function "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,lvarchar,TimeSeriesMeta,multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_irr_set_meta_sql)" language c;
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,lvarchar,TimeSeriesMeta,multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_irr_set_meta_sql)");
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,lvarchar,TimeSeriesMeta,multiset)
	with (add handlesnulls);
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,lvarchar,TimeSeriesMeta,multiset)
	with (add not variant);

create function "informix".getmetadata (TimeSeries)
returns TimeSeriesMeta
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_metadata_sql)" language c;
alter routine  "informix".getmetadata (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_metadata_sql)");
alter routine  "informix".getmetadata (TimeSeries)
	with (add handlesnulls);
alter routine  "informix".getmetadata (TimeSeries)
	with (add not variant);

create function "informix".updmetadata (TimeSeries,TimeSeriesMeta)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_update_metadata_sql)" language c;
alter routine  "informix".updmetadata (TimeSeries,TimeSeriesMeta)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_update_metadata_sql)");
alter routine  "informix".updmetadata (TimeSeries,TimeSeriesMeta)
	with (add handlesnulls);
alter routine  "informix".updmetadata (TimeSeries,TimeSeriesMeta)
	with (add not variant);

create function "informix".getmetatypename (TimeSeries)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_metadata_typename_sql)" language c;
alter routine  "informix".getmetatypename (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_metadata_typename_sql)");
alter routine  "informix".getmetatypename (TimeSeries)
	with (add not variant);

create function "informix".getindex (TimeSeries,datetime year to fraction(5))
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_index_sql)" language c;
alter routine  "informix".getindex (TimeSeries,datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_index_sql)");
alter routine  "informix".getindex (TimeSeries,datetime year to fraction(5))
	with (add not variant);

create function "informix".getstamp (TimeSeries,integer)
returns datetime year to fraction(5)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_time_sql)" language c;
alter routine  "informix".getstamp (TimeSeries,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_time_sql)");
alter routine  "informix".getstamp (TimeSeries,integer)
	with (add not variant);

create function "informix".getnelems (TimeSeries)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_nelems_sql)" language c;
alter routine  "informix".getnelems (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_nelems_sql)");
alter routine  "informix".getnelems (TimeSeries)
	with (add not variant);

create function "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,int,lvarchar)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_short_sql)" language c;
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,int,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_short_sql)");
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,int,lvarchar)
	with (add handlesnulls);
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,int,lvarchar)
	with (add not variant);

create function "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,lvarchar,multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_reg_set_sql)" language c;
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,lvarchar,multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_reg_set_sql)");
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,lvarchar,multiset)
	with (add handlesnulls);
alter routine  "informix".tscreate (lvarchar,datetime year to fraction(5),int,int,lvarchar,multiset)
	with (add not variant);

create function "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,int,lvarchar)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_short_irr_sql)" language c;
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,int,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_short_irr_sql)");
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,int,lvarchar)
	with (add handlesnulls);
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,int,lvarchar)
	with (add not variant);

create function "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,lvarchar,multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_irr_set_sql)" language c;
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,lvarchar,multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_irr_set_sql)");
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,lvarchar,multiset)
	with (add handlesnulls);
alter routine  "informix".tscreateirr (lvarchar,datetime year to fraction(5),int,int,lvarchar,multiset)
	with (add not variant);

create function "informix".bulkload (TimeSeries,lvarchar,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_bulk_load_sql)" language c;
alter routine  "informix".bulkload (TimeSeries,lvarchar,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_bulk_load_sql)");
alter routine  "informix".bulkload (TimeSeries,lvarchar,integer)
	with (add handlesnulls);
alter routine  "informix".bulkload (TimeSeries,lvarchar,integer)
	with (add not variant);

create function "informix".puttimeseries (TimeSeries,TimeSeries,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_ts_sql)" language c;
alter routine  "informix".puttimeseries (TimeSeries,TimeSeries,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_ts_sql)");
alter routine  "informix".puttimeseries (TimeSeries,TimeSeries,integer)
	with (add handlesnulls);
alter routine  "informix".puttimeseries (TimeSeries,TimeSeries,integer)
	with (add not variant);

create function "informix".getorigin (TimeSeries)
returns datetime year to fraction(5)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_origin_sql)" language c;
alter routine  "informix".getorigin (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_origin_sql)");
alter routine  "informix".getorigin (TimeSeries)
	with (add not variant);

create function "informix".setorigin (TimeSeries,datetime year to fraction(5))
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_set_origin_sql)" language c;
alter routine  "informix".setorigin (TimeSeries,datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_set_origin_sql)");
alter routine  "informix".setorigin (TimeSeries,datetime year to fraction(5))
	with (add handlesnulls);
alter routine  "informix".setorigin (TimeSeries,datetime year to fraction(5))
	with (add not variant);

create function "informix".getinterval (TimeSeries)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_interval_sql)" language c;
alter routine  "informix".getinterval (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_interval_sql)");
alter routine  "informix".getinterval (TimeSeries)
	with (add not variant);

create function "informix".getcalendar (TimeSeries)
returns Calendar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_calendar_sql)" language c;
alter routine  "informix".getcalendar (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_calendar_sql)");
alter routine  "informix".getcalendar (TimeSeries)
	with (add not variant);

create function "informix".getcalendarname (TimeSeries)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_calendar_name_sql)" language c;
alter routine  "informix".getcalendarname (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_calendar_name_sql)");
alter routine  "informix".getcalendarname (TimeSeries)
	with (add not variant);

create function "informix".getcontainername (TimeSeries)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_container_name_sql)" language c;
alter routine  "informix".getcontainername (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_container_name_sql)");
alter routine  "informix".getcontainername (TimeSeries)
	with (add not variant);

create function "informix".instanceid (TimeSeries)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_instid)" language c;
alter routine  "informix".instanceid (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_instid)");
alter routine  "informix".instanceid (TimeSeries)
	with (add not variant);

create function "informix".putnthelem (TimeSeries,row,int,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_nth_elem_sql)" language c;
alter routine  "informix".putnthelem (TimeSeries,row,int,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_nth_elem_sql)");
alter routine  "informix".putnthelem (TimeSeries,row,int,integer)
	with (add handlesnulls);
alter routine  "informix".putnthelem (TimeSeries,row,int,integer)
	with (add not variant);

create function "informix".putelem (TimeSeries,row,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_elem_sql)" language c;
alter routine  "informix".putelem (TimeSeries,row,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_elem_sql)");
alter routine  "informix".putelem (TimeSeries,row,integer)
	with (add handlesnulls);
alter routine  "informix".putelem (TimeSeries,row,integer)
	with (add not variant);

create function "informix".putelemnodups (TimeSeries,row,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_elem_no_dups_sql)" language c;
alter routine  "informix".putelemnodups (TimeSeries,row,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_elem_no_dups_sql)");
alter routine  "informix".putelemnodups (TimeSeries,row,integer)
	with (add handlesnulls);
alter routine  "informix".putelemnodups (TimeSeries,row,integer)
	with (add not variant);

create function "informix".putset (TimeSeries,multiset,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_set_sql)" language c;
alter routine  "informix".putset (TimeSeries,multiset,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_set_sql)");
alter routine  "informix".putset (TimeSeries,multiset,integer)
	with (add handlesnulls);
alter routine  "informix".putset (TimeSeries,multiset,integer)
	with (add not variant);

create function "informix".inselem (TimeSeries,row,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_ins_elem_sql)" language c;
alter routine  "informix".inselem (TimeSeries,row,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_ins_elem_sql)");
alter routine  "informix".inselem (TimeSeries,row,integer)
	with (add handlesnulls);
alter routine  "informix".inselem (TimeSeries,row,integer)
	with (add not variant);

create function "informix".insset (TimeSeries,multiset,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_ins_set_sql)" language c;
alter routine  "informix".insset (TimeSeries,multiset,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_ins_set_sql)");
alter routine  "informix".insset (TimeSeries,multiset,integer)
	with (add handlesnulls);
alter routine  "informix".insset (TimeSeries,multiset,integer)
	with (add not variant);

create function "informix".updelem (TimeSeries,row,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_upd_elem_sql)" language c;
alter routine  "informix".updelem (TimeSeries,row,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_upd_elem_sql)");
alter routine  "informix".updelem (TimeSeries,row,integer)
	with (add handlesnulls);
alter routine  "informix".updelem (TimeSeries,row,integer)
	with (add not variant);

create function "informix".updset (TimeSeries,multiset,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_upd_set_sql)" language c;
alter routine  "informix".updset (TimeSeries,multiset,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_upd_set_sql)");
alter routine  "informix".updset (TimeSeries,multiset,integer)
	with (add handlesnulls);
alter routine  "informix".updset (TimeSeries,multiset,integer)
	with (add not variant);

create function "informix".delelem (TimeSeries,datetime year to fraction(5),integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_del_elem_sql)" language c;
alter routine  "informix".delelem (TimeSeries,datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_del_elem_sql)");
alter routine  "informix".delelem (TimeSeries,datetime year to fraction(5),integer)
	with (add handlesnulls);
alter routine  "informix".delelem (TimeSeries,datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".hideelem (TimeSeries,multiset (datetime year to fraction(5) not null),integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_hide_elem_set_sql)" language c;
alter routine  "informix".hideelem (TimeSeries,multiset (datetime year to fraction(5) not null),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_hide_elem_set_sql)");
alter routine  "informix".hideelem (TimeSeries,multiset (datetime year to fraction(5) not null),integer)
	with (add handlesnulls);
alter routine  "informix".hideelem (TimeSeries,multiset (datetime year to fraction(5) not null),integer)
	with (add not variant);

create function "informix".hideelem (TimeSeries,datetime year to fraction(5),integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_hide_elem_sql)" language c;
alter routine  "informix".hideelem (TimeSeries,datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_hide_elem_sql)");
alter routine  "informix".hideelem (TimeSeries,datetime year to fraction(5),integer)
	with (add handlesnulls);
alter routine  "informix".hideelem (TimeSeries,datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".revealelem (TimeSeries,datetime year to fraction(5))
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_unhide_elem_sql)" language c;
alter routine  "informix".revealelem (TimeSeries,datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_unhide_elem_sql)");
alter routine  "informix".revealelem (TimeSeries,datetime year to fraction(5))
	with (add handlesnulls);
alter routine  "informix".revealelem (TimeSeries,datetime year to fraction(5))
	with (add not variant);

create function "informix".revealelem (TimeSeries,multiset (datetime year to fraction(5) not null))
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_unhide_elem_set_sql)" language c;
alter routine  "informix".revealelem (TimeSeries,multiset (datetime year to fraction(5) not null))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_unhide_elem_set_sql)");
alter routine  "informix".revealelem (TimeSeries,multiset (datetime year to fraction(5) not null))
	with (add handlesnulls);
alter routine  "informix".revealelem (TimeSeries,multiset (datetime year to fraction(5) not null))
	with (add not variant);

create function "informix".delclip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_del_clip_sql)" language c;
alter routine  "informix".delclip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_del_clip_sql)");
alter routine  "informix".delclip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add handlesnulls);
alter routine  "informix".delclip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".getnthelem (TimeSeries,int,integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_nth_elem_sql)" language c;
alter routine  "informix".getnthelem (TimeSeries,int,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_nth_elem_sql)");
alter routine  "informix".getnthelem (TimeSeries,int,integer)
	with (add not variant);

create function "informix".getelem (TimeSeries,datetime year to fraction(5),integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_elem_sql)" language c;
alter routine  "informix".getelem (TimeSeries,datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_elem_sql)");
alter routine  "informix".getelem (TimeSeries,datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".getlastvalid (TimeSeries,datetime year to fraction(5),integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_last_valid_row_sql)" language c;
alter routine  "informix".getlastvalid (TimeSeries,datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_last_valid_row_sql)");
alter routine  "informix".getlastvalid (TimeSeries,datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".getnextvalid (TimeSeries,datetime year to fraction(5),integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_next_valid_row_sql)" language c;
alter routine  "informix".getnextvalid (TimeSeries,datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_next_valid_row_sql)");
alter routine  "informix".getnextvalid (TimeSeries,datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".getpreviousvalid (TimeSeries,datetime year to fraction(5),integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_previous_valid_row_sql)" language c;
alter routine  "informix".getpreviousvalid (TimeSeries,datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_previous_valid_row_sql)");
alter routine  "informix".getpreviousvalid (TimeSeries,datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".getlastelem (TimeSeries,integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_last_row_sql)" language c;
alter routine  "informix".getlastelem (TimeSeries,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_last_row_sql)");
alter routine  "informix".getlastelem (TimeSeries,integer)
	with (add not variant);

create function "informix".getfirstelem (TimeSeries,integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_first_row_sql)" language c;
alter routine  "informix".getfirstelem (TimeSeries,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_first_row_sql)");
alter routine  "informix".getfirstelem (TimeSeries,integer)
	with (add not variant);

create function "informix".clip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_times_sql)" language c;
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_times_sql)");
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
	with (add handlesnulls);
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
	with (add not variant);

create function "informix".clip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_times_flags_sql)" language c;
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_times_flags_sql)");
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),int)
	with (add handlesnulls);
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),int)
	with (add not variant);

create function "informix".clip (TimeSeries,datetime year to fraction(5),int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_time_offs_sql)" language c;
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_time_offs_sql)");
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),int)
	with (add handlesnulls);
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),int)
	with (add not variant);

create function "informix".clip (TimeSeries,int,datetime year to fraction(5))
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_offs_time_sql)" language c;
alter routine  "informix".clip (TimeSeries,int,datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_offs_time_sql)");
alter routine  "informix".clip (TimeSeries,int,datetime year to fraction(5))
	with (add handlesnulls);
alter routine  "informix".clip (TimeSeries,int,datetime year to fraction(5))
	with (add not variant);

create function "informix".clip (TimeSeries,datetime year to fraction(5),int,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_time_offs_flags_sql)" language c;
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),int,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_time_offs_flags_sql)");
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),int,int)
	with (add handlesnulls);
alter routine  "informix".clip (TimeSeries,datetime year to fraction(5),int,int)
	with (add not variant);

create function "informix".clip (TimeSeries,int,datetime year to fraction(5),int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_offs_time_flags_sql)" language c;
alter routine  "informix".clip (TimeSeries,int,datetime year to fraction(5),int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_offs_time_flags_sql)");
alter routine  "informix".clip (TimeSeries,int,datetime year to fraction(5),int)
	with (add handlesnulls);
alter routine  "informix".clip (TimeSeries,int,datetime year to fraction(5),int)
	with (add not variant);

create function "informix".clip (TimeSeries,int,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_sql)" language c;
alter routine  "informix".clip (TimeSeries,int,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_sql)");
alter routine  "informix".clip (TimeSeries,int,int)
	with (add handlesnulls);
alter routine  "informix".clip (TimeSeries,int,int)
	with (add not variant);

create function "informix".clip (TimeSeries,int,int,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_flags_sql)" language c;
alter routine  "informix".clip (TimeSeries,int,int,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_flags_sql)");
alter routine  "informix".clip (TimeSeries,int,int,int)
	with (add handlesnulls);
alter routine  "informix".clip (TimeSeries,int,int,int)
	with (add not variant);

create function "informix".clipcount (TimeSeries,datetime year to fraction(5),int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_count_sql)" language c;
alter routine  "informix".clipcount (TimeSeries,datetime year to fraction(5),int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_count_sql)");
alter routine  "informix".clipcount (TimeSeries,datetime year to fraction(5),int)
	with (add handlesnulls);
alter routine  "informix".clipcount (TimeSeries,datetime year to fraction(5),int)
	with (add not variant);

create function "informix".clipcount (TimeSeries,datetime year to fraction(5),int,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_count_flags_sql)" language c;
alter routine  "informix".clipcount (TimeSeries,datetime year to fraction(5),int,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_clip_count_flags_sql)");
alter routine  "informix".clipcount (TimeSeries,datetime year to fraction(5),int,int)
	with (add handlesnulls);
alter routine  "informix".clipcount (TimeSeries,datetime year to fraction(5),int,int)
	with (add not variant);

create function "informix".clipgetcount (TimeSeries,datetime year to fraction(5) default null,datetime year to fraction(5) default null,integer default 0)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_count_clip_sql)" language c;
alter routine  "informix".clipgetcount (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_count_clip_sql)");
alter routine  "informix".clipgetcount (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add handlesnulls);
alter routine  "informix".clipgetcount (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".lag (TimeSeries,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_lag_sql)" language c;
alter routine  "informix".lag (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_lag_sql)");
alter routine  "informix".lag (TimeSeries,int)
	with (add handlesnulls);
alter routine  "informix".lag (TimeSeries,int)
	with (add not variant);

create function "informix".withinc (TimeSeries,datetime year to fraction(5),lvarchar,int,lvarchar)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_within_c_sql)" language c;
alter routine  "informix".withinc (TimeSeries,datetime year to fraction(5),lvarchar,int,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_within_c_sql)");
alter routine  "informix".withinc (TimeSeries,datetime year to fraction(5),lvarchar,int,lvarchar)
	with (add handlesnulls);
alter routine  "informix".withinc (TimeSeries,datetime year to fraction(5),lvarchar,int,lvarchar)
	with (add not variant);

create function "informix".withinr (TimeSeries,datetime year to fraction(5),lvarchar,int,lvarchar)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_within_r_sql)" language c;
alter routine  "informix".withinr (TimeSeries,datetime year to fraction(5),lvarchar,int,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_within_r_sql)");
alter routine  "informix".withinr (TimeSeries,datetime year to fraction(5),lvarchar,int,lvarchar)
	with (add handlesnulls);
alter routine  "informix".withinr (TimeSeries,datetime year to fraction(5),lvarchar,int,lvarchar)
	with (add not variant);

create function "informix".intersect (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_2_sql)" language c;
alter routine  "informix".intersect (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_2_sql)");
alter routine  "informix".intersect (TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_3_sql)" language c;
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_3_sql)");
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_4_sql)" language c;
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_4_sql)");
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_5_sql)" language c;
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_5_sql)");
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_6_sql)" language c;
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_6_sql)");
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_7_sql)" language c;
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_7_sql)");
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_8_sql)" language c;
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_8_sql)");
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_set_sql)" language c;
alter routine  "informix".intersect (multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_set_sql)");
alter routine  "informix".intersect (multiset)
	with (add handlesnulls);
alter routine  "informix".intersect (multiset)
	with (add notemplatearg);

create function "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_2_sql)" language c;
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_2_sql)");
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_3_sql)" language c;
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_3_sql)");
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_4_sql)" language c;
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_4_sql)");
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_5_sql)" language c;
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_5_sql)");
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_6_sql)" language c;
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_6_sql)");
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_7_sql)" language c;
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_7_sql)");
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_8_sql)" language c;
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_8_sql)");
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_set_sql)" language c;
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intersect_clip_set_sql)");
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (add handlesnulls);
alter routine  "informix".intersect (datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (add notemplatearg);

create function "informix".union (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_2_sql)" language c;
alter routine  "informix".union (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_2_sql)");
alter routine  "informix".union (TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_3_sql)" language c;
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_3_sql)");
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_4_sql)" language c;
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_4_sql)");
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_5_sql)" language c;
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_5_sql)");
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_6_sql)" language c;
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_6_sql)");
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_7_sql)" language c;
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_7_sql)");
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_8_sql)" language c;
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_8_sql)");
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_set_sql)" language c;
alter routine  "informix".union (multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_set_sql)");
alter routine  "informix".union (multiset)
	with (add handlesnulls);
alter routine  "informix".union (multiset)
	with (add notemplatearg);

create function "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_2_sql)" language c;
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_2_sql)");
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_3_sql)" language c;
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_3_sql)");
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_4_sql)" language c;
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_4_sql)");
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_5_sql)" language c;
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_5_sql)");
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_6_sql)" language c;
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_6_sql)");
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_7_sql)" language c;
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_7_sql)");
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_8_sql)" language c;
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_8_sql)");
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".union (datetime year to fraction(5),datetime year to fraction(5),multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_set_sql)" language c;
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_union_clip_set_sql)");
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (add handlesnulls);
alter routine  "informix".union (datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (add notemplatearg);

create function "informix".isregular (TimeSeries)
returns boolean
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_is_regular_sql)" language c;
alter routine  "informix".isregular (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_is_regular_sql)");
alter routine  "informix".isregular (TimeSeries)
	with (add not variant);

create function "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_1_sql)" language c;
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_1_sql)");
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_2_sql)" language c;
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_2_sql)");
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_3_sql)" language c;
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_3_sql)");
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_4_sql)" language c;
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_4_sql)");
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_5_sql)" language c;
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_5_sql)");
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_6_sql)" language c;
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_6_sql)");
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_7_sql)" language c;
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_7_sql)");
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_8_sql)" language c;
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_8_sql)");
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_set_sql)" language c;
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_clip_set_sql)");
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_1_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_1_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_2_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_2_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_3_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_3_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_4_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_4_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_5_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_5_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_6_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_6_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_7_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_7_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_8_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_8_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_set_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_clip_set_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,datetime year to fraction(5),datetime year to fraction(5),multiset)
	with (add notemplatearg);

create function "informix".apply (lvarchar,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_1_sql)" language c;
alter routine  "informix".apply (lvarchar,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_1_sql)");
alter routine  "informix".apply (lvarchar,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_2_sql)" language c;
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_2_sql)");
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_3_sql)" language c;
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_3_sql)");
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_4_sql)" language c;
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_4_sql)");
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_5_sql)" language c;
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_5_sql)");
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_6_sql)" language c;
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_6_sql)");
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_7_sql)" language c;
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_7_sql)");
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_8_sql)" language c;
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_8_sql)");
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_set_sql)" language c;
alter routine  "informix".apply (lvarchar,multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_set_sql)");
alter routine  "informix".apply (lvarchar,multiset)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,multiset)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_1_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_1_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_2_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_2_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries)
	with (add handlesnulls);

create function "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_3_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_3_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_4_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_4_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_5_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_5_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_6_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_6_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_7_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_7_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_8_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_8_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".apply (lvarchar,lvarchar,multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_set_sql)" language c;
alter routine  "informix".apply (lvarchar,lvarchar,multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_applywf_set_sql)");
alter routine  "informix".apply (lvarchar,lvarchar,multiset)
	with (add handlesnulls);
alter routine  "informix".apply (lvarchar,lvarchar,multiset)
	with (add notemplatearg);

create function "informix".setcontainername (TimeSeries,lvarchar)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_set_container_sql)" language c;
alter routine  "informix".setcontainername (TimeSeries,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_set_container_sql)");
alter routine  "informix".setcontainername (TimeSeries,lvarchar)
	with (add handlesnulls);
alter routine  "informix".setcontainername (TimeSeries,lvarchar)
	with (add not variant);

create function "informix".tsrunningavg (real,int)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_avg_sql)" language c;
alter routine  "informix".tsrunningavg (real,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_avg_sql)");
alter routine  "informix".tsrunningavg (real,int)
	with (add handlesnulls);

create function "informix".tsrunningavg (double precision,int)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_avg_double_sql)" language c;
alter routine  "informix".tsrunningavg (double precision,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_avg_double_sql)");
alter routine  "informix".tsrunningavg (double precision,int)
	with (add handlesnulls);

create function "informix".tsrunningsum (real,int)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_sum_sql)" language c;
alter routine  "informix".tsrunningsum (real,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_sum_sql)");
alter routine  "informix".tsrunningsum (real,int)
	with (add handlesnulls);

create function "informix".tsrunningsum (double precision,int)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_sum_double_sql)" language c;
alter routine  "informix".tsrunningsum (double precision,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_sum_double_sql)");
alter routine  "informix".tsrunningsum (double precision,int)
	with (add handlesnulls);

create function "informix".tsprevious (int)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(previous_int_sql)" language c;
alter routine  "informix".tsprevious (int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(previous_int_sql)");
alter routine  "informix".tsprevious (int)
	with (add handlesnulls);

create function "informix".tsprevious (real)
returns real
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(previous_float_sql)" language c;
alter routine  "informix".tsprevious (real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(previous_float_sql)");
alter routine  "informix".tsprevious (real)
	with (add handlesnulls);

create function "informix".tsprevious (double precision)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(previous_double_sql)" language c;
alter routine  "informix".tsprevious (double precision)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(previous_double_sql)");
alter routine  "informix".tsprevious (double precision)
	with (add handlesnulls);

create function "informix".tsaddprevious (real)
returns real
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(add_previous_float_sql)" language c;
alter routine  "informix".tsaddprevious (real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(add_previous_float_sql)");
alter routine  "informix".tsaddprevious (real)
	with (add handlesnulls);

create function "informix".tsaddprevious (double precision)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(add_previous_double_sql)" language c;
alter routine  "informix".tsaddprevious (double precision)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(add_previous_double_sql)");
alter routine  "informix".tsaddprevious (double precision)
	with (add handlesnulls);

create function "informix".tsdecay (real,real,real)
returns real
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(decay_float_sql)" language c;
alter routine  "informix".tsdecay (real,real,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(decay_float_sql)");

create function "informix".tsdecay (double precision,double precision,double precision)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(decay_double_sql)" language c;
alter routine  "informix".tsdecay (double precision,double precision,double precision)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(decay_double_sql)");

create function "informix".tscmp (real,real)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(Cmp_sql)" language c;
alter routine  "informix".tscmp (real,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(Cmp_sql)");
alter routine  "informix".tscmp (real,real)
	with (add handlesnulls);
alter routine  "informix".tscmp (real,real)
	with (add not variant);

create function "informix".tscmp (double precision,double precision)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(Cmp_double_sql)" language c;
alter routine  "informix".tscmp (double precision,double precision)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(Cmp_double_sql)");
alter routine  "informix".tscmp (double precision,double precision)
	with (add handlesnulls);
alter routine  "informix".tscmp (double precision,double precision)
	with (add not variant);

create function "informix".applycalendar (TimeSeries,lvarchar,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_restrict_sql)" language c;
alter routine  "informix".applycalendar (TimeSeries,lvarchar,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_restrict_sql)");
alter routine  "informix".applycalendar (TimeSeries,lvarchar,integer)
	with (add handlesnulls);
alter routine  "informix".applycalendar (TimeSeries,lvarchar,integer)
	with (add not variant);

create function "informix".transpose (TimeSeries,datetime year to fraction(5) default null,datetime year to fraction(5) default null,int default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_transpose_flags_sql)" language c;
alter routine  "informix".transpose (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_transpose_flags_sql)");
alter routine  "informix".transpose (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),int)
	with (add handlesnulls);
alter routine  "informix".transpose (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),int)
	with (add not variant);
alter routine  "informix".transpose (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),int)
	with (add iterator);

create function "informix".aggregateby (lvarchar,lvarchar,TimeSeries,integer default 0,datetime year to fraction(5) default NULL,datetime year to fraction(5) default NULL)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_aggregate_by_sql)" language c;
alter routine  "informix".aggregateby (lvarchar,lvarchar,TimeSeries,integer,datetime year to fraction(5),datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_aggregate_by_sql)");
alter routine  "informix".aggregateby (lvarchar,lvarchar,TimeSeries,integer,datetime year to fraction(5),datetime year to fraction(5))
	with (add handlesnulls);
alter routine  "informix".aggregateby (lvarchar,lvarchar,TimeSeries,integer,datetime year to fraction(5),datetime year to fraction(5))
	with (add not variant);
alter routine  "informix".aggregateby (lvarchar,lvarchar,TimeSeries,integer,datetime year to fraction(5),datetime year to fraction(5))
	with (add notemplatearg);

create function "informix".timeseriesbsapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_begin_scan_api)" language c;
alter routine  "informix".timeseriesbsapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_begin_scan_api)");
alter routine  "informix".timeseriesbsapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesbsapi ()
	with (add not variant);
alter routine  "informix".timeseriesbsapi ()
	with (add internal);

create function "informix".timeseriesnextapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_next_api)" language c;
alter routine  "informix".timeseriesnextapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_next_api)");
alter routine  "informix".timeseriesnextapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesnextapi ()
	with (add not variant);
alter routine  "informix".timeseriesnextapi ()
	with (add internal);

create function "informix".timeseriescoapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_current_offset_api)" language c;
alter routine  "informix".timeseriescoapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_current_offset_api)");
alter routine  "informix".timeseriescoapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriescoapi ()
	with (add not variant);
alter routine  "informix".timeseriescoapi ()
	with (add internal);

create function "informix".timeseriescsapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_current_timestamp_api)" language c;
alter routine  "informix".timeseriescsapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_current_timestamp_api)");
alter routine  "informix".timeseriescsapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriescsapi ()
	with (add not variant);
alter routine  "informix".timeseriescsapi ()
	with (add internal);

create function "informix".timeseriesgcbnapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_col_by_name_api)" language c;
alter routine  "informix".timeseriesgcbnapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_col_by_name_api)");
alter routine  "informix".timeseriesgcbnapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgcbnapi ()
	with (add not variant);
alter routine  "informix".timeseriesgcbnapi ()
	with (add internal);

create function "informix".timeseriesgcbnmapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_col_by_number_api)" language c;
alter routine  "informix".timeseriesgcbnmapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_col_by_number_api)");
alter routine  "informix".timeseriesgcbnmapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgcbnmapi ()
	with (add not variant);
alter routine  "informix".timeseriesgcbnmapi ()
	with (add internal);

create function "informix".timeseriesesapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_end_scan_api)" language c;
alter routine  "informix".timeseriesesapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_end_scan_api)");
alter routine  "informix".timeseriesesapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesesapi ()
	with (add not variant);
alter routine  "informix".timeseriesesapi ()
	with (add internal);

create function "informix".timeseriesmakeapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_api)" language c;
alter routine  "informix".timeseriesmakeapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_api)");
alter routine  "informix".timeseriesmakeapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesmakeapi ()
	with (add not variant);
alter routine  "informix".timeseriesmakeapi ()
	with (add internal);

create function "informix".tsupdmetaapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_update_metadata_api)" language c;
alter routine  "informix".tsupdmetaapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_update_metadata_api)");

create function "informix".tsgetmetaapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_metadata_api)" language c;
alter routine  "informix".tsgetmetaapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_metadata_api)");

create function "informix".timeseriesputleapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_last_elem_api)" language c;
alter routine  "informix".timeseriesputleapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_last_elem_api)");
alter routine  "informix".timeseriesputleapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesputleapi ()
	with (add not variant);
alter routine  "informix".timeseriesputleapi ()
	with (add internal);

create function "informix".timeseriespneapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_nth_elem_api)" language c;
alter routine  "informix".timeseriespneapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_nth_elem_api)");
alter routine  "informix".timeseriespneapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriespneapi ()
	with (add not variant);
alter routine  "informix".timeseriespneapi ()
	with (add internal);

create function "informix".timeseriespeapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_elem_api)" language c;
alter routine  "informix".timeseriespeapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_elem_api)");
alter routine  "informix".timeseriespeapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriespeapi ()
	with (add not variant);
alter routine  "informix".timeseriespeapi ()
	with (add internal);

create function "informix".timeseriespendapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_elem_no_dups_api)" language c;
alter routine  "informix".timeseriespendapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_elem_no_dups_api)");
alter routine  "informix".timeseriespendapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriespendapi ()
	with (add not variant);
alter routine  "informix".timeseriespendapi ()
	with (add internal);

create function "informix".timeseriesieapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_ins_elem_api)" language c;
alter routine  "informix".timeseriesieapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_ins_elem_api)");
alter routine  "informix".timeseriesieapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesieapi ()
	with (add not variant);
alter routine  "informix".timeseriesieapi ()
	with (add internal);

create function "informix".timeseriesueapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_upd_elem_api)" language c;
alter routine  "informix".timeseriesueapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_upd_elem_api)");
alter routine  "informix".timeseriesueapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesueapi ()
	with (add not variant);
alter routine  "informix".timeseriesueapi ()
	with (add internal);

create function "informix".timeseriesdelapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_del_elem_api)" language c;
alter routine  "informix".timeseriesdelapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_del_elem_api)");
alter routine  "informix".timeseriesdelapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesdelapi ()
	with (add not variant);
alter routine  "informix".timeseriesdelapi ()
	with (add internal);

create function "informix".timeseriesgneapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_nth_elem_api)" language c;
alter routine  "informix".timeseriesgneapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_nth_elem_api)");
alter routine  "informix".timeseriesgneapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgneapi ()
	with (add not variant);
alter routine  "informix".timeseriesgneapi ()
	with (add internal);

create function "informix".timeseriesgleapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_last_elem_api)" language c;
alter routine  "informix".timeseriesgleapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_last_elem_api)");
alter routine  "informix".timeseriesgleapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgleapi ()
	with (add not variant);
alter routine  "informix".timeseriesgleapi ()
	with (add internal);

create function "informix".timeseriesgeapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_elem_api)" language c;
alter routine  "informix".timeseriesgeapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_elem_api)");
alter routine  "informix".timeseriesgeapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgeapi ()
	with (add not variant);
alter routine  "informix".timeseriesgeapi ()
	with (add internal);

create function "informix".timeseriesgfeapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_first_elem_api)" language c;
alter routine  "informix".timeseriesgfeapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_first_elem_api)");
alter routine  "informix".timeseriesgfeapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgfeapi ()
	with (add not variant);
alter routine  "informix".timeseriesgfeapi ()
	with (add internal);

create function "informix".timeseriesnvapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_next_valid_api)" language c;
alter routine  "informix".timeseriesnvapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_next_valid_api)");
alter routine  "informix".timeseriesnvapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesnvapi ()
	with (add not variant);
alter routine  "informix".timeseriesnvapi ()
	with (add internal);

create function "informix".timeseriespvapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_previous_valid_api)" language c;
alter routine  "informix".timeseriespvapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_previous_valid_api)");
alter routine  "informix".timeseriespvapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriespvapi ()
	with (add not variant);
alter routine  "informix".timeseriespvapi ()
	with (add internal);

create function "informix".timeserieslvapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_last_valid_api)" language c;
alter routine  "informix".timeserieslvapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_last_valid_api)");
alter routine  "informix".timeserieslvapi ()
	with (add handlesnulls);
alter routine  "informix".timeserieslvapi ()
	with (add not variant);
alter routine  "informix".timeserieslvapi ()
	with (add internal);

create function "informix".timeseriesgiapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_index_api)" language c;
alter routine  "informix".timeseriesgiapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_index_api)");
alter routine  "informix".timeseriesgiapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgiapi ()
	with (add not variant);
alter routine  "informix".timeseriesgiapi ()
	with (add internal);

create function "informix".timeseriesheapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_hide_elem_api)" language c;
alter routine  "informix".timeseriesheapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_hide_elem_api)");
alter routine  "informix".timeseriesheapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesheapi ()
	with (add not variant);
alter routine  "informix".timeseriesheapi ()
	with (add internal);

create function "informix".timeseriesdeapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_deform_elem_api)" language c;
alter routine  "informix".timeseriesdeapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_deform_elem_api)");
alter routine  "informix".timeseriesdeapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesdeapi ()
	with (add not variant);
alter routine  "informix".timeseriesdeapi ()
	with (add internal);

create function "informix".timeseriesmeapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_make_elem_api)" language c;
alter routine  "informix".timeseriesmeapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_make_elem_api)");
alter routine  "informix".timeseriesmeapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesmeapi ()
	with (add not variant);
alter routine  "informix".timeseriesmeapi ()
	with (add internal);

create function "informix".timeseriesmebapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_make_elem_rowdesc_api)" language c;
alter routine  "informix".timeseriesmebapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_make_elem_rowdesc_api)");
alter routine  "informix".timeseriesmebapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesmebapi ()
	with (add not variant);
alter routine  "informix".timeseriesmebapi ()
	with (add internal);

create function "informix".timeseriesgnmapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_nelems_api)" language c;
alter routine  "informix".timeseriesgnmapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_nelems_api)");
alter routine  "informix".timeseriesgnmapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgnmapi ()
	with (add not variant);
alter routine  "informix".timeseriesgnmapi ()
	with (add internal);

create function "informix".timeseriesopenapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_open_internal)" language c;
alter routine  "informix".timeseriesopenapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_open_internal)");
alter routine  "informix".timeseriesopenapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesopenapi ()
	with (add not variant);
alter routine  "informix".timeseriesopenapi ()
	with (add internal);

create function "informix".timeseriescloseapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_close_internal)" language c;
alter routine  "informix".timeseriescloseapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_close_internal)");
alter routine  "informix".timeseriescloseapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriescloseapi ()
	with (add not variant);
alter routine  "informix".timeseriescloseapi ()
	with (add internal);

create function "informix".timeseriescpapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_copy_api)" language c;
alter routine  "informix".timeseriescpapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_copy_api)");
alter routine  "informix".timeseriescpapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriescpapi ()
	with (add not variant);
alter routine  "informix".timeseriescpapi ()
	with (add internal);

create function "informix".timeseriestptapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_tsdesc_api)" language c;
alter routine  "informix".timeseriestptapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_put_tsdesc_api)");
alter routine  "informix".timeseriestptapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriestptapi ()
	with (add not variant);
alter routine  "informix".timeseriestptapi ()
	with (add internal);

create function "informix".timeseriesfreeapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_free_api)" language c;
alter routine  "informix".timeseriesfreeapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_free_api)");
alter routine  "informix".timeseriesfreeapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesfreeapi ()
	with (add not variant);
alter routine  "informix".timeseriesfreeapi ()
	with (add internal);

create function "informix".timeseriesfrelapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_free_elem_api)" language c;
alter routine  "informix".timeseriesfrelapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_free_elem_api)");
alter routine  "informix".timeseriesfrelapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesfrelapi ()
	with (add not variant);
alter routine  "informix".timeseriesfrelapi ()
	with (add internal);

create function "informix".timeseriescolidapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_col_id_api)" language c;
alter routine  "informix".timeseriescolidapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_col_id_api)");
alter routine  "informix".timeseriescolidapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriescolidapi ()
	with (add not variant);
alter routine  "informix".timeseriescolidapi ()
	with (add internal);

create function "informix".timeseriescnameapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calname_api)" language c;
alter routine  "informix".timeseriescnameapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_calname_api)");
alter routine  "informix".timeseriescnameapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriescnameapi ()
	with (add not variant);
alter routine  "informix".timeseriescnameapi ()
	with (add internal);

create function "informix".timeseriesgcnapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_container_name_api)" language c;
alter routine  "informix".timeseriesgcnapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_container_name_api)");
alter routine  "informix".timeseriesgcnapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgcnapi ()
	with (add not variant);
alter routine  "informix".timeseriesgcnapi ()
	with (add internal);

create function "informix".timeseriesclstapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_stamp_api)" language c;
alter routine  "informix".timeseriesclstapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_stamp_api)");
alter routine  "informix".timeseriesclstapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesclstapi ()
	with (add not variant);
alter routine  "informix".timeseriesclstapi ()
	with (add internal);

create function "informix".timeseriesclndxapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_index_api)" language c;
alter routine  "informix".timeseriesclndxapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_index_api)");
alter routine  "informix".timeseriesclndxapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesclndxapi ()
	with (add not variant);
alter routine  "informix".timeseriesclndxapi ()
	with (add internal);

create function "informix".timeseriesclrngapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_range_api)" language c;
alter routine  "informix".timeseriesclrngapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_range_api)");
alter routine  "informix".timeseriesclrngapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesclrngapi ()
	with (add not variant);
alter routine  "informix".timeseriesclrngapi ()
	with (add internal);

create function "informix".timeseriesclrgnapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_range_num_api)" language c;
alter routine  "informix".timeseriesclrgnapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_range_num_api)");
alter routine  "informix".timeseriesclrgnapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesclrgnapi ()
	with (add not variant);
alter routine  "informix".timeseriesclrgnapi ()
	with (add internal);

create function "informix".timeseriesamrapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_read_api)" language c;
alter routine  "informix".timeseriesamrapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_read_api)");
alter routine  "informix".timeseriesamrapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesamrapi ()
	with (add not variant);
alter routine  "informix".timeseriesamrapi ()
	with (add internal);

create function "informix".timeseriesreapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_unhide_elem_api)" language c;
alter routine  "informix".timeseriesreapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_unhide_elem_api)");
alter routine  "informix".timeseriesreapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesreapi ()
	with (add not variant);
alter routine  "informix".timeseriesreapi ()
	with (add internal);

create function "informix".timeseriestcmpapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_timestamp_cmp)" language c;
alter routine  "informix".timeseriestcmpapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_timestamp_cmp)");
alter routine  "informix".timeseriestcmpapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriestcmpapi ()
	with (add not variant);
alter routine  "informix".timeseriestcmpapi ()
	with (add internal);

create function "informix".timeseriesrteapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_row_to_elem_api)" language c;
alter routine  "informix".timeseriesrteapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_row_to_elem_api)");
alter routine  "informix".timeseriesrteapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesrteapi ()
	with (add not variant);
alter routine  "informix".timeseriesrteapi ()
	with (add internal);

create function "informix".timeseriesetrapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_elem_to_row_api)" language c;
alter routine  "informix".timeseriesetrapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_elem_to_row_api)");
alter routine  "informix".timeseriesetrapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesetrapi ()
	with (add not variant);
alter routine  "informix".timeseriesetrapi ()
	with (add internal);

create function "informix".timeseriesmewbapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_make_elem_with_buf_api)" language c;
alter routine  "informix".timeseriesmewbapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_make_elem_with_buf_api)");
alter routine  "informix".timeseriesmewbapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesmewbapi ()
	with (add not variant);
alter routine  "informix".timeseriesmewbapi ()
	with (add internal);

create function "informix".timeseriescverapi (int)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_check_interface_version_api)" language c;
alter routine  "informix".timeseriescverapi (int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_check_interface_version_api)");
alter routine  "informix".timeseriescverapi (int)
	with (add not variant);
alter routine  "informix".timeseriescverapi (int)
	with (add internal);

create function "informix".plus (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (TimeSeries,TimeSeries)
	with (add not variant);
alter routine  "informix".plus (TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".plus (decimal,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (decimal,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (decimal,TimeSeries)
	with (add not variant);
alter routine  "informix".plus (decimal,TimeSeries)
	with (add notemplatearg);

create function "informix".plus (TimeSeries,decimal)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (TimeSeries,decimal)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (TimeSeries,decimal)
	with (add not variant);
alter routine  "informix".plus (TimeSeries,decimal)
	with (add notemplatearg);

create function "informix".plus (float,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (float,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (float,TimeSeries)
	with (add not variant);
alter routine  "informix".plus (float,TimeSeries)
	with (add notemplatearg);

create function "informix".plus (TimeSeries,float)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (TimeSeries,float)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (TimeSeries,float)
	with (add not variant);
alter routine  "informix".plus (TimeSeries,float)
	with (add notemplatearg);

create function "informix".plus (int,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (int,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (int,TimeSeries)
	with (add not variant);
alter routine  "informix".plus (int,TimeSeries)
	with (add notemplatearg);

create function "informix".plus (TimeSeries,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (TimeSeries,int)
	with (add not variant);
alter routine  "informix".plus (TimeSeries,int)
	with (add notemplatearg);

create function "informix".plus (money,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (money,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (money,TimeSeries)
	with (add not variant);
alter routine  "informix".plus (money,TimeSeries)
	with (add notemplatearg);

create function "informix".plus (TimeSeries,money)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (TimeSeries,money)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (TimeSeries,money)
	with (add not variant);
alter routine  "informix".plus (TimeSeries,money)
	with (add notemplatearg);

create function "informix".plus (real,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (real,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (real,TimeSeries)
	with (add not variant);
alter routine  "informix".plus (real,TimeSeries)
	with (add notemplatearg);

create function "informix".plus (TimeSeries,real)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (TimeSeries,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (TimeSeries,real)
	with (add not variant);
alter routine  "informix".plus (TimeSeries,real)
	with (add notemplatearg);

create function "informix".plus (smallint,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (smallint,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (smallint,TimeSeries)
	with (add not variant);
alter routine  "informix".plus (smallint,TimeSeries)
	with (add notemplatearg);

create function "informix".plus (TimeSeries,smallint)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (TimeSeries,smallint)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (TimeSeries,smallint)
	with (add not variant);
alter routine  "informix".plus (TimeSeries,smallint)
	with (add notemplatearg);

create function "informix".plus (row,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (row,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (row,TimeSeries)
	with (add not variant);
alter routine  "informix".plus (row,TimeSeries)
	with (add notemplatearg);

create function "informix".plus (TimeSeries,row)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)" language c;
alter routine  "informix".plus (TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_plus)");
alter routine  "informix".plus (TimeSeries,row)
	with (add not variant);
alter routine  "informix".plus (TimeSeries,row)
	with (add notemplatearg);

create function "informix".minus (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (TimeSeries,TimeSeries)
	with (add not variant);
alter routine  "informix".minus (TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".minus (decimal,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (decimal,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (decimal,TimeSeries)
	with (add not variant);
alter routine  "informix".minus (decimal,TimeSeries)
	with (add notemplatearg);

create function "informix".minus (TimeSeries,decimal)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (TimeSeries,decimal)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (TimeSeries,decimal)
	with (add not variant);
alter routine  "informix".minus (TimeSeries,decimal)
	with (add notemplatearg);

create function "informix".minus (float,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (float,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (float,TimeSeries)
	with (add not variant);
alter routine  "informix".minus (float,TimeSeries)
	with (add notemplatearg);

create function "informix".minus (TimeSeries,float)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (TimeSeries,float)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (TimeSeries,float)
	with (add not variant);
alter routine  "informix".minus (TimeSeries,float)
	with (add notemplatearg);

create function "informix".minus (int,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (int,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (int,TimeSeries)
	with (add not variant);
alter routine  "informix".minus (int,TimeSeries)
	with (add notemplatearg);

create function "informix".minus (TimeSeries,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (TimeSeries,int)
	with (add not variant);
alter routine  "informix".minus (TimeSeries,int)
	with (add notemplatearg);

create function "informix".minus (money,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (money,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (money,TimeSeries)
	with (add not variant);
alter routine  "informix".minus (money,TimeSeries)
	with (add notemplatearg);

create function "informix".minus (TimeSeries,money)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (TimeSeries,money)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (TimeSeries,money)
	with (add not variant);
alter routine  "informix".minus (TimeSeries,money)
	with (add notemplatearg);

create function "informix".minus (real,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (real,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (real,TimeSeries)
	with (add not variant);
alter routine  "informix".minus (real,TimeSeries)
	with (add notemplatearg);

create function "informix".minus (TimeSeries,real)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (TimeSeries,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (TimeSeries,real)
	with (add not variant);
alter routine  "informix".minus (TimeSeries,real)
	with (add notemplatearg);

create function "informix".minus (smallint,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (smallint,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (smallint,TimeSeries)
	with (add not variant);
alter routine  "informix".minus (smallint,TimeSeries)
	with (add notemplatearg);

create function "informix".minus (TimeSeries,smallint)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (TimeSeries,smallint)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (TimeSeries,smallint)
	with (add not variant);
alter routine  "informix".minus (TimeSeries,smallint)
	with (add notemplatearg);

create function "informix".minus (row,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (row,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (row,TimeSeries)
	with (add not variant);
alter routine  "informix".minus (row,TimeSeries)
	with (add notemplatearg);

create function "informix".minus (TimeSeries,row)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)" language c;
alter routine  "informix".minus (TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_minus)");
alter routine  "informix".minus (TimeSeries,row)
	with (add not variant);
alter routine  "informix".minus (TimeSeries,row)
	with (add notemplatearg);

create function "informix".times (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (TimeSeries,TimeSeries)
	with (add not variant);
alter routine  "informix".times (TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".times (decimal,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (decimal,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (decimal,TimeSeries)
	with (add not variant);
alter routine  "informix".times (decimal,TimeSeries)
	with (add notemplatearg);

create function "informix".times (TimeSeries,decimal)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (TimeSeries,decimal)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (TimeSeries,decimal)
	with (add not variant);
alter routine  "informix".times (TimeSeries,decimal)
	with (add notemplatearg);

create function "informix".times (float,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (float,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (float,TimeSeries)
	with (add not variant);
alter routine  "informix".times (float,TimeSeries)
	with (add notemplatearg);

create function "informix".times (TimeSeries,float)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (TimeSeries,float)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (TimeSeries,float)
	with (add not variant);
alter routine  "informix".times (TimeSeries,float)
	with (add notemplatearg);

create function "informix".times (int,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (int,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (int,TimeSeries)
	with (add not variant);
alter routine  "informix".times (int,TimeSeries)
	with (add notemplatearg);

create function "informix".times (TimeSeries,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (TimeSeries,int)
	with (add not variant);
alter routine  "informix".times (TimeSeries,int)
	with (add notemplatearg);

create function "informix".times (money,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (money,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (money,TimeSeries)
	with (add not variant);
alter routine  "informix".times (money,TimeSeries)
	with (add notemplatearg);

create function "informix".times (TimeSeries,money)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (TimeSeries,money)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (TimeSeries,money)
	with (add not variant);
alter routine  "informix".times (TimeSeries,money)
	with (add notemplatearg);

create function "informix".times (real,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (real,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (real,TimeSeries)
	with (add not variant);
alter routine  "informix".times (real,TimeSeries)
	with (add notemplatearg);

create function "informix".times (TimeSeries,real)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (TimeSeries,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (TimeSeries,real)
	with (add not variant);
alter routine  "informix".times (TimeSeries,real)
	with (add notemplatearg);

create function "informix".times (smallint,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (smallint,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (smallint,TimeSeries)
	with (add not variant);
alter routine  "informix".times (smallint,TimeSeries)
	with (add notemplatearg);

create function "informix".times (TimeSeries,smallint)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (TimeSeries,smallint)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (TimeSeries,smallint)
	with (add not variant);
alter routine  "informix".times (TimeSeries,smallint)
	with (add notemplatearg);

create function "informix".times (row,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (row,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (row,TimeSeries)
	with (add not variant);
alter routine  "informix".times (row,TimeSeries)
	with (add notemplatearg);

create function "informix".times (TimeSeries,row)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)" language c;
alter routine  "informix".times (TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_times)");
alter routine  "informix".times (TimeSeries,row)
	with (add not variant);
alter routine  "informix".times (TimeSeries,row)
	with (add notemplatearg);

create function "informix".mod (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (TimeSeries,TimeSeries)
	with (add not variant);
alter routine  "informix".mod (TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".mod (decimal,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (decimal,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (decimal,TimeSeries)
	with (add not variant);
alter routine  "informix".mod (decimal,TimeSeries)
	with (add notemplatearg);

create function "informix".mod (TimeSeries,decimal)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (TimeSeries,decimal)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (TimeSeries,decimal)
	with (add not variant);
alter routine  "informix".mod (TimeSeries,decimal)
	with (add notemplatearg);

create function "informix".mod (float,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (float,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (float,TimeSeries)
	with (add not variant);
alter routine  "informix".mod (float,TimeSeries)
	with (add notemplatearg);

create function "informix".mod (TimeSeries,float)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (TimeSeries,float)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (TimeSeries,float)
	with (add not variant);
alter routine  "informix".mod (TimeSeries,float)
	with (add notemplatearg);

create function "informix".mod (int,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (int,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (int,TimeSeries)
	with (add not variant);
alter routine  "informix".mod (int,TimeSeries)
	with (add notemplatearg);

create function "informix".mod (TimeSeries,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (TimeSeries,int)
	with (add not variant);
alter routine  "informix".mod (TimeSeries,int)
	with (add notemplatearg);

create function "informix".mod (money,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (money,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (money,TimeSeries)
	with (add not variant);
alter routine  "informix".mod (money,TimeSeries)
	with (add notemplatearg);

create function "informix".mod (TimeSeries,money)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (TimeSeries,money)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (TimeSeries,money)
	with (add not variant);
alter routine  "informix".mod (TimeSeries,money)
	with (add notemplatearg);

create function "informix".mod (real,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (real,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (real,TimeSeries)
	with (add not variant);
alter routine  "informix".mod (real,TimeSeries)
	with (add notemplatearg);

create function "informix".mod (TimeSeries,real)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (TimeSeries,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (TimeSeries,real)
	with (add not variant);
alter routine  "informix".mod (TimeSeries,real)
	with (add notemplatearg);

create function "informix".mod (smallint,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (smallint,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (smallint,TimeSeries)
	with (add not variant);
alter routine  "informix".mod (smallint,TimeSeries)
	with (add notemplatearg);

create function "informix".mod (TimeSeries,smallint)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (TimeSeries,smallint)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (TimeSeries,smallint)
	with (add not variant);
alter routine  "informix".mod (TimeSeries,smallint)
	with (add notemplatearg);

create function "informix".mod (row,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (row,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (row,TimeSeries)
	with (add not variant);
alter routine  "informix".mod (row,TimeSeries)
	with (add notemplatearg);

create function "informix".mod (TimeSeries,row)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)" language c;
alter routine  "informix".mod (TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_mod)");
alter routine  "informix".mod (TimeSeries,row)
	with (add not variant);
alter routine  "informix".mod (TimeSeries,row)
	with (add notemplatearg);

create function "informix".divide (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (TimeSeries,TimeSeries)
	with (add not variant);
alter routine  "informix".divide (TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".divide (decimal,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (decimal,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (decimal,TimeSeries)
	with (add not variant);
alter routine  "informix".divide (decimal,TimeSeries)
	with (add notemplatearg);

create function "informix".divide (TimeSeries,decimal)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (TimeSeries,decimal)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (TimeSeries,decimal)
	with (add not variant);
alter routine  "informix".divide (TimeSeries,decimal)
	with (add notemplatearg);

create function "informix".divide (float,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (float,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (float,TimeSeries)
	with (add not variant);
alter routine  "informix".divide (float,TimeSeries)
	with (add notemplatearg);

create function "informix".divide (TimeSeries,float)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (TimeSeries,float)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (TimeSeries,float)
	with (add not variant);
alter routine  "informix".divide (TimeSeries,float)
	with (add notemplatearg);

create function "informix".divide (int,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (int,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (int,TimeSeries)
	with (add not variant);
alter routine  "informix".divide (int,TimeSeries)
	with (add notemplatearg);

create function "informix".divide (TimeSeries,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (TimeSeries,int)
	with (add not variant);
alter routine  "informix".divide (TimeSeries,int)
	with (add notemplatearg);

create function "informix".divide (money,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (money,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (money,TimeSeries)
	with (add not variant);
alter routine  "informix".divide (money,TimeSeries)
	with (add notemplatearg);

create function "informix".divide (TimeSeries,money)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (TimeSeries,money)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (TimeSeries,money)
	with (add not variant);
alter routine  "informix".divide (TimeSeries,money)
	with (add notemplatearg);

create function "informix".divide (real,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (real,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (real,TimeSeries)
	with (add not variant);
alter routine  "informix".divide (real,TimeSeries)
	with (add notemplatearg);

create function "informix".divide (TimeSeries,real)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (TimeSeries,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (TimeSeries,real)
	with (add not variant);
alter routine  "informix".divide (TimeSeries,real)
	with (add notemplatearg);

create function "informix".divide (smallint,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (smallint,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (smallint,TimeSeries)
	with (add not variant);
alter routine  "informix".divide (smallint,TimeSeries)
	with (add notemplatearg);

create function "informix".divide (TimeSeries,smallint)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (TimeSeries,smallint)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (TimeSeries,smallint)
	with (add not variant);
alter routine  "informix".divide (TimeSeries,smallint)
	with (add notemplatearg);

create function "informix".divide (row,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (row,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (row,TimeSeries)
	with (add not variant);
alter routine  "informix".divide (row,TimeSeries)
	with (add notemplatearg);

create function "informix".divide (TimeSeries,row)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)" language c;
alter routine  "informix".divide (TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_divide)");
alter routine  "informix".divide (TimeSeries,row)
	with (add not variant);
alter routine  "informix".divide (TimeSeries,row)
	with (add notemplatearg);

create function "informix".pow (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (TimeSeries,TimeSeries)
	with (add not variant);
alter routine  "informix".pow (TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".pow (decimal,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (decimal,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (decimal,TimeSeries)
	with (add not variant);
alter routine  "informix".pow (decimal,TimeSeries)
	with (add notemplatearg);

create function "informix".pow (float,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (float,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (float,TimeSeries)
	with (add not variant);
alter routine  "informix".pow (float,TimeSeries)
	with (add notemplatearg);

create function "informix".pow (TimeSeries,float)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (TimeSeries,float)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (TimeSeries,float)
	with (add not variant);
alter routine  "informix".pow (TimeSeries,float)
	with (add notemplatearg);

create function "informix".pow (int,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (int,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (int,TimeSeries)
	with (add not variant);
alter routine  "informix".pow (int,TimeSeries)
	with (add notemplatearg);

create function "informix".pow (TimeSeries,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (TimeSeries,int)
	with (add not variant);
alter routine  "informix".pow (TimeSeries,int)
	with (add notemplatearg);

create function "informix".pow (money,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (money,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (money,TimeSeries)
	with (add not variant);
alter routine  "informix".pow (money,TimeSeries)
	with (add notemplatearg);

create function "informix".pow (TimeSeries,money)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (TimeSeries,money)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (TimeSeries,money)
	with (add not variant);
alter routine  "informix".pow (TimeSeries,money)
	with (add notemplatearg);

create function "informix".pow (real,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (real,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (real,TimeSeries)
	with (add not variant);
alter routine  "informix".pow (real,TimeSeries)
	with (add notemplatearg);

create function "informix".pow (TimeSeries,real)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (TimeSeries,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (TimeSeries,real)
	with (add not variant);
alter routine  "informix".pow (TimeSeries,real)
	with (add notemplatearg);

create function "informix".pow (smallint,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (smallint,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (smallint,TimeSeries)
	with (add not variant);
alter routine  "informix".pow (smallint,TimeSeries)
	with (add notemplatearg);

create function "informix".pow (TimeSeries,smallint)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (TimeSeries,smallint)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (TimeSeries,smallint)
	with (add not variant);
alter routine  "informix".pow (TimeSeries,smallint)
	with (add notemplatearg);

create function "informix".pow (row,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (row,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (row,TimeSeries)
	with (add not variant);
alter routine  "informix".pow (row,TimeSeries)
	with (add notemplatearg);

create function "informix".pow (TimeSeries,row)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)" language c;
alter routine  "informix".pow (TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_pow)");
alter routine  "informix".pow (TimeSeries,row)
	with (add not variant);
alter routine  "informix".pow (TimeSeries,row)
	with (add notemplatearg);

create function "informix".root (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (TimeSeries,TimeSeries)
	with (add not variant);
alter routine  "informix".root (TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".root (decimal,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (decimal,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (decimal,TimeSeries)
	with (add not variant);
alter routine  "informix".root (decimal,TimeSeries)
	with (add notemplatearg);

create function "informix".root (TimeSeries,decimal)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (TimeSeries,decimal)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (TimeSeries,decimal)
	with (add not variant);
alter routine  "informix".root (TimeSeries,decimal)
	with (add notemplatearg);

create function "informix".root (float,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (float,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (float,TimeSeries)
	with (add not variant);
alter routine  "informix".root (float,TimeSeries)
	with (add notemplatearg);

create function "informix".root (TimeSeries,float)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (TimeSeries,float)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (TimeSeries,float)
	with (add not variant);
alter routine  "informix".root (TimeSeries,float)
	with (add notemplatearg);

create function "informix".root (int,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (int,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (int,TimeSeries)
	with (add not variant);
alter routine  "informix".root (int,TimeSeries)
	with (add notemplatearg);

create function "informix".root (TimeSeries,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (TimeSeries,int)
	with (add not variant);
alter routine  "informix".root (TimeSeries,int)
	with (add notemplatearg);

create function "informix".root (money,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (money,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (money,TimeSeries)
	with (add not variant);
alter routine  "informix".root (money,TimeSeries)
	with (add notemplatearg);

create function "informix".root (TimeSeries,money)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (TimeSeries,money)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (TimeSeries,money)
	with (add not variant);
alter routine  "informix".root (TimeSeries,money)
	with (add notemplatearg);

create function "informix".root (real,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (real,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (real,TimeSeries)
	with (add not variant);
alter routine  "informix".root (real,TimeSeries)
	with (add notemplatearg);

create function "informix".root (TimeSeries,real)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (TimeSeries,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (TimeSeries,real)
	with (add not variant);
alter routine  "informix".root (TimeSeries,real)
	with (add notemplatearg);

create function "informix".root (smallint,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (smallint,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (smallint,TimeSeries)
	with (add not variant);
alter routine  "informix".root (smallint,TimeSeries)
	with (add notemplatearg);

create function "informix".root (TimeSeries,smallint)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (TimeSeries,smallint)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (TimeSeries,smallint)
	with (add not variant);
alter routine  "informix".root (TimeSeries,smallint)
	with (add notemplatearg);

create function "informix".root (row,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (row,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (row,TimeSeries)
	with (add not variant);
alter routine  "informix".root (row,TimeSeries)
	with (add notemplatearg);

create function "informix".root (TimeSeries,row)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)" language c;
alter routine  "informix".root (TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_root)");
alter routine  "informix".root (TimeSeries,row)
	with (add not variant);
alter routine  "informix".root (TimeSeries,row)
	with (add notemplatearg);

create function "informix".atan2 (TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (TimeSeries,TimeSeries)
	with (add not variant);
alter routine  "informix".atan2 (TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".atan2 (decimal,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (decimal,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (decimal,TimeSeries)
	with (add not variant);
alter routine  "informix".atan2 (decimal,TimeSeries)
	with (add notemplatearg);

create function "informix".atan2 (TimeSeries,decimal)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (TimeSeries,decimal)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (TimeSeries,decimal)
	with (add not variant);
alter routine  "informix".atan2 (TimeSeries,decimal)
	with (add notemplatearg);

create function "informix".atan2 (float,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (float,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (float,TimeSeries)
	with (add not variant);
alter routine  "informix".atan2 (float,TimeSeries)
	with (add notemplatearg);

create function "informix".atan2 (TimeSeries,float)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (TimeSeries,float)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (TimeSeries,float)
	with (add not variant);
alter routine  "informix".atan2 (TimeSeries,float)
	with (add notemplatearg);

create function "informix".atan2 (int,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (int,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (int,TimeSeries)
	with (add not variant);
alter routine  "informix".atan2 (int,TimeSeries)
	with (add notemplatearg);

create function "informix".atan2 (TimeSeries,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (TimeSeries,int)
	with (add not variant);
alter routine  "informix".atan2 (TimeSeries,int)
	with (add notemplatearg);

create function "informix".atan2 (money,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (money,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (money,TimeSeries)
	with (add not variant);
alter routine  "informix".atan2 (money,TimeSeries)
	with (add notemplatearg);

create function "informix".atan2 (real,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (real,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (real,TimeSeries)
	with (add not variant);
alter routine  "informix".atan2 (real,TimeSeries)
	with (add notemplatearg);

create function "informix".atan2 (TimeSeries,real)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (TimeSeries,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (TimeSeries,real)
	with (add not variant);
alter routine  "informix".atan2 (TimeSeries,real)
	with (add notemplatearg);

create function "informix".atan2 (smallint,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (smallint,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (smallint,TimeSeries)
	with (add not variant);
alter routine  "informix".atan2 (smallint,TimeSeries)
	with (add notemplatearg);

create function "informix".atan2 (TimeSeries,smallint)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (TimeSeries,smallint)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (TimeSeries,smallint)
	with (add not variant);
alter routine  "informix".atan2 (TimeSeries,smallint)
	with (add notemplatearg);

create function "informix".atan2 (row,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (row,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (row,TimeSeries)
	with (add not variant);
alter routine  "informix".atan2 (row,TimeSeries)
	with (add notemplatearg);

create function "informix".atan2 (TimeSeries,row)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)" language c;
alter routine  "informix".atan2 (TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_atan2)");
alter routine  "informix".atan2 (TimeSeries,row)
	with (add not variant);
alter routine  "informix".atan2 (TimeSeries,row)
	with (add notemplatearg);

create function "informix".negate (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_negate)" language c;
alter routine  "informix".negate (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_negate)");
alter routine  "informix".negate (TimeSeries)
	with (add not variant);
alter routine  "informix".negate (TimeSeries)
	with (add notemplatearg);

create function "informix".positive (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_positive)" language c;
alter routine  "informix".positive (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_positive)");
alter routine  "informix".positive (TimeSeries)
	with (add not variant);
alter routine  "informix".positive (TimeSeries)
	with (add notemplatearg);

create function "informix".abs (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_abs)" language c;
alter routine  "informix".abs (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_abs)");
alter routine  "informix".abs (TimeSeries)
	with (add not variant);
alter routine  "informix".abs (TimeSeries)
	with (add notemplatearg);

create function "informix".sqrt (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_sqrt)" language c;
alter routine  "informix".sqrt (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_sqrt)");
alter routine  "informix".sqrt (TimeSeries)
	with (add not variant);
alter routine  "informix".sqrt (TimeSeries)
	with (add notemplatearg);

create function "informix".exp (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_exp)" language c;
alter routine  "informix".exp (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_exp)");
alter routine  "informix".exp (TimeSeries)
	with (add not variant);
alter routine  "informix".exp (TimeSeries)
	with (add notemplatearg);

create function "informix".logn (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_logn)" language c;
alter routine  "informix".logn (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_logn)");
alter routine  "informix".logn (TimeSeries)
	with (add not variant);
alter routine  "informix".logn (TimeSeries)
	with (add notemplatearg);

create function "informix".log10 (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_log10)" language c;
alter routine  "informix".log10 (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_log10)");
alter routine  "informix".log10 (TimeSeries)
	with (add not variant);
alter routine  "informix".log10 (TimeSeries)
	with (add notemplatearg);

create function "informix".cos (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_cos)" language c;
alter routine  "informix".cos (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_cos)");
alter routine  "informix".cos (TimeSeries)
	with (add not variant);
alter routine  "informix".cos (TimeSeries)
	with (add notemplatearg);

create function "informix".sin (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_sin)" language c;
alter routine  "informix".sin (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_sin)");
alter routine  "informix".sin (TimeSeries)
	with (add not variant);
alter routine  "informix".sin (TimeSeries)
	with (add notemplatearg);

create function "informix".tan (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_tan)" language c;
alter routine  "informix".tan (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_tan)");
alter routine  "informix".tan (TimeSeries)
	with (add not variant);
alter routine  "informix".tan (TimeSeries)
	with (add notemplatearg);

create function "informix".asin (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_asin)" language c;
alter routine  "informix".asin (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_asin)");
alter routine  "informix".asin (TimeSeries)
	with (add not variant);
alter routine  "informix".asin (TimeSeries)
	with (add notemplatearg);

create function "informix".acos (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_acos)" language c;
alter routine  "informix".acos (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_acos)");
alter routine  "informix".acos (TimeSeries)
	with (add not variant);
alter routine  "informix".acos (TimeSeries)
	with (add notemplatearg);

create function "informix".atan (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_atan)" language c;
alter routine  "informix".atan (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_1op_atan)");
alter routine  "informix".atan (TimeSeries)
	with (add not variant);
alter routine  "informix".atan (TimeSeries)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,TimeSeries,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,TimeSeries)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,TimeSeries)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,decimal,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,decimal,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,decimal,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,decimal,TimeSeries)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,decimal,TimeSeries)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,TimeSeries,decimal)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,decimal)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,decimal)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,decimal)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,decimal)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,float,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,float,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,float,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,float,TimeSeries)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,float,TimeSeries)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,TimeSeries,float)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,float)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,float)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,float)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,float)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,int,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,int,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,int,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,int,TimeSeries)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,int,TimeSeries)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,TimeSeries,int)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,int)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,int)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,int)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,money,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,money,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,money,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,money,TimeSeries)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,money,TimeSeries)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,TimeSeries,money)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,money)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,money)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,money)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,money)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,real,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,real,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,real,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,real,TimeSeries)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,real,TimeSeries)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,TimeSeries,real)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,real)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,real)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,real)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,real)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,smallint,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,smallint,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,smallint,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,smallint,TimeSeries)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,smallint,TimeSeries)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,TimeSeries,smallint)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,smallint)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,smallint)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,smallint)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,smallint)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,int8,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,int8,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,int8,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,int8,TimeSeries)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,int8,TimeSeries)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,TimeSeries,int8)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,int8)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,int8)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,int8)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,int8)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,row,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,row,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,row,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,row,TimeSeries)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,row,TimeSeries)
	with (add notemplatearg);

create function "informix".applybinarytsop (lvarchar,TimeSeries,row)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)" language c;
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_binary_operation)");
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,row)
	with (add handlesnulls);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,row)
	with (add not variant);
alter routine  "informix".applybinarytsop (lvarchar,TimeSeries,row)
	with (add notemplatearg);

create function "informix".applyunarytsop (lvarchar,TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_unary_operation)" language c;
alter routine  "informix".applyunarytsop (lvarchar,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_do_named_unary_operation)");
alter routine  "informix".applyunarytsop (lvarchar,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".applyunarytsop (lvarchar,TimeSeries)
	with (add not variant);
alter routine  "informix".applyunarytsop (lvarchar,TimeSeries)
	with (add notemplatearg);

create function "informix".applyoptotsset (lvarchar,multiset)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_op_to_set)" language c;
alter routine  "informix".applyoptotsset (lvarchar,multiset)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_apply_op_to_set)");
alter routine  "informix".applyoptotsset (lvarchar,multiset)
	with (add handlesnulls);
alter routine  "informix".applyoptotsset (lvarchar,multiset)
	with (add not variant);
alter routine  "informix".applyoptotsset (lvarchar,multiset)
	with (add notemplatearg);

create function "informix".round (TimeSeries,int default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_round)" language c;
alter routine  "informix".round (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_round)");
alter routine  "informix".round (TimeSeries,int)
	with (add not variant);
alter routine  "informix".round (TimeSeries,int)
	with (add notemplatearg);

create function "informix".trunc (TimeSeries,int default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_trunc)" language c;
alter routine  "informix".trunc (TimeSeries,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_2op_trunc)");
alter routine  "informix".trunc (TimeSeries,int)
	with (add not variant);
alter routine  "informix".trunc (TimeSeries,int)
	with (add notemplatearg);

create function "informix".tssettracelevel (lvarchar)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_tracelevel_set)" language c;
alter routine  "informix".tssettracelevel (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_tracelevel_set)");

create function "informix".tssettracefile (lvarchar)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_tracefile_set)" language c;
alter routine  "informix".tssettracefile (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_tracefile_set)");

create function "informix".calstartdate (lvarchar)
returns datetime year to fraction(5)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_startdate_sql)" language c;
alter routine  "informix".calstartdate (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_startdate_sql)");
alter routine  "informix".calstartdate (lvarchar)
	with (add not variant);

create function "informix".calpattstartdate (lvarchar)
returns datetime year to fraction(5)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattstartdate_sql)" language c;
alter routine  "informix".calpattstartdate (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattstartdate_sql)");
alter routine  "informix".calpattstartdate (lvarchar)
	with (add not variant);

create function "informix".timeseriessdapi ()
returns datetime year to fraction(5)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_startdate_api)" language c;
alter routine  "informix".timeseriessdapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_startdate_api)");
alter routine  "informix".timeseriessdapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriessdapi ()
	with (add not variant);
alter routine  "informix".timeseriessdapi ()
	with (add internal);

create function "informix".timeseriespsdapi ()
returns datetime year to fraction(5)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattstartdate_api)" language c;
alter routine  "informix".timeseriespsdapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_pattstartdate_api)");
alter routine  "informix".timeseriespsdapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriespsdapi ()
	with (add not variant);
alter routine  "informix".timeseriespsdapi ()
	with (add internal);

create function "informix".getthreshold (TimeSeries)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_threshold_sql)" language c;
alter routine  "informix".getthreshold (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_threshold_sql)");
alter routine  "informix".getthreshold (TimeSeries)
	with (add not variant);

create function "informix".tsrunningvar (double precision,int)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_var_double_sql)" language c;
alter routine  "informix".tsrunningvar (double precision,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_var_double_sql)");
alter routine  "informix".tsrunningvar (double precision,int)
	with (add handlesnulls);

create function "informix".tsrunningvar (real,int)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_var_single_sql)" language c;
alter routine  "informix".tsrunningvar (real,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_var_single_sql)");
alter routine  "informix".tsrunningvar (real,int)
	with (add handlesnulls);

create function "informix".tsrunningmed (double precision,int)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_median_double_sql)" language c;
alter routine  "informix".tsrunningmed (double precision,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_median_double_sql)");
alter routine  "informix".tsrunningmed (double precision,int)
	with (add handlesnulls);

create function "informix".tsrunningmed (real,int)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_median_single_sql)" language c;
alter routine  "informix".tsrunningmed (real,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_median_single_sql)");
alter routine  "informix".tsrunningmed (real,int)
	with (add handlesnulls);

create function "informix".tsrunningcor (double precision,double precision,int)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_correlation_double_sql)" language c;
alter routine  "informix".tsrunningcor (double precision,double precision,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_correlation_double_sql)");
alter routine  "informix".tsrunningcor (double precision,double precision,int)
	with (add handlesnulls);

create function "informix".tsrunningcor (real,real,int)
returns double precision
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_correlation_single_sql)" language c;
alter routine  "informix".tsrunningcor (real,real,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_running_correlation_single_sql)");
alter routine  "informix".tsrunningcor (real,real,int)
	with (add handlesnulls);

create function "informix".timeseriesrelease ()
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(TSRelease)" language c;
alter routine  "informix".timeseriesrelease ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(TSRelease)");
alter routine  "informix".timeseriesrelease ()
	with (add handlesnulls);
alter routine  "informix".timeseriesrelease ()
	with (add not variant);

create function "informix".deltrim (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_del_trim_sql)" language c;
alter routine  "informix".deltrim (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_del_trim_sql)");
alter routine  "informix".deltrim (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add handlesnulls);
alter routine  "informix".deltrim (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".getlastnonnull (TimeSeries,datetime year to fraction(5),lvarchar default NULL,integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_last_non_null_sql)" language c;
alter routine  "informix".getlastnonnull (TimeSeries,datetime year to fraction(5),lvarchar,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_last_non_null_sql)");
alter routine  "informix".getlastnonnull (TimeSeries,datetime year to fraction(5),lvarchar,integer)
	with (add handlesnulls);
alter routine  "informix".getlastnonnull (TimeSeries,datetime year to fraction(5),lvarchar,integer)
	with (add not variant);

create function "informix".timeseriesgnnapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_non_null_api)" language c;
alter routine  "informix".timeseriesgnnapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_non_null_api)");
alter routine  "informix".timeseriesgnnapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgnnapi ()
	with (add not variant);
alter routine  "informix".timeseriesgnnapi ()
	with (add internal);

create function "informix".getnextnonnull (TimeSeries,datetime year to fraction(5),lvarchar default null,integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_next_non_null_sql)" language c;
alter routine  "informix".getnextnonnull (TimeSeries,datetime year to fraction(5),lvarchar,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_get_next_non_null_sql)");
alter routine  "informix".getnextnonnull (TimeSeries,datetime year to fraction(5),lvarchar,integer)
	with (add handlesnulls);
alter routine  "informix".getnextnonnull (TimeSeries,datetime year to fraction(5),lvarchar,integer)
	with (add not variant);

create function "informix".elemishidden (TimeSeries,datetime year to fraction(5))
returns boolean
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_is_hidden_sql)" language c;
alter routine  "informix".elemishidden (TimeSeries,datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_is_hidden_sql)");
alter routine  "informix".elemishidden (TimeSeries,datetime year to fraction(5))
	with (add not variant);

create function "informix".elemishidden (TimeSeries,integer)
returns boolean
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_nth_is_hidden_sql)" language c;
alter routine  "informix".elemishidden (TimeSeries,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_nth_is_hidden_sql)");
alter routine  "informix".elemishidden (TimeSeries,integer)
	with (add not variant);

create function "informix".timeseriesplusapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_timestamp_plus)" language c;
alter routine  "informix".timeseriesplusapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_timestamp_plus)");
alter routine  "informix".timeseriesplusapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesplusapi ()
	with (add not variant);
alter routine  "informix".timeseriesplusapi ()
	with (add internal);

create function "informix".timeseriesminapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_timestamp_minus)" language c;
alter routine  "informix".timeseriesminapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_timestamp_minus)");
alter routine  "informix".timeseriesminapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesminapi ()
	with (add not variant);
alter routine  "informix".timeseriesminapi ()
	with (add internal);

create function "informix".timeseriesdiffapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_timestamp_difference)" language c;
alter routine  "informix".timeseriesdiffapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_timestamp_difference)");
alter routine  "informix".timeseriesdiffapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesdiffapi ()
	with (add not variant);
alter routine  "informix".timeseriesdiffapi ()
	with (add internal);

create function "informix".timeseriesceapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_closest_elem_api)" language c;
alter routine  "informix".timeseriesceapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_closest_elem_api)");
alter routine  "informix".timeseriesceapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesceapi ()
	with (add not variant);
alter routine  "informix".timeseriesceapi ()
	with (add internal);

create function "informix".getclosestelem (TimeSeries,datetime year to fraction(5),lvarchar,lvarchar default null,integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_closest_row_sql)" language c;
alter routine  "informix".getclosestelem (TimeSeries,datetime year to fraction(5),lvarchar,lvarchar,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_closest_row_sql)");
alter routine  "informix".getclosestelem (TimeSeries,datetime year to fraction(5),lvarchar,lvarchar,integer)
	with (add handlesnulls);
alter routine  "informix".getclosestelem (TimeSeries,datetime year to fraction(5),lvarchar,lvarchar,integer)
	with (add not variant);

create function "informix".hiderange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_hide_range_sql)" language c;
alter routine  "informix".hiderange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_hide_range_sql)");
alter routine  "informix".hiderange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add handlesnulls);
alter routine  "informix".hiderange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".revealrange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_unhide_range_sql)" language c;
alter routine  "informix".revealrange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_unhide_range_sql)");
alter routine  "informix".revealrange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
	with (add handlesnulls);
alter routine  "informix".revealrange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
	with (add not variant);

create function "informix".findhidden (TimeSeries,datetime year to fraction(5) default null,datetime year to fraction(5) default null)
returns multiset
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_find_hidden_sql)" language c;
alter routine  "informix".findhidden (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_find_hidden_sql)");
alter routine  "informix".findhidden (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
	with (add handlesnulls);
alter routine  "informix".findhidden (TimeSeries,datetime year to fraction(5),datetime year to fraction(5))
	with (add not variant);

create function "informix".aggregaterange (lvarchar,TimeSeries,integer default 0,datetime year to fraction(5) default null,datetime year to fraction(5) default null)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_aggregate_by_range_sql)" language c;
alter routine  "informix".aggregaterange (lvarchar,TimeSeries,integer,datetime year to fraction(5),datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_aggregate_by_range_sql)");
alter routine  "informix".aggregaterange (lvarchar,TimeSeries,integer,datetime year to fraction(5),datetime year to fraction(5))
	with (add handlesnulls);
alter routine  "informix".aggregaterange (lvarchar,TimeSeries,integer,datetime year to fraction(5),datetime year to fraction(5))
	with (add not variant);

create function "informix".transpose (lvarchar,row,datetime year to fraction(5) default null,datetime year to fraction(5) default null,lvarchar default null,integer default 0)
returns row
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_transpose_query_sql)" language c;
alter routine  "informix".transpose (lvarchar,row,datetime year to fraction(5),datetime year to fraction(5),lvarchar,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_transpose_query_sql)");
alter routine  "informix".transpose (lvarchar,row,datetime year to fraction(5),datetime year to fraction(5),lvarchar,integer)
	with (add handlesnulls);
alter routine  "informix".transpose (lvarchar,row,datetime year to fraction(5),datetime year to fraction(5),lvarchar,integer)
	with (add not variant);
alter routine  "informix".transpose (lvarchar,row,datetime year to fraction(5),datetime year to fraction(5),lvarchar,integer)
	with (add iterator);

create function "informix".tsjavadelete (TimeSeries,datetime year to fraction(5))
returns integer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_delete_java)" language c;
alter routine  "informix".tsjavadelete (TimeSeries,datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_delete_java)");
alter routine  "informix".tsjavadelete (TimeSeries,datetime year to fraction(5))
	with (add not variant);

create function "informix".tsjavaupdate (TimeSeries,row)
returns integer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_update_java)" language c;
alter routine  "informix".tsjavaupdate (TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_update_java)");
alter routine  "informix".tsjavaupdate (TimeSeries,row)
	with (add not variant);

create function "informix".tsjavainsert (TimeSeries,row)
returns integer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_insert_java)" language c;
alter routine  "informix".tsjavainsert (TimeSeries,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_insert_java)");
alter routine  "informix".tsjavainsert (TimeSeries,row)
	with (add not variant);

create function "informix".elemisnull (TimeSeries,datetime year to fraction(5))
returns boolean
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_is_null_sql)" language c;
alter routine  "informix".elemisnull (TimeSeries,datetime year to fraction(5))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_is_null_sql)");
alter routine  "informix".elemisnull (TimeSeries,datetime year to fraction(5))
	with (add not variant);

create function "informix".elemisnull (TimeSeries,integer)
returns boolean
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_nth_is_null_sql)" language c;
alter routine  "informix".elemisnull (TimeSeries,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_nth_is_null_sql)");
alter routine  "informix".elemisnull (TimeSeries,integer)
	with (add not variant);

create function "informix".timeseriesamciapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_change_inst_id_api)" language c;
alter routine  "informix".timeseriesamciapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_change_inst_id_api)");
alter routine  "informix".timeseriesamciapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesamciapi ()
	with (add not variant);
alter routine  "informix".timeseriesamciapi ()
	with (add internal);

create function "informix".timeseriesamcynapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intern_get_col)" language c;
alter routine  "informix".timeseriesamcynapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_intern_get_col)");
alter routine  "informix".timeseriesamcynapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesamcynapi ()
	with (add not variant);
alter routine  "informix".timeseriesamcynapi ()
	with (add internal);

create function "informix".timeseriesameiapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_elem_init_api)" language c;
alter routine  "informix".timeseriesameiapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_elem_init_api)");
alter routine  "informix".timeseriesameiapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesameiapi ()
	with (add not variant);
alter routine  "informix".timeseriesameiapi ()
	with (add internal);

create function "informix".timeseriesammeapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_make_elem_api)" language c;
alter routine  "informix".timeseriesammeapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_make_elem_api)");
alter routine  "informix".timeseriesammeapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesammeapi ()
	with (add not variant);
alter routine  "informix".timeseriesammeapi ()
	with (add internal);

create function "informix".timeseriesamwapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_write_api)" language c;
alter routine  "informix".timeseriesamwapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_write_api)");
alter routine  "informix".timeseriesamwapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesamwapi ()
	with (add not variant);
alter routine  "informix".timeseriesamwapi ()
	with (add internal);

create function "informix".timeseriesamgedapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_get_elem_desc)" language c;
alter routine  "informix".timeseriesamgedapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_get_elem_desc)");
alter routine  "informix".timeseriesamgedapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesamgedapi ()
	with (add not variant);
alter routine  "informix".timeseriesamgedapi ()
	with (add internal);

create function "informix".timeseriesametrapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_elem_to_row_with_rdesc)" language c;
alter routine  "informix".timeseriesametrapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_elem_to_row_with_rdesc)");
alter routine  "informix".timeseriesametrapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesametrapi ()
	with (add not variant);
alter routine  "informix".timeseriesametrapi ()
	with (add internal);

create function "informix".timeseriesamoapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_open_api)" language c;
alter routine  "informix".timeseriesamoapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_open_api)");
alter routine  "informix".timeseriesamoapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesamoapi ()
	with (add not variant);
alter routine  "informix".timeseriesamoapi ()
	with (add internal);

create function "informix".timeseriesamcapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_close_api)" language c;
alter routine  "informix".timeseriesamcapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_am_close_api)");
alter routine  "informix".timeseriesamcapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesamcapi ()
	with (add not variant);
alter routine  "informix".timeseriesamcapi ()
	with (add internal);

create function "informix".timeseriesamfedapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_free_elem_all_api)" language c;
alter routine  "informix".timeseriesamfedapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_free_elem_all_api)");
alter routine  "informix".timeseriesamfedapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesamfedapi ()
	with (add not variant);
alter routine  "informix".timeseriesamfedapi ()
	with (add internal);

create function "informix".timeseriesgsapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_stamp_api)" language c;
alter routine  "informix".timeseriesgsapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_stamp_api)");
alter routine  "informix".timeseriesgsapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgsapi ()
	with (add not variant);
alter routine  "informix".timeseriesgsapi ()
	with (add internal);

create function "informix".timeseriescwtapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_with_tsdesc_api)" language c;
alter routine  "informix".timeseriescwtapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_with_tsdesc_api)");
alter routine  "informix".timeseriescwtapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriescwtapi ()
	with (add not variant);
alter routine  "informix".timeseriescwtapi ()
	with (add internal);

create function "informix".timeseriesvchapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(_ts_do_create_vt)" language c;
alter routine  "informix".timeseriesvchapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(_ts_do_create_vt)");
alter routine  "informix".timeseriesvchapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesvchapi ()
	with (add not variant);
alter routine  "informix".timeseriesvchapi ()
	with (add internal);

create function "informix".timeseriesgnhapi ()
returns pointer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_getnext_internal)" language c;
alter routine  "informix".timeseriesgnhapi ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_vtam_getnext_internal)");
alter routine  "informix".timeseriesgnhapi ()
	with (add handlesnulls);
alter routine  "informix".timeseriesgnhapi ()
	with (add not variant);
alter routine  "informix".timeseriesgnhapi ()
	with (add internal);

create function "informix".update (Calendar,Calendar)
returns Calendar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_update)" language c;
alter routine  "informix".update (Calendar,Calendar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_update)");

create function "informix".deepcopy (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_deep_copy)" language c;
alter routine  "informix".deepcopy (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_deep_copy)");

create function "informix".tsusingdeepcopy ()
returns boolean
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_using_deep_copy)" language c;
alter routine  "informix".tsusingdeepcopy ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_using_deep_copy)");

create function "informix".tsgetsubtype (lvarchar,lvarchar)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_tab_col_to_subtype)" language c;
alter routine  "informix".tsgetsubtype (lvarchar,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_tab_col_to_subtype)");

create function "informix".tsupgrade_401xc1_401xc4 (TimeSeries)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_fix_upgrade)" language c;
alter routine  "informix".tsupgrade_401xc1_401xc4 (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_fix_upgrade)");
alter routine  "informix".tsupgrade_401xc1_401xc4 (TimeSeries)
	with (add handlesnulls);
alter routine  "informix".tsupgrade_401xc1_401xc4 (TimeSeries)
	with (add not variant);

create function "informix".tstoxml (lvarchar,lvarchar,TimeSeries,integer default 0)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tstoxml)" language c;
alter routine  "informix".tstoxml (lvarchar,lvarchar,TimeSeries,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tstoxml)");
alter routine  "informix".tstoxml (lvarchar,lvarchar,TimeSeries,integer)
	with (add parallelizable);

create function "informix".tspartitiondescgetdbspace (tsPartitionDesc_t)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_partition_desc_get_dbspacename)" language c;
alter routine  "informix".tspartitiondescgetdbspace (tsPartitionDesc_t)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_partition_desc_get_dbspacename)");

create function "informix".tscontainerpoolroundrobin (lvarchar,lvarchar,lvarchar,integer,lvarchar default 'autopool')
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_autopool_round_robin)" language c;
alter routine  "informix".tscontainerpoolroundrobin (lvarchar,lvarchar,lvarchar,integer,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_autopool_round_robin)");

create function "informix".tsvariableget (lvarchar)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_get)" language c;
alter routine  "informix".tsvariableget (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_get)");
alter routine  "informix".tsvariableget (lvarchar)
	with (add handlesnulls);

create function "informix".tsvariableset (lvarchar,lvarchar)
returns boolean
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_set)" language c;
alter routine  "informix".tsvariableset (lvarchar,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_set)");
alter routine  "informix".tsvariableset (lvarchar,lvarchar)
	with (add handlesnulls);

create function "informix".tsvariableenv (lvarchar)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_env)" language c;
alter routine  "informix".tsvariableenv (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_env)");
alter routine  "informix".tsvariableenv (lvarchar)
	with (add handlesnulls);

create function "informix".tsvariableunset (lvarchar)
returns boolean
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_unset)" language c;
alter routine  "informix".tsvariableunset (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_unset)");
alter routine  "informix".tsvariableunset (lvarchar)
	with (add handlesnulls);

create function "informix".tsvariablesetvti (datetime year to fraction(5),lvarchar)
returns boolean
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_setvti)" language c;
alter routine  "informix".tsvariablesetvti (datetime year to fraction(5),lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_setvti)");
alter routine  "informix".tsvariablesetvti (datetime year to fraction(5),lvarchar)
	with (add handlesnulls);

create function "informix".tsvariableenvclear (lvarchar)
returns boolean
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_env_clear)" language c;
alter routine  "informix".tsvariableenvclear (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_env_clear)");
alter routine  "informix".tsvariableenvclear (lvarchar)
	with (add handlesnulls);

create function "informix".tsvariablesubstitute (lvarchar,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_fmt)" language c;
alter routine  "informix".tsvariablesubstitute (lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_var_fmt)");
alter routine  "informix".tsvariablesubstitute (lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar)
	with (add handlesnulls);

create function "informix".tsexpressionsql (lvarchar,datetime year to fraction(5) default NULL,datetime year to fraction(5) default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL,lvarchar default NULL)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_expression_sql)" language c;
alter routine  "informix".tsexpressionsql (lvarchar,datetime year to fraction(5),datetime year to fraction(5),lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_expression_sql)");
alter routine  "informix".tsexpressionsql (lvarchar,datetime year to fraction(5),datetime year to fraction(5),lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar)
	with (add handlesnulls);

create function "informix".tsbinload_init (varchar (128),varchar (128),int default 1,varchar (25),varchar (255),lvarchar)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_init)" language c;
alter routine  "informix".tsbinload_init (varchar (128),varchar (128),int,varchar (25),varchar (255),lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_init)");
alter routine  "informix".tsbinload_init (varchar (128),varchar (128),int,varchar (25),varchar (255),lvarchar)
	with (add handlesnulls);
alter routine  "informix".tsbinload_init (varchar (128),varchar (128),int,varchar (25),varchar (255),lvarchar)
	with (add not variant);
alter routine  "informix".tsbinload_init (varchar (128),varchar (128),int,varchar (25),varchar (255),lvarchar)
	with (add Stack=65535);

create function "informix".tsbinload_put (lvarchar,lvarchar)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_put)" language c;
alter routine  "informix".tsbinload_put (lvarchar,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_put)");
alter routine  "informix".tsbinload_put (lvarchar,lvarchar)
	with (add Stack=65535);

create function "informix".tsbinload_flush (lvarchar,int default NULL,int default 1)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_flush)" language c;
alter routine  "informix".tsbinload_flush (lvarchar,int,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_flush)");
alter routine  "informix".tsbinload_flush (lvarchar,int,int)
	with (add handlesnulls);

create function "informix".tsbinload_put (lvarchar,clob)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_put_clob)" language c;
alter routine  "informix".tsbinload_put (lvarchar,clob)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_put_clob)");
alter routine  "informix".tsbinload_put (lvarchar,clob)
	with (add Stack=65535);

create function "informix".tsbinload_status (lvarchar,int)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_gstatus)" language c;
alter routine  "informix".tsbinload_status (lvarchar,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_gstatus)");
alter routine  "informix".tsbinload_status (lvarchar,int)
	with (add handlesnulls);
alter routine  "informix".tsbinload_status (lvarchar,int)
	with (add Stack=65535);

create function "informix".tsbinload_sessionstatus (lvarchar,int)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_lstatus)" language c;
alter routine  "informix".tsbinload_sessionstatus (lvarchar,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_lstatus)");
alter routine  "informix".tsbinload_sessionstatus (lvarchar,int)
	with (add handlesnulls);
alter routine  "informix".tsbinload_sessionstatus (lvarchar,int)
	with (add Stack=65535);

create function "informix".tsbinload_setlogmode (lvarchar,int default 1,int default 1,varchar (255))
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_setloginfo)" language c;
alter routine  "informix".tsbinload_setlogmode (lvarchar,int,int,varchar (255))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_setloginfo)");
alter routine  "informix".tsbinload_setlogmode (lvarchar,int,int,varchar (255))
	with (add handlesnulls);

create function "informix".tsbinload_getlogmessage (lvarchar)
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_getlogmessage)" language c;
alter routine  "informix".tsbinload_getlogmessage (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_getlogmessage)");

create function "informix".tsbinload_release ()
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(TSBLRelease)" language c;
alter routine  "informix".tsbinload_release ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(TSBLRelease)");
alter routine  "informix".tsbinload_release ()
	with (add handlesnulls);
alter routine  "informix".tsbinload_release ()
	with (add not variant);

create function "informix".tsbinload_sessionclose (lvarchar)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_lrelease)" language c;
alter routine  "informix".tsbinload_sessionclose (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_lrelease)");

create function "informix".tsbinload_init (varchar (128),varchar (128))
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_init_variant1)" language c;
alter routine  "informix".tsbinload_init (varchar (128),varchar (128))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_init_variant1)");
alter routine  "informix".tsbinload_init (varchar (128),varchar (128))
	with (add handlesnulls);
alter routine  "informix".tsbinload_init (varchar (128),varchar (128))
	with (add Stack=65535);

create function "informix".tsbinload_init (varchar (128),varchar (128),varchar (25))
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_init_variant2)" language c;
alter routine  "informix".tsbinload_init (varchar (128),varchar (128),varchar (25))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_init_variant2)");
alter routine  "informix".tsbinload_init (varchar (128),varchar (128),varchar (25))
	with (add handlesnulls);
alter routine  "informix".tsbinload_init (varchar (128),varchar (128),varchar (25))
	with (add Stack=65535);

create function "informix".tsbinload_init (varchar (128),varchar (128),varchar (25),varchar (255))
returns lvarchar
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_init_variant3)" language c;
alter routine  "informix".tsbinload_init (varchar (128),varchar (128),varchar (25),varchar (255))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_init_variant3)");
alter routine  "informix".tsbinload_init (varchar (128),varchar (128),varchar (25),varchar (255))
	with (add handlesnulls);
alter routine  "informix".tsbinload_init (varchar (128),varchar (128),varchar (25),varchar (255))
	with (add Stack=65535);

create function "informix".tsbinload_setlogmode (lvarchar,int)
returns int
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_setloginfo_variant1)" language c;
alter routine  "informix".tsbinload_setlogmode (lvarchar,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_setloginfo_variant1)");

create function "informix".tsrollup_tracing (lvarchar,integer,lvarchar)
returns integer
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tsrollup_tracing)" language c;
alter routine  "informix".tsrollup_tracing (lvarchar,integer,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tsrollup_tracing)");
alter routine  "informix".tsrollup_tracing (lvarchar,integer,lvarchar)
	with (add parallelizable);
alter routine  "informix".tsrollup_tracing (lvarchar,integer,lvarchar)
	with (add handlesnulls);
alter routine  "informix".tsrollup_tracing (lvarchar,integer,lvarchar)
	with (add Stack=65536);

create function "informix".tsbinload_getkeycontainer (lvarchar,lvarchar)
returns varchar (128)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_getkeycontainer)" language c;
alter routine  "informix".tsbinload_getkeycontainer (lvarchar,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_getkeycontainer)");
alter routine  "informix".tsbinload_getkeycontainer (lvarchar,lvarchar)
	with (add parallelizable);

create function "informix".delrange (TimeSeries,datetime year to fraction(5) default null,datetime year to fraction(5) default null,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_del_range_sql)" language c;
alter routine  "informix".delrange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_del_range_sql)");
alter routine  "informix".delrange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add handlesnulls);
alter routine  "informix".delrange (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".nullcleanup (TimeSeries,datetime year to fraction(5) default null,datetime year to fraction(5) default null,integer default 0)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_null_scan_sql)" language c;
alter routine  "informix".nullcleanup (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_null_scan_sql)");
alter routine  "informix".nullcleanup (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add handlesnulls);
alter routine  "informix".nullcleanup (TimeSeries,datetime year to fraction(5),datetime year to fraction(5),integer)
	with (add not variant);

create function "informix".partitionexport (tsPartitionDesc_t)
returns impexp
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_partition_export)" language c;
alter routine  "informix".partitionexport (tsPartitionDesc_t)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_partition_export)");

create function "informix".partitionimport (impexp)
returns tsPartitionDesc_t
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_partition_import)" language c;
alter routine  "informix".partitionimport (impexp)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_partition_import)");

create function "informix".statetolist (TimeSeriesAggState)
returns list
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_state_to_list)" language c;
alter routine  "informix".statetolist (TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_state_to_list)");
alter routine  "informix".statetolist (TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_init (TimeSeries)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_init)" language c;
alter routine  "informix".ts_agg_init (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_init)");
alter routine  "informix".ts_agg_init (TimeSeries)
	with (add handlesnulls);
alter routine  "informix".ts_agg_init (TimeSeries)
	with (add not variant);

create function "informix".ts_agg_iter (TimeSeriesAggState,TimeSeries)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_iter)" language c;
alter routine  "informix".ts_agg_iter (TimeSeriesAggState,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_iter)");
alter routine  "informix".ts_agg_iter (TimeSeriesAggState,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".ts_agg_iter (TimeSeriesAggState,TimeSeries)
	with (add not variant);

create function "informix".ts_agg_combine (TimeSeriesAggState,TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)" language c;
alter routine  "informix".ts_agg_combine (TimeSeriesAggState,TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)");
alter routine  "informix".ts_agg_combine (TimeSeriesAggState,TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_combine (TimeSeriesAggState,TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_final (TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)" language c;
alter routine  "informix".ts_agg_final (TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)");
alter routine  "informix".ts_agg_final (TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_final (TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_colnum_init (TimeSeries,integer)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_colnum_init)" language c;
alter routine  "informix".ts_agg_colnum_init (TimeSeries,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_colnum_init)");
alter routine  "informix".ts_agg_colnum_init (TimeSeries,integer)
	with (add handlesnulls);
alter routine  "informix".ts_agg_colnum_init (TimeSeries,integer)
	with (add not variant);

create function "informix".ts_agg_colnum_iter (TimeSeriesAggState,TimeSeries)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_iter)" language c;
alter routine  "informix".ts_agg_colnum_iter (TimeSeriesAggState,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_iter)");
alter routine  "informix".ts_agg_colnum_iter (TimeSeriesAggState,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".ts_agg_colnum_iter (TimeSeriesAggState,TimeSeries)
	with (add not variant);

create function "informix".ts_agg_colnum_comb (TimeSeriesAggState,TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)" language c;
alter routine  "informix".ts_agg_colnum_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)");
alter routine  "informix".ts_agg_colnum_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_colnum_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_colnum_fin (TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)" language c;
alter routine  "informix".ts_agg_colnum_fin (TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)");
alter routine  "informix".ts_agg_colnum_fin (TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_colnum_fin (TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_colnam_init (TimeSeries,lvarchar)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_colname_init)" language c;
alter routine  "informix".ts_agg_colnam_init (TimeSeries,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_colname_init)");
alter routine  "informix".ts_agg_colnam_init (TimeSeries,lvarchar)
	with (add handlesnulls);
alter routine  "informix".ts_agg_colnam_init (TimeSeries,lvarchar)
	with (add not variant);

create function "informix".ts_agg_colnam_iter (TimeSeriesAggState,TimeSeries)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_iter)" language c;
alter routine  "informix".ts_agg_colnam_iter (TimeSeriesAggState,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_iter)");
alter routine  "informix".ts_agg_colnam_iter (TimeSeriesAggState,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".ts_agg_colnam_iter (TimeSeriesAggState,TimeSeries)
	with (add not variant);

create function "informix".ts_agg_colnam_comb (TimeSeriesAggState,TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)" language c;
alter routine  "informix".ts_agg_colnam_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)");
alter routine  "informix".ts_agg_colnam_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_colnam_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_colnam_fin (TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)" language c;
alter routine  "informix".ts_agg_colnam_fin (TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)");
alter routine  "informix".ts_agg_colnam_fin (TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_colnam_fin (TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_row_init (row)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_init)" language c;
alter routine  "informix".ts_agg_row_init (row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_init)");
alter routine  "informix".ts_agg_row_init (row)
	with (add handlesnulls);
alter routine  "informix".ts_agg_row_init (row)
	with (add not variant);

create function "informix".ts_agg_row_iter (TimeSeriesAggState,row)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_iter)" language c;
alter routine  "informix".ts_agg_row_iter (TimeSeriesAggState,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_iter)");
alter routine  "informix".ts_agg_row_iter (TimeSeriesAggState,row)
	with (add handlesnulls);
alter routine  "informix".ts_agg_row_iter (TimeSeriesAggState,row)
	with (add not variant);

create function "informix".ts_agg_row_comb (TimeSeriesAggState,TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)" language c;
alter routine  "informix".ts_agg_row_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)");
alter routine  "informix".ts_agg_row_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_row_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_row_fin (TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)" language c;
alter routine  "informix".ts_agg_row_fin (TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)");
alter routine  "informix".ts_agg_row_fin (TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_row_fin (TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_rownum_init (row,integer)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_colnum_init)" language c;
alter routine  "informix".ts_agg_rownum_init (row,integer)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_colnum_init)");
alter routine  "informix".ts_agg_rownum_init (row,integer)
	with (add handlesnulls);
alter routine  "informix".ts_agg_rownum_init (row,integer)
	with (add not variant);

create function "informix".ts_agg_rownum_iter (TimeSeriesAggState,row)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_iter)" language c;
alter routine  "informix".ts_agg_rownum_iter (TimeSeriesAggState,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_iter)");
alter routine  "informix".ts_agg_rownum_iter (TimeSeriesAggState,row)
	with (add handlesnulls);
alter routine  "informix".ts_agg_rownum_iter (TimeSeriesAggState,row)
	with (add not variant);

create function "informix".ts_agg_rownum_comb (TimeSeriesAggState,TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)" language c;
alter routine  "informix".ts_agg_rownum_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)");
alter routine  "informix".ts_agg_rownum_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_rownum_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_rownum_fin (TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)" language c;
alter routine  "informix".ts_agg_rownum_fin (TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)");
alter routine  "informix".ts_agg_rownum_fin (TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_rownum_fin (TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_rownam_init (row,lvarchar)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_colname_init)" language c;
alter routine  "informix".ts_agg_rownam_init (row,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_colname_init)");
alter routine  "informix".ts_agg_rownam_init (row,lvarchar)
	with (add handlesnulls);
alter routine  "informix".ts_agg_rownam_init (row,lvarchar)
	with (add not variant);

create function "informix".ts_agg_rownam_iter (TimeSeriesAggState,row)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_iter)" language c;
alter routine  "informix".ts_agg_rownam_iter (TimeSeriesAggState,row)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_row_iter)");
alter routine  "informix".ts_agg_rownam_iter (TimeSeriesAggState,row)
	with (add handlesnulls);
alter routine  "informix".ts_agg_rownam_iter (TimeSeriesAggState,row)
	with (add not variant);

create function "informix".ts_agg_rownam_comb (TimeSeriesAggState,TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)" language c;
alter routine  "informix".ts_agg_rownam_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_combine)");
alter routine  "informix".ts_agg_rownam_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_rownam_comb (TimeSeriesAggState,TimeSeriesAggState)
	with (add not variant);

create function "informix".ts_agg_rownam_fin (TimeSeriesAggState)
returns TimeSeriesAggState
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)" language c;
alter routine  "informix".ts_agg_rownam_fin (TimeSeriesAggState)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_agg_final)");
alter routine  "informix".ts_agg_rownam_fin (TimeSeriesAggState)
	with (add handlesnulls);
alter routine  "informix".ts_agg_rownam_fin (TimeSeriesAggState)
	with (add not variant);

create function "informix".tsrollup_init (TimeSeries,lvarchar)
returns TSRollup_t
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tsrollup_init)" language c;
alter routine  "informix".tsrollup_init (TimeSeries,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tsrollup_init)");
alter routine  "informix".tsrollup_init (TimeSeries,lvarchar)
	with (add parallelizable);
alter routine  "informix".tsrollup_init (TimeSeries,lvarchar)
	with (add handlesnulls);
alter routine  "informix".tsrollup_init (TimeSeries,lvarchar)
	with (add Stack=65536);

create function "informix".tsrollup_iter (TSRollup_t,TimeSeries)
returns TSRollup_t
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tsrollup_iter)" language c;
alter routine  "informix".tsrollup_iter (TSRollup_t,TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tsrollup_iter)");
alter routine  "informix".tsrollup_iter (TSRollup_t,TimeSeries)
	with (add parallelizable);
alter routine  "informix".tsrollup_iter (TSRollup_t,TimeSeries)
	with (add handlesnulls);
alter routine  "informix".tsrollup_iter (TSRollup_t,TimeSeries)
	with (add Stack=65536);

create function "informix".tsrollup_combine (TSRollup_t,TSRollup_t)
returns TSRollup_t
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tsrollup_combine)" language c;
alter routine  "informix".tsrollup_combine (TSRollup_t,TSRollup_t)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tsrollup_combine)");
alter routine  "informix".tsrollup_combine (TSRollup_t,TSRollup_t)
	with (add parallelizable);
alter routine  "informix".tsrollup_combine (TSRollup_t,TSRollup_t)
	with (add handlesnulls);
alter routine  "informix".tsrollup_combine (TSRollup_t,TSRollup_t)
	with (add Stack=65536);

create function "informix".tsrollup_final (TSRollup_t)
returns TimeSeries
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tsrollup_final)" language c;
alter routine  "informix".tsrollup_final (TSRollup_t)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(tsrollup_final)");
alter routine  "informix".tsrollup_final (TSRollup_t)
	with (add parallelizable);
alter routine  "informix".tsrollup_final (TSRollup_t)
	with (add handlesnulls);
alter routine  "informix".tsrollup_final (TSRollup_t)
	with (add Stack=65536);

create function "informix".se_testsbspace(varchar(255)) returns lvarchar
   with (variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_TestSbspace)'
   language c;

create function "informix".se_metadatain (lvarchar) returns SE_Metadata
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataFromText)'
  language c;

create function "informix".se_metadataout (SE_Metadata) returns lvarchar
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataToText)'
  language c;

create function "informix".se_metadatasend (SE_Metadata) returns sendrecv
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataToText)'
  language c;

create function "informix".se_metadatarecv (sendrecv) returns SE_Metadata
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataFromText)'
  language c;

create function "informix".se_metadataimpt (impexp) returns SE_Metadata
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataFromText)'
  language c;

create function "informix".se_metadataexpt (SE_Metadata) returns impexp
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataToText)'
  language c;

create function "informix".se_metadataimpb (impexpbin) returns SE_Metadata
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataFromText)'
  language c;

create function "informix".se_metadataexpb (SE_Metadata) returns impexpbin
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataToText)'
  language c;

create function "informix".lohandles(SE_Metadata) returns lolist
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataLOhandles)'
  language c;

create function "informix".se_metadatadump(int) returns lvarchar
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataDump)'
  language c;

create function "informix".deepcopy(ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_Curve) returns ST_Curve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_MultiCurve) returns ST_MultiCurve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_Surface) returns ST_Surface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_MultiSurface) returns ST_MultiSurface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_Point) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_MultiPoint) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_LineString) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_MultiLineString) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_Polygon) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_MultiPolygon) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".deepcopy(ST_GeomCollection) returns ST_GeomCollection
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDeepCopy)'
   language c;

create function "informix".assign(SE_Metadata) returns SE_Metadata
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataAssign)'
  language c;

create function "informix".se_metadataprep() returns SE_Metadata
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataPrep)'
  language c;

create function "informix".se_mifunc_check(lvarchar)
  returns integer
  external name 
  '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MIfunc_Check)'
  language c;

create function "informix".st_geomin(lvarchar) returns ST_Geometry
    with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomIn)'
   language c;

create function "informix".st_geomout(ST_Geometry) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_geomsend(ST_Geometry) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_geomrecv(sendrecv) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomRecv)'
   language c;

create function "informix".st_geomimpt(impexp) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomIn)'
   language c;

create function "informix".st_geomexpt(ST_Geometry) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_geomimpb(impexpbin) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomRecv)'
   language c;

create function "informix".st_geomexpb(ST_Geometry) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_Geometry) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".se_geomfromsde(lvarchar,lvarchar,integer) returns ST_Geometry
   with (not variant, parallelizable, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_GeomFromSde)'
   language c;

create function "informix".se_geomfromshape(lvarchar,integer) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_GeomFromShape)'
   language c;

create function "informix".st_geomfromtext(lvarchar,int) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomFromText)'
   language c;

create function "informix".st_geomfromwkb(lvarchar,integer) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomFromWKB)'
   language c;

create function "informix".se_shapetosql(lvarchar) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_ShapeToSQL)'
   language c;

create function "informix".st_wkttosql(lvarchar) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_WKTToSQL)'
   language c;

create function "informix".st_wkbtosql(lvarchar) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_WKBToSQL)'
   language c;

create function "informix".st_pointin(lvarchar) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointIn)'
   language c;

create function "informix".st_pointout(ST_Point) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_pointsend(ST_Point) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_pointrecv(sendrecv) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointRecv)'
   language c;

create function "informix".st_pointimpt(impexp) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointIn)'
   language c;

create function "informix".st_pointexpt(ST_Point) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_pointimpb(impexpbin) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointRecv)'
   language c;

create function "informix".st_pointexpb(ST_Point) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_Point) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_Point) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".st_point(float,float,integer) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointFromValues)'
   language c;

create function "informix".se_pointfromsde(lvarchar,lvarchar,integer) returns ST_Point
   with (not variant, parallelizable, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_PointFromSde)'
   language c;

create function "informix".se_pointfromshape(lvarchar,integer) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_PointFromShape)'
   language c;

create function "informix".st_pointfromtext(lvarchar,integer) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointFromText)'
   language c;

create function "informix".st_pointfromwkb(lvarchar,integer) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointFromWKB)'
   language c;

create function "informix".se_m(ST_Point) returns float
   with (not variant, parallelizable, percall_cost=100)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_M)'
   language c;

create function "informix".st_x(ST_Point) returns float
   with (not variant, parallelizable, percall_cost=100)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_X)'
   language c;

create function "informix".st_y(ST_Point) returns float
   with (not variant, parallelizable, percall_cost=100)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Y)'
   language c;

create function "informix".se_z(ST_Point) returns float
   with (not variant, parallelizable, percall_cost=100)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Z)'
   language c;

create function "informix".st_polyin(lvarchar) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyIn)'
   language c;

create function "informix".st_polyout(ST_Polygon) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_polysend(ST_Polygon) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_polyrecv(sendrecv) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyRecv)'
   language c;

create function "informix".st_polyimpt(impexp) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyIn)'
   language c;

create function "informix".st_polyexpt(ST_Polygon) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_polyimpb(impexpbin) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyRecv)'
   language c;

create function "informix".st_polyexpb(ST_Polygon) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_Polygon) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_Polygon) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".se_polyfromsde(lvarchar,lvarchar,integer) returns ST_Polygon
   with (not variant, parallelizable, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_PolyFromSde)'
   language c;

create function "informix".se_polyfromshape(lvarchar,integer) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_PolyFromShape)'
   language c;

create function "informix".st_polyfromtext(lvarchar,integer) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyFromText)'
   language c;

create function "informix".st_polyfromwkb(lvarchar,integer) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyFromWKB)'
   language c;

create function "informix".st_polygon(ST_LineString) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyFromLineString)'
   language c;

create function "informix".st_exteriorring(ST_Polygon) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_ExteriorRing)'
   language c;

create function "informix".st_interiorringn(ST_Polygon,integer) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_InteriorRingN)'
   language c;

create function "informix".st_numinteriorring(ST_Polygon) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_NumInteriorRing)'
   language c;

create function "informix".st_linein(lvarchar) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LineIn)'
   language c;

create function "informix".st_lineout(ST_LineString) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_linesend(ST_LineString) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_linerecv(sendrecv) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LineRecv)'
   language c;

create function "informix".st_lineimpt(impexp) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LineIn)'
   language c;

create function "informix".st_lineexpt(ST_LineString) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_lineimpb(impexpbin) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LineRecv)'
   language c;

create function "informix".st_lineexpb(ST_LineString) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_LineString) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_LineString) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".se_linefromsde(lvarchar,lvarchar,integer) returns ST_LineString
   with (not variant, parallelizable, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_LineFromSde)'
   language c;

create function "informix".se_linefromshape(lvarchar,integer) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_LineFromShape)'
   language c;

create function "informix".st_linefromtext(lvarchar,integer) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LineFromText)'
   language c;

create function "informix".st_linefromwkb(lvarchar,integer) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LineFromWKB)'
   language c;

create function "informix".st_length(ST_Curve) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LengthCurve)'
   language c;

create function "informix".st_pointn(ST_LineString,integer) returns ST_Point
   with (not variant, parallelizable, percall_cost=50)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointN)'
   language c;

create function "informix".se_midpoint(ST_LineString) returns ST_Point
   with (not variant, parallelizable, percall_cost=50)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Midpoint)'
   language c;

create function "informix".st_mlinein(lvarchar) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MLineIn)'
   language c;

create function "informix".st_mlineout(ST_MultiLineString) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_mlinesend(ST_MultiLineString) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_mlinerecv(sendrecv) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MLineRecv)'
   language c;

create function "informix".st_mlineimpt(impexp) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MLineIn)'
   language c;

create function "informix".st_mlineexpt(ST_MultiLineString) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_mlineimpb(impexpbin) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MLineRecv)'
   language c;

create function "informix".st_mlineexpb(ST_MultiLineString) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_MultiLineString) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_MultiLineString) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".se_mlinefromsde(lvarchar,lvarchar,integer) returns ST_MultiLineString
   with (not variant, parallelizable, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MLineFromSde)'
   language c;

create function "informix".se_mlinefromshape(lvarchar,integer) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MLineFromShape)'
   language c;

create function "informix".st_mlinefromtext(lvarchar,integer) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MLineFromText)'
   language c;

create function "informix".st_mlinefromwkb(lvarchar,integer) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MLineFromWKB)'
   language c;

create function "informix".st_length(ST_MultiCurve) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LengthMultiCurve)'
   language c;

create function "informix".st_mpointin(lvarchar) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPointIn)'
   language c;

create function "informix".st_mpointout(ST_MultiPoint) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_mpointsend(ST_MultiPoint) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_mpointrecv(sendrecv) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPointRecv)'
   language c;

create function "informix".st_mpointimpt(impexp) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPointIn)'
   language c;

create function "informix".st_mpointexpt(ST_MultiPoint) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_mpointimpb(impexpbin) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPointRecv)'
   language c;

create function "informix".st_mpointexpb(ST_MultiPoint) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_MultiPoint) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_MultiPoint) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".se_mpointfromsde(lvarchar,lvarchar,integer) returns ST_MultiPoint
   with (not variant, parallelizable, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MPointFromSde)'
   language c;

create function "informix".se_mpointfromshape(lvarchar,integer) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MPointFromShape)'
   language c;

create function "informix".st_mpointfromtext(lvarchar,integer) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPointFromText)'
   language c;

create function "informix".st_mpointfromwkb(lvarchar,integer) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPointFromWKB)'
   language c;

create function "informix".st_mpolyin(lvarchar) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPolyIn)'
   language c;

create function "informix".st_mpolyout(ST_MultiPolygon) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_mpolysend(ST_MultiPolygon) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_mpolyrecv(sendrecv) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPolyRecv)'
   language c;

create function "informix".st_mpolyimpt(impexp) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPolyIn)'
   language c;

create function "informix".st_mpolyexpt(ST_MultiPolygon) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_mpolyimpb(impexpbin) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPolyRecv)'
   language c;

create function "informix".st_mpolyexpb(ST_MultiPolygon) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_MultiPolygon) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_MultiPolygon) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".se_mpolyfromsde(lvarchar,lvarchar,integer) returns ST_MultiPolygon
   with (not variant, parallelizable, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MPolyFromSde)'
   language c;

create function "informix".se_mpolyfromshape(lvarchar,integer) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MPolyFromShape)'
   language c;

create function "informix".st_mpolyfromtext(lvarchar,integer) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPolyFromText)'
   language c;

create function "informix".st_mpolyfromwkb(lvarchar,integer) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPolyFromWKB)'
   language c;

create function "informix".st_surfacein(lvarchar) returns ST_Surface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_SurfaceIn)'
   language c;

create function "informix".st_surfaceout(ST_Surface) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_surfacesend(ST_Surface) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_surfacerecv(sendrecv) returns ST_Surface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_SurfaceRecv)'
   language c;

create function "informix".st_surfaceimpt(impexp) returns ST_Surface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_SurfaceIn)'
   language c;

create function "informix".st_surfaceexpt(ST_Surface) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_surfaceimpb(impexpbin) returns ST_Surface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_SurfaceRecv)'
   language c;

create function "informix".st_surfaceexpb(ST_Surface) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_Surface) returns ST_Surface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_Surface) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".st_area(ST_Surface) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_AreaSurface)'
   language c;

create function "informix".st_centroid(ST_Surface) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_CentroidSurface)'
   language c;

create function "informix".st_perimeter(ST_Surface) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PerimeterSurface)'
   language c;

create function "informix".st_pointonsurface(ST_Surface) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointOnSurface)'
   language c;

create function "informix".st_msurfacein(lvarchar) returns ST_MultiSurface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MSurfaceIn)'
   language c;

create function "informix".st_msurfaceout(ST_MultiSurface) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_msurfacesend(ST_MultiSurface) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_msurfacerecv(sendrecv) returns ST_MultiSurface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MSurfaceRecv)'
   language c;

create function "informix".st_msurfaceimpt(impexp) returns ST_MultiSurface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MSurfaceIn)'
   language c;

create function "informix".st_msurfaceexpt(ST_MultiSurface) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_msurfaceimpb(impexpbin) returns ST_MultiSurface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MSurfaceRecv)'
   language c;

create function "informix".st_msurfaceexpb(ST_MultiSurface) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_MultiSurface) returns ST_MultiSurface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_MultiSurface) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".st_area(ST_MultiSurface) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_AreaMultiSurface)'
   language c;

create function "informix".st_centroid(ST_MultiSurface) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_CentroidMultiSurface)'
   language c;

create function "informix".st_perimeter(ST_MultiSurface) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PerimeterMultiSurface)'
   language c;

create function "informix".st_pointonsurface(ST_MultiSurface) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointOnMultiSurface)'
   language c;

create function "informix".st_curvein(lvarchar) returns ST_Curve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_CurveIn)'
   language c;

create function "informix".st_curveout(ST_Curve) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_curvesend(ST_Curve) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_curverecv(sendrecv) returns ST_Curve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_CurveRecv)'
   language c;

create function "informix".st_curveimpt(impexp) returns ST_Curve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_CurveIn)'
   language c;

create function "informix".st_curveexpt(ST_Curve) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_curveimpb(impexpbin) returns ST_Curve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_CurveRecv)'
   language c;

create function "informix".st_curveexpb(ST_Curve) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_Curve) returns ST_Curve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_Curve) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".st_endpoint(ST_Curve) returns ST_Point
   with (not variant, parallelizable, percall_cost=100)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_EndPoint)'
   language c;

create function "informix".st_isclosed(ST_Curve) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_IsClosedCurve)'
   language c;

create function "informix".st_isring(ST_Curve) returns boolean
   with (not variant, parallelizable, percall_cost=200)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_IsRing)'
   language c;

create function "informix".st_startpoint(ST_Curve) returns ST_Point
   with (not variant, parallelizable, percall_cost=50)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_StartPoint)'
   language c;

create function "informix".st_mcurvein(lvarchar) returns ST_MultiCurve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MCurveIn)'
   language c;

create function "informix".st_mcurveout(ST_MultiCurve) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_mcurvesend(ST_MultiCurve) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_mcurverecv(sendrecv) returns ST_MultiCurve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MCurveRecv)'
   language c;

create function "informix".st_mcurveimpt(impexp) returns ST_MultiCurve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MCurveIn)'
   language c;

create function "informix".st_mcurveexpt(ST_MultiCurve) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_mcurveimpb(impexpbin) returns ST_MultiCurve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MCurveRecv)'
   language c;

create function "informix".st_mcurveexpb(ST_MultiCurve) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_MultiCurve) returns ST_MultiCurve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_MultiCurve) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".st_isclosed(ST_MultiCurve) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_IsClosedMultiCurve)'
   language c;

create function "informix".st_geomcollin(lvarchar) returns ST_GeomCollection
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomCollIn)'
   language c;

create function "informix".st_geomcollout(ST_GeomCollection) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryOut)'
   language c;

create function "informix".st_geomcollsend(ST_GeomCollection) returns sendrecv
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".st_geomcollrecv(sendrecv) returns ST_GeomCollection
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomCollRecv)'
   language c;

create function "informix".st_geomcollimpt(impexp) returns ST_GeomCollection
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomCollIn)'
   language c;

create function "informix".st_geomcollexpt(ST_GeomCollection) returns impexp
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryExport)'
   language c;

create function "informix".st_geomcollimpb(impexpbin) returns ST_GeomCollection
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomCollRecv)'
   language c;

create function "informix".st_geomcollexpb(ST_GeomCollection) returns impexpbin
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometrySend)'
   language c;

create function "informix".assign(ST_GeomCollection) returns ST_GeomCollection
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryAssign)'
   language c;

create function "informix".lohandles(ST_GeomCollection) returns lolist
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryLOhandles)'
   language c;

create function "informix".st_numgeometries(ST_GeomCollection) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_NumGeometries)'
   language c;

create function "informix".st_geometryn(ST_GeomCollection,integer) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeometryN)'
   language c;

create function "informix".compare(ST_Geometry,ST_Geometry) returns int
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryCompare)'
   language c;

create function "informix".notequal(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryNotEqual)'
   language c;

create function "informix".se_anno_text(ST_Geometry) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Anno_Text)'
   language c;

create function "informix".se_area(ST_Geometry) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Area)'
   language c;

create function "informix".st_asbinary(ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_AsBinary)'
   language c;

create function "informix".st_astext(ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_AsText)'
   language c;

create function "informix".se_asshape(ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_AsShape)'
   language c;

create function "informix".se_assde(ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_AsSde)'
   language c;

create function "informix".st_boundary(ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Boundary)'
   language c;

create function "informix".st_buffer(ST_Geometry,float) returns ST_Geometry
   with (not variant, parallelizable, percall_cost=8000)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Buffer)'
   language c;

create function "informix".st_convexhull(ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable, percall_cost=1000)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_ConvexHull)'
   language c;

create function "informix".st_coorddim(ST_Geometry) returns int
   with (not variant, parallelizable, percall_cost=10)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_CoordDim)'
   language c;

create function "informix".st_difference(ST_Geometry,ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable, percall_cost=8000)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Difference)'
   language c;

create function "informix".st_dimension(ST_Geometry) returns int
   with (not variant, parallelizable, percall_cost=10)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Dimension)'
   language c;

create function "informix".st_disjoint(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable, percall_cost=1000)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Disjoint)'
   language c;
alter routine  "informix".st_disjoint(ST_Geometry,ST_Geometry)
  with (drop percall_cost);
alter routine  "informix".st_disjoint(ST_Geometry,ST_Geometry)
  with (add costfunc = ST_DisjointCost);
alter routine  "informix".st_disjoint(ST_Geometry,ST_Geometry)
  with (add selfunc = ST_DisjointSelectivity);

create function "informix".st_distance(ST_Geometry,ST_Geometry) returns float
   with (not variant, parallelizable, percall_cost=300)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Distance)'
   language c;

create function "informix".st_envelope(ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable, percall_cost=50)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Envelope)'
   language c;

create function "informix".se_generalize(ST_Geometry,float) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Generalize)'
   language c;

create function "informix".st_geometrytype(ST_Geometry) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeometryType)'
   language c;

create function "informix".st_intersection(ST_Geometry,ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable, percall_cost=8000)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Intersection)'
   language c;

create function "informix".se_is3d(ST_Geometry) returns boolean
   with (not variant, parallelizable, percall_cost=10)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Is3D)'
   language c;

create function "informix".st_isempty(ST_Geometry) returns boolean
   with (not variant, parallelizable, percall_cost=10)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_IsEmpty)'
   language c;

create function "informix".se_ismeasured(ST_Geometry) returns boolean
   with (not variant, parallelizable, percall_cost=10)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_IsMeasured)'
   language c;

create function "informix".st_issimple(ST_Geometry) returns boolean
   with (not variant, parallelizable, percall_cost=10)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_IsSimple)'
   language c;

create function "informix".st_isvalid(ST_Geometry) returns boolean
   with (not variant, parallelizable, percall_cost=10)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_IsValid)'
   language c;

create function "informix".se_length(ST_Geometry) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Length)'
   language c;

create function "informix".se_locatealong(ST_Geometry,float) returns ST_Geometry
   with (not variant, parallelizable, percall_cost=5000)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_LocateAlong)'
   language c;

create function "informix".se_locatebetween(ST_Geometry,float,float) returns ST_Geometry
   with (not variant, parallelizable, percall_cost=500)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_LocateBetween)'
   language c;

create function "informix".se_mmax(ST_Geometry) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Mmax)'
   language c;

create function "informix".se_mmin(ST_Geometry) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Mmin)'
   language c;

create function "informix".st_numpoints(ST_Geometry) returns int
   with (not variant, parallelizable, percall_cost=10)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_NumPoints)'
   language c;

create function "informix".st_relate(ST_Geometry,ST_Geometry,lvarchar) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Relate)'
   language c;

create function "informix".se_sdeentity(ST_Geometry) returns int
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_SdeEntity)'
   language c;

create function "informix".se_spatialkey(ST_Geometry) returns int8
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_SpatialKey)'
   language c;

create function "informix".st_srid(ST_Geometry) returns int
   with (not variant, parallelizable, percall_cost=10)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_SRID)'
   language c;

create function "informix".se_srid_authority(integer) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_SRID_Authority)'
   language c;

create function "informix".st_symdifference(ST_Geometry,ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_SymDifference)'
   language c;

create function "informix".st_union(ST_Geometry,ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Union)'
   language c;

create function "informix".st_transform(ST_Geometry,int) returns ST_Geometry
   with (not variant, parallelizable, stack=90000)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Transform)'
   language c;

create function "informix".se_xmax(ST_Geometry) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Xmax)'
   language c;

create function "informix".se_xmin(ST_Geometry) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Xmin)'
   language c;

create function "informix".se_ymax(ST_Geometry) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Ymax)'
   language c;

create function "informix".se_ymin(ST_Geometry) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Ymin)'
   language c;

create function "informix".se_zmax(ST_Geometry) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Zmax)'
   language c;

create function "informix".se_zmin(ST_Geometry) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Zmin)'
   language c;

create function "informix".st_overlaps(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Overlaps)'
   language c;
alter routine  "informix".st_overlaps(ST_Geometry,ST_Geometry)
  with (drop percall_cost);
alter routine  "informix".st_overlaps(ST_Geometry,ST_Geometry)
  with (add costfunc = ST_OverlapsCost);
alter routine  "informix".st_overlaps(ST_Geometry,ST_Geometry)
  with (add selfunc = ST_OverlapsSelectivity);

create function "informix".st_equals(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Equals)'
   language c;
alter routine  "informix".st_equals(ST_Geometry,ST_Geometry)
  with (drop percall_cost);
alter routine  "informix".st_equals(ST_Geometry,ST_Geometry)
  with (add costfunc = ST_EqualsCost);
alter routine  "informix".st_equals(ST_Geometry,ST_Geometry)
  with (add selfunc = ST_EqualsSelectivity);

create function "informix".st_contains(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable, commutator = ST_Within)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Contains)'
   language c;
alter routine  "informix".st_contains(ST_Geometry,ST_Geometry)
  with (drop percall_cost);
alter routine  "informix".st_contains(ST_Geometry,ST_Geometry)
  with (add costfunc = ST_ContainsCost);
alter routine  "informix".st_contains(ST_Geometry,ST_Geometry)
  with (add selfunc = ST_ContainsSelectivity);

create function "informix".st_within(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable, commutator = ST_Contains)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Within)'
   language c;
alter routine  "informix".st_within(ST_Geometry,ST_Geometry)
  with (drop percall_cost);
alter routine  "informix".st_within(ST_Geometry,ST_Geometry)
  with (add costfunc = ST_WithinCost);
alter routine  "informix".st_within(ST_Geometry,ST_Geometry)
  with (add selfunc = ST_WithinSelectivity);

create function "informix".se_envelopesintersect(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EnvelopesIntersect)'
   language c;
alter routine  "informix".se_envelopesintersect(ST_Geometry,ST_Geometry)
  with (drop percall_cost);
alter routine  "informix".se_envelopesintersect(ST_Geometry,ST_Geometry)
  with (add costfunc = SE_EnvelopesIntersectCost);
alter routine  "informix".se_envelopesintersect(ST_Geometry,ST_Geometry)
  with (add selfunc = SE_EnvelopesIntersectSelectivity);

create function "informix".st_touches(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable, percall_cost=5000)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Touches)'
   language c;
alter routine  "informix".st_touches(ST_Geometry,ST_Geometry)
  with (drop percall_cost);
alter routine  "informix".st_touches(ST_Geometry,ST_Geometry)
  with (add costfunc = ST_TouchesCost);
alter routine  "informix".st_touches(ST_Geometry,ST_Geometry)
  with (add selfunc = ST_TouchesSelectivity);

create function "informix".st_crosses(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable, percall_cost=1000)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Crosses)'
   language c;
alter routine  "informix".st_crosses(ST_Geometry,ST_Geometry)
  with (drop percall_cost);
alter routine  "informix".st_crosses(ST_Geometry,ST_Geometry)
  with (add costfunc = ST_CrossesCost);
alter routine  "informix".st_crosses(ST_Geometry,ST_Geometry)
  with (add selfunc = ST_CrossesSelectivity);

create function "informix".st_intersects(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_Intersects)'
   language c;
alter routine  "informix".st_intersects(ST_Geometry,ST_Geometry)
  with (drop percall_cost);
alter routine  "informix".st_intersects(ST_Geometry,ST_Geometry)
  with (add costfunc = ST_IntersectsCost);
alter routine  "informix".st_intersects(ST_Geometry,ST_Geometry)
  with (add selfunc = ST_IntersectsSelectivity);

create function "informix".st_orderingequals(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_OrderingEquals)'
   language c;

create function "informix".se_nearest(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_NearestStratFunc)'
   language c;

create function "informix".se_nearest(ST_Geometry,ST_Geometry,int) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Nearest)'
   language c;

create function "informix".se_nearestbbox(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_NearestStratFunc)'
   language c;

create function "informix".se_nearestbbox(ST_Geometry,ST_Geometry,int) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_NearestBBox)'
   language c;

create function "informix".equal(ST_Geometry,ST_Geometry) returns boolean
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryEqual)'
   language c;
alter routine  "informix".equal(ST_Geometry,ST_Geometry)
  with (drop percall_cost);
alter routine  "informix".equal(ST_Geometry,ST_Geometry)
  with (add costfunc = SE_EqualCost);
alter routine  "informix".equal(ST_Geometry,ST_Geometry)
  with (add selfunc = SE_EqualSelectivity);

create function "informix".rtunion(ST_Geometry,ST_Geometry,ST_Geometry) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_Curve,ST_Curve,ST_Curve) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_GeomCollection,ST_GeomCollection,ST_GeomCollection) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_LineString,ST_LineString,ST_LineString) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_MultiCurve,ST_MultiCurve,ST_MultiCurve) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_MultiLineString,ST_MultiLineString,ST_MultiLineString) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_MultiPoint,ST_MultiPoint,ST_MultiPoint) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_MultiPolygon,ST_MultiPolygon,ST_MultiPolygon) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_MultiSurface,ST_MultiSurface,ST_MultiSurface) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_Point,ST_Point,ST_Point) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_Polygon,ST_Polygon,ST_Polygon) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtunion(ST_Surface,ST_Surface,ST_Surface) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeUnion)'
   language c;

create function "informix".rtsize(ST_Geometry,float) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeSize)'
   language c;

create function "informix".rtinter(ST_Geometry,ST_Geometry,ST_Geometry) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeInter)'
   language c;

create function "informix".rtsfcbits(ST_Geometry,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeSFCbits)'
   language c;

create function "informix".rtobjlength(ST_Geometry,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeObjLength)'
   language c;

create function "informix".rtsfcvalue(ST_Geometry,integer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeSFCvalue)'
   language c;

create function "informix".rtsetunion(ST_Geometry,integer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeSetUnion)'
   language c;

create function "informix".rtreeinfo(ST_Geometry,pointer,pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(RtreeInfo)'
   language c;

create function "informix".se_release() returns lvarchar
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Release)'
   language c;

create function "informix".se_initsrid(integer) returns boolean
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_InitSRID)'
   language c;

create function "informix".se_trace(lvarchar,integer) returns lvarchar
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Trace)'
   language c;

create function "informix".se_refcount(ST_Geometry) returns integer
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Refcount)'
   language c;

create function "informix".se_sbspace(ST_Geometry) returns lvarchar
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Sbspace)'
   language c;

create function "informix".se_createsrid(float,float,float,float,varchar(64)) returns integer
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_CreateSrid)'
   language c;

create function "informix".se_createsrtext(int) returns lvarchar
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_CreateSrtext)'
   language c;

create function "informix".se_udtmigrate(pointer) returns pointer
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_UdtMigrate)'
   language c;

create function "informix".se_inrowsize(ST_Geometry) returns integer
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_InRowSize)'
   language c;

create function "informix".se_outofrowsize(ST_Geometry) returns integer
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_OutOfRowSize)'
   language c;

create function "informix".se_totalsize(ST_Geometry) returns integer
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_TotalSize)'
   language c;

create function "informix".se_instr (lvarchar,char) returns int
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Instr)'
  language c;

create function "informix".se_stringcat (lvarchar,lvarchar) returns lvarchar
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StringCat)'
  language c;

create function "informix".se_tochar (float) returns lvarchar
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_ToChar)'
  language c;

create function "informix".se_tonumber (lvarchar) returns float
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_ToNumber)' 
  language c;

create function "informix".se_rtrim (lvarchar,lvarchar) returns lvarchar
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Rtrim)'
  language c;

create function "informix".se_ltrim (lvarchar,lvarchar) returns lvarchar
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Ltrim)'
  language c;

create function "informix".se_lineage_delete (lvarchar,int) returns lvarchar
  with (not variant, handlesnulls)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Lineage_Delete)'
  language c;

create function "informix".se_lineage_insert (lvarchar,int,char) returns lvarchar
  with (not variant, handlesnulls)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Lineage_Insert)'
  language c;

create function "informix".se_lineage_update (lvarchar,int,char) returns lvarchar
  with (not variant, handlesnulls)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Lineage_Update)'
  language c;

create function "informix".se_lineage_exists (lvarchar,int) returns boolean
  with (not variant, handlesnulls)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Lineage_Exists)'
  language c;

create function "informix".se_dissolve_init(ST_Geometry) returns pointer
  with (not variant, parallelizable, handlesnulls)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Dissolve_Init)'
  language c;

create function "informix".se_dissolve_iter(pointer,St_Geometry) returns pointer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Dissolve_Iter)'
  language c;

create function "informix".se_dissolve_combine(pointer,pointer) returns pointer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Dissolve_Combine)'
  language c;

create function "informix".se_dissolve_final(pointer) returns ST_Geometry
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_Dissolve_Final)'
  language c;

create function "informix".se_askml(ST_Geometry) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_AsKML)'
   language c;

create function "informix".st_askml(ST_Geometry) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_AsKML)'
   language c;

create function "informix".st_askml(ST_Geometry,lvarchar) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_AsKMLattr)'
   language c;

create function "informix".se_envelopeaskml(ST_Geometry) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EnvelopeAsKML)'
   language c;

create function "informix".st_geomfromkml(lvarchar) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomFromKML)'
   language c;

create function "informix".st_geomfromkml(lvarchar, integer) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomFromKMLsrid)'
   language c;

create function "informix".st_pointfromkml(lvarchar) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointFromKML)'
   language c;

create function "informix".st_pointfromkml(lvarchar, integer) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointFromKMLsrid)'
   language c;

create function "informix".st_linefromkml(lvarchar) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LineFromKML)'
   language c;

create function "informix".st_linefromkml(lvarchar, integer) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LineFromKMLsrid)'
   language c;

create function "informix".st_polyfromkml(lvarchar) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyFromKML)'
   language c;

create function "informix".st_polyfromkml(lvarchar, integer) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyFromKMLsrid)'
   language c;

create function "informix".st_mpointfromkml(lvarchar) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPointFromKML)'
   language c;

create function "informix".st_mpointfromkml(lvarchar, integer) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPointFromKMLsrid)'
   language c;

create function "informix".st_mlinefromkml(lvarchar) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MLineFromKML)'
   language c;

create function "informix".st_mlinefromkml(lvarchar, integer) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MLineFromKMLsrid)'
   language c;

create function "informix".st_mpolyfromkml(lvarchar) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPolyFromKML)'
   language c;

create function "informix".st_mpolyfromkml(lvarchar, integer) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPolyFromKMLsrid)'
   language c;

create function "informix".se_envelopefromkml(lvarchar) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EnvelopeFromKML)'
   language c;

create function "informix".se_envelopefromkml(lvarchar, integer) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EnvelopeFromKMLsrid)'
   language c;

create function "informix".wfsdesckmltype(ST_Point)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdesckmlPoint)' language c;

create function "informix".wfsdesckmltype(ST_LineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdesckmlLine)' language c;

create function "informix".wfsdesckmltype(ST_Polygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdesckmlPoly)' language c;

create function "informix".wfsdesckmltype(ST_MultiPoint)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdesckmlMPoint)' language c;

create function "informix".wfsdesckmltype(ST_MultiLineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdesckmlMLine)' language c;

create function "informix".wfsdesckmltype(ST_MultiPolygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdesckmlMPoly)' language c;

create function "informix".wfsreadkmltype(ST_Point)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadkmlPoint)' language c;

create function "informix".wfsreadkmltype(ST_LineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadkmlLine)' language c;

create function "informix".wfsreadkmltype(ST_Polygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadkmlPoly)' language c;

create function "informix".wfsreadkmltype(ST_MultiPoint)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadkmlMPoint)' language c;

create function "informix".wfsreadkmltype(ST_MultiLineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadkmlMLine)' language c;

create function "informix".wfsreadkmltype(ST_MultiPolygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadkmlMPoly)' language c;

create function "informix".wfswritekmltype(ST_Point)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritekmlPoint)' language c;

create function "informix".wfswritekmltype(ST_LineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritekmlLine)' language c;

create function "informix".wfswritekmltype(ST_Polygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritekmlPoly)' language c;

create function "informix".wfswritekmltype(ST_MultiPoint)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritekmlMPoint)' language c;

create function "informix".wfswritekmltype(ST_MultiLineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritekmlMLine)' language c;

create function "informix".wfswritekmltype(ST_MultiPolygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritekmlMPoly)' language c;

create function "informix".se_asgml(ST_Geometry) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_AsGML)'
   language c;

create function "informix".st_asgml(ST_Geometry) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_AsGML)'
   language c;

create function "informix".st_asgml(ST_Geometry, integer) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_AsGML2)'
   language c;

create function "informix".se_envelopeasgml(ST_Geometry) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EnvelopeAsGML)'
   language c;

create function "informix".se_envelopeasgml(ST_Geometry, integer) returns lvarchar
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EnvelopeAsGML2)'
   language c;

create function "informix".st_geomfromgml(lvarchar) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomFromGML)'
   language c;

create function "informix".st_geomfromgml(lvarchar, integer) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_GeomFromGMLsrid)'
   language c;

create function "informix".st_pointfromgml(lvarchar) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointFromGML)'
   language c;

create function "informix".st_pointfromgml(lvarchar, integer) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PointFromGMLsrid)'
   language c;

create function "informix".st_linefromgml(lvarchar) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LineFromGML)'
   language c;

create function "informix".st_linefromgml(lvarchar, integer) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_LineFromGMLsrid)'
   language c;

create function "informix".st_polyfromgml(lvarchar) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyFromGML)'
   language c;

create function "informix".st_polyfromgml(lvarchar, integer) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_PolyFromGMLsrid)'
   language c;

create function "informix".st_mpointfromgml(lvarchar) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPointFromGML)'
   language c;

create function "informix".st_mpointfromgml(lvarchar, integer) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPointFromGMLsrid)'
   language c;

create function "informix".st_mlinefromgml(lvarchar) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MLineFromGML)'
   language c;

create function "informix".st_mlinefromgml(lvarchar, integer) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MLineFromGMLsrid)'
   language c;

create function "informix".st_mpolyfromgml(lvarchar) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPolyFromGML)'
   language c;

create function "informix".st_mpolyfromgml(lvarchar, integer) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_MPolyFromGMLsrid)'
   language c;

create function "informix".se_envelopefromgml(lvarchar) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EnvelopeFromGML)'
   language c;

create function "informix".se_envelopefromgml(lvarchar, integer) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EnvelopeFromGMLsrid)'
   language c;

create function "informix".wfsdescschematype(ST_Point)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescschemaPoint)' language c;

create function "informix".wfsdescschematype(ST_LineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescschemaLine)' language c;

create function "informix".wfsdescschematype(ST_Polygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescschemaPolygon)' language c;

create function "informix".wfsdescschematype(ST_MultiPoint)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescschemaMPoint)' language c;

create function "informix".wfsdescschematype(ST_MultiLineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescschemaMLine)' language c;

create function "informix".wfsdescschematype(ST_MultiPolygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescschemaMPolygon)' language c;

create function "informix".wfsdescgml2type(ST_Point)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml2Point)' language c;

create function "informix".wfsdescgml2type(ST_LineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml2Line)' language c;

create function "informix".wfsdescgml2type(ST_Polygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml2Poly)' language c;

create function "informix".wfsdescgml2type(ST_MultiPoint)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml2MPoint)' language c;

create function "informix".wfsdescgml2type(ST_MultiLineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml2MLine)' language c;

create function "informix".wfsdescgml2type(ST_MultiPolygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml2MPoly)' language c;

create function "informix".wfsdescgml3type(ST_Point)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml3Point)' language c;

create function "informix".wfsdescgml3type(ST_LineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml3Line)' language c;

create function "informix".wfsdescgml3type(ST_Polygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml3Poly)' language c;

create function "informix".wfsdescgml3type(ST_MultiPoint)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml3MPoint)' language c;

create function "informix".wfsdescgml3type(ST_MultiLineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml3MLine)' language c;

create function "informix".wfsdescgml3type(ST_MultiPolygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsdescgml3MPoly)' language c;

create function "informix".wfsreadgml2type(ST_Point)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml2Point)' language c;

create function "informix".wfsreadgml2type(ST_LineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml2Line)' language c;

create function "informix".wfsreadgml2type(ST_Polygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml2Poly)' language c;

create function "informix".wfsreadgml2type(ST_MultiPoint)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml2MPoint)' language c;

create function "informix".wfsreadgml2type(ST_MultiLineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml2MLine)' language c;

create function "informix".wfsreadgml2type(ST_MultiPolygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml2MPoly)' language c;

create function "informix".wfsreadgml3type(ST_Point)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml3Point)' language c;

create function "informix".wfsreadgml3type(ST_LineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml3Line)' language c;

create function "informix".wfsreadgml3type(ST_Polygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml3Poly)' language c;

create function "informix".wfsreadgml3type(ST_MultiPoint)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml3MPoint)' language c;

create function "informix".wfsreadgml3type(ST_MultiLineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml3MLine)' language c;

create function "informix".wfsreadgml3type(ST_MultiPolygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfsreadgml3MPoly)' language c;

create function "informix".wfswritegml2type(ST_Point)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml2Point)' language c;

create function "informix".wfswritegml2type(ST_LineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml2Line)' language c;

create function "informix".wfswritegml2type(ST_Polygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml2Poly)' language c;

create function "informix".wfswritegml2type(ST_MultiPoint)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml2MPoint)' language c;

create function "informix".wfswritegml2type(ST_MultiLineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml2MLine)' language c;

create function "informix".wfswritegml2type(ST_MultiPolygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml2MPoly)' language c;

create function "informix".wfswritegml3type(ST_Point)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml3Point)' language c;

create function "informix".wfswritegml3type(ST_LineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml3Line)' language c;

create function "informix".wfswritegml3type(ST_Polygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml3Poly)' language c;

create function "informix".wfswritegml3type(ST_MultiPoint)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml3MPoint)' language c;

create function "informix".wfswritegml3type(ST_MultiLineString)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml3MLine)' language c;

create function "informix".wfswritegml3type(ST_MultiPolygon)
returns lvarchar
external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(wfswritegml3MPoly)' language c;

create function "informix".se_vertexupdate(ST_Geometry,ST_Point,ST_Point) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_VertexUpdate)'
   language c;

create function "informix".se_vertexappend(ST_LineString,ST_Point) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_VertexAppend)'
   language c;

create function "informix".se_vertexdelete(ST_Geometry,ST_Point) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_VertexDelete)'
   language c;

create function "informix".se_perpendicularpoint(ST_Linestring,ST_Point) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_PerpendicularPoint)'
   language c;

create function "informix".se_perpendicularpoint(ST_MultiLinestring,ST_Point) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_PerpendicularPoint)'
   language c;

create function "informix".statcollect(ST_Geometry,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_Curve,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_GeomCollection,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_LineString,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_MultiCurve,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_MultiLineString,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_MultiPoint,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_MultiPolygon,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_MultiSurface,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_Point,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_Polygon,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statcollect(ST_Surface,float,float) returns stat
   with (not variant, handlesnulls)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatCollect)'
   language c;

create function "informix".statprint(ST_Geometry,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_Curve,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_GeomCollection,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_LineString,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_MultiCurve,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_MultiLineString,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_MultiPoint,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_MultiPolygon,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_MultiSurface,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_Point,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_Polygon,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".statprint(ST_Surface,stat) returns lvarchar
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_StatPrint)'
   language c;

create function "informix".st_statdump(lvarchar,lvarchar,lvarchar) returns lvarchar
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_StatDump)'
   language c;

create function "informix".tempassign(ST_Geometry) returns ST_Geometry
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_Curve) returns ST_Curve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_MultiCurve) returns ST_MultiCurve
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_Surface) returns ST_Surface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_MultiSurface) returns ST_MultiSurface
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_Point) returns ST_Point
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_MultiPoint) returns ST_MultiPoint
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_LineString) returns ST_LineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_MultiLineString) returns ST_MultiLineString
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_Polygon) returns ST_Polygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_MultiPolygon) returns ST_MultiPolygon
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".tempassign(ST_GeomCollection) returns ST_GeomCollection
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryTempAssign)'
   language c;

create function "informix".st_overlapscost(pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_OverlapsCost)'
   language c;

create function "informix".se_equalcost(pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EqualCost)'
   language c;

create function "informix".st_containscost(pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_ContainsCost)'
   language c;

create function "informix".st_withincost(pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_WithinCost)'
   language c;

create function "informix".se_envelopesintersectcost(pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EnvelopesIntersectCost)'
   language c;

create function "informix".st_intersectscost(pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_IntersectsCost)'
   language c;

create function "informix".st_touchescost(pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_TouchesCost)'
   language c;

create function "informix".st_crossescost(pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_CrossesCost)'
   language c;

create function "informix".st_equalscost(pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_EqualsCost)'
   language c;

create function "informix".st_disjointcost(pointer,pointer) returns integer
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_DisjointCost)'
   language c;

create function "informix".st_costtest(lvarchar,lvarchar,lvarchar,ST_Geometry) returns integer
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_CostTest)'
   language c;

create function "informix".st_overlapsselectivity(pointer,pointer) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_OverlapsSelectivity)'
   language c;

create function "informix".se_equalselectivity(pointer,pointer) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EqualSelectivity)'
   language c;

create function "informix".st_containsselectivity(pointer,pointer) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_ContainsSelectivity)'
   language c;

create function "informix".st_withinselectivity(pointer,pointer) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_WithinSelectivity)'
   language c;

create function "informix".se_envelopesintersectselectivity(pointer,pointer) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_EnvelopesIntersectSelectivity)'
   language c;

create function "informix".st_intersectsselectivity(pointer,pointer) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_IntersectsSelectivity)'
   language c;

create function "informix".st_touchesselectivity(pointer,pointer) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_TouchesSelectivity)'
   language c;

create function "informix".st_crossesselectivity(pointer,pointer) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_CrossesSelectivity)'
   language c;

create function "informix".st_equalsselectivity(pointer,pointer) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_EqualsSelectivity)'
   language c;

create function "informix".st_disjointselectivity(pointer,pointer) returns float
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_DisjointSelectivity)'
   language c;

create function "informix".st_selectivitytest(lvarchar,lvarchar,lvarchar,ST_Geometry) returns float
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(ST_SelectivityTest)'
   language c;

create function "informix".se_paramset(lvarchar,lvarchar) returns lvarchar
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_ParamSet)'
   language c;

create function "informix".se_paramset() returns lvarchar
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_ParamSetUsage)'
   language c;

create function "informix".se_paramget(lvarchar) returns lvarchar
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_ParamGetOne)'
   language c;

create function "informix".se_paramget() returns lvarchar
   with (not variant)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_ParamGetAll)'
   language c;

create function "informix".streamwrite(stream, ST_Point) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_Point) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_PointStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_MultiPoint) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_MultiPoint) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_MPointStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_LineString) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_LineString) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_LineStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_MultiLineString) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_MultiLineString) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_MLineStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_Polygon) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_Polygon) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_PolyStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_MultiPolygon) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_MultiPolygon) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_MPolyStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_Curve) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_Curve) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_CurveStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_MultiCurve) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_MultiCurve) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_MCurveStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_Surface) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_Surface) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_SurfaceStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_MultiSurface) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_MultiSurface) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_MSurfaceStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_GeomCollection) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_GeomCollection) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_GeomCollStreamRead)'
  language c;

create function "informix".streamwrite(stream, ST_Geometry) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(GeometryStreamWrite)'
  language c;

create function "informix".streamread(stream, OUT ST_Geometry) returns integer
  with (not variant, parallelizable)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_GeomStreamRead)'
  language c;

create function "informix".se_supprelease ()
returns lvarchar
with
(
	not variant
)
external name "$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_supp.bld(SE_SuppRelease)"
language c;


create procedure "informix".calendarcachedel ()
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_del_all_entries)" language c;
alter routine  "informix".calendarcachedel ()
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_del_all_entries)");

create procedure "informix".calendarerror (lvarchar,lvarchar)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_error_raise)" language c;
alter routine  "informix".calendarerror (lvarchar,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_error_raise)");
alter routine  "informix".calendarerror (lvarchar,lvarchar)
	with (add not variant);

create procedure "informix".calnamecheck (lvarchar)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_check_name_sql)" language c;
alter routine  "informix".calnamecheck (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_check_name_sql)");
alter routine  "informix".calnamecheck (lvarchar)
	with (add not variant);

create procedure "informix".destroy (Calendar)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_destroy)" language c;
alter routine  "informix".destroy (Calendar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_cal_destroy)");
alter routine  "informix".destroy (Calendar)
	with (add not variant);

create procedure "informix".tsbinload_delcache (varchar (128),varchar (128),lvarchar)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_delcache)" language c;
alter routine  "informix".tsbinload_delcache (varchar (128),varchar (128),lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_delcache)");
alter routine  "informix".tsbinload_delcache (varchar (128),varchar (128),lvarchar)
	with (add not variant);

create procedure "informix".tsbinload_inscache (varchar (128),varchar (128),lvarchar,int,varchar (128),varchar (128))
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_inscache)" language c;
alter routine  "informix".tsbinload_inscache (varchar (128),varchar (128),lvarchar,int,varchar (128),varchar (128))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_inscache)");
alter routine  "informix".tsbinload_inscache (varchar (128),varchar (128),lvarchar,int,varchar (128),varchar (128))
	with (add not variant);
alter routine  "informix".tsbinload_inscache (varchar (128),varchar (128),lvarchar,int,varchar (128),varchar (128))
	with (add Stack=65535);

create procedure "informix".tsbinload_updcache (varchar (128),varchar (128),lvarchar,int,varchar (128),varchar (128))
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_updcache)" language c;
alter routine  "informix".tsbinload_updcache (varchar (128),varchar (128),lvarchar,int,varchar (128),varchar (128))
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_updcache)");
alter routine  "informix".tsbinload_updcache (varchar (128),varchar (128),lvarchar,int,varchar (128),varchar (128))
	with (add not variant);

create procedure "informix".tsbinload_inscontainercache (varchar (128),varchar (128),int,int)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_inscontcache)" language c;
alter routine  "informix".tsbinload_inscontainercache (varchar (128),varchar (128),int,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_inscontcache)");
alter routine  "informix".tsbinload_inscontainercache (varchar (128),varchar (128),int,int)
	with (add not variant);

create procedure "informix".destroy (tsPartitionDesc_t)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_partition_destroy)" language c;
alter routine  "informix".destroy (tsPartitionDesc_t)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_partition_destroy)");

create procedure "informix".tscontainercreate (lvarchar,lvarchar,lvarchar,int,int)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_make_container)" language c;
alter routine  "informix".tscontainercreate (lvarchar,lvarchar,lvarchar,int,int)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_make_container)");
alter routine  "informix".tscontainercreate (lvarchar,lvarchar,lvarchar,int,int)
	with (add handlesnulls);

create procedure "informix".tscontainerdestroy (lvarchar)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_destroy_container)" language c;
alter routine  "informix".tscontainerdestroy (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_destroy_container)");

create procedure "informix".destroy (TimeSeries)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(timeseries_destroy)" language c;
alter routine  "informix".destroy (TimeSeries)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(timeseries_destroy)");

create procedure "informix".tscreatevirtualtab (lvarchar,lvarchar,int default 0,lvarchar default NULL)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_vti)" language c;
alter routine  "informix".tscreatevirtualtab (lvarchar,lvarchar,int,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_vti)");
alter routine  "informix".tscreatevirtualtab (lvarchar,lvarchar,int,lvarchar)
	with (add handlesnulls);

create procedure "informix".tscreatevirtualtab (lvarchar,lvarchar,lvarchar,int default 0,lvarchar default NULL)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_vt_nts)" language c;
alter routine  "informix".tscreatevirtualtab (lvarchar,lvarchar,lvarchar,int,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_vt_nts)");
alter routine  "informix".tscreatevirtualtab (lvarchar,lvarchar,lvarchar,int,lvarchar)
	with (add handlesnulls);

create procedure "informix".tscontainersetpool (lvarchar,lvarchar default NULL)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_autopool_set_pool)" language c;
alter routine  "informix".tscontainersetpool (lvarchar,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_autopool_set_pool)");
alter routine  "informix".tscontainersetpool (lvarchar,lvarchar)
	with (add handlesnulls);

create procedure "informix".tscreateexpressionvirtualtab (lvarchar,lvarchar,lvarchar,lvarchar,integer default 0,lvarchar default NULL)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_expression_vti)" language c;
alter routine  "informix".tscreateexpressionvirtualtab (lvarchar,lvarchar,lvarchar,lvarchar,integer,lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/TimeSeries.bld(ts_create_expression_vti)");
alter routine  "informix".tscreateexpressionvirtualtab (lvarchar,lvarchar,lvarchar,lvarchar,integer,lvarchar)
	with (add handlesnulls);

create procedure "informix".tsbinload_shutdown (lvarchar)
external name "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_grelease)" language c;
alter routine  "informix".tsbinload_shutdown (lvarchar)
	with (Modify External Name = "$INFORMIXDIR/extend/TimeSeries.5.00.FC2/tsbloader.bld(tsbl_grelease)");
alter routine  "informix".tsbinload_shutdown (lvarchar)
	with (add not variant);

create procedure "informix".se_hdrlogreq(lvarchar)
  with (not variant)
  external name
  '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_hdr.bld(SE_HDRLogReq)'
  language c;

create procedure "informix".se_hdrlogreq(integer, lvarchar)
  with (not variant)
  external name 
  '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial_hdr.bld(SE_HDRLogReq2)'
  language c;

create procedure "informix".se_sprefbeforetrig()
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_SpRefBeforeTrig)'
  language c;

create procedure "informix".se_sprefaftertrig()
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_SpRefAfterTrig)'
  language c;

create procedure "informix".destroy(SE_Metadata)
  with (not variant)
  external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataDestroy)'
  language c;

create procedure "informix".se_metadatainitonsec(SE_Metadata)
  with (not variant)
  external name
  '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataInitOnSec)'
  language c;

create procedure "informix".se_metadatainitfromlo(lvarchar)
  with (not variant)
  external name
  '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataInitFromLO)'
  language c;

create procedure "informix".se_metadatadestroylo(lvarchar)
  with (not variant)
  external name
  '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(SE_MetadataDestroyLO)'
  language c;

create procedure "informix".destroy(ST_Geometry)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_Point)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_Polygon)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_LineString)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_MultiLineString)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_MultiPoint)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_MultiPolygon)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_Surface)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_MultiSurface)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_Curve)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_MultiCurve)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;

create procedure "informix".destroy(ST_GeomCollection)
   with (not variant, parallelizable)
   external name '$INFORMIXDIR/extend/spatial.8.21.FC4R1/spatial.bld(GeometryDestroy)'
   language c;


{ TABLE "informix".customer row size = 134 number of columns = 10 index size = 19 
              }
create table "informix".customer 
  (
    customer_num serial not null ,
    fname char(15),
    lname char(15),
    company char(20),
    address1 char(20),
    address2 char(20),
    city char(15),
    state char(2),
    zipcode char(5),
    phone char(18),
    primary key (customer_num) 
  );

revoke all on "informix".customer from "public" as "informix";

{ TABLE "informix".orders row size = 80 number of columns = 10 index size = 18 }
create table "informix".orders 
  (
    order_num serial not null ,
    order_date date,
    customer_num integer not null ,
    ship_instruct char(40),
    backlog char(1),
    po_num char(10),
    ship_date date,
    ship_weight decimal(8,2),
    ship_charge money(6,2),
    paid_date date,
    primary key (order_num) 
  );

revoke all on "informix".orders from "public" as "informix";

{ TABLE "informix".manufact row size = 21 number of columns = 3 index size = 8 }
create table "informix".manufact 
  (
    manu_code char(3),
    manu_name char(15),
    lead_time interval day(3) to day,
    primary key (manu_code) 
  );

revoke all on "informix".manufact from "public" as "informix";

{ TABLE "informix".stock row size = 43 number of columns = 6 index size = 18 }
create table "informix".stock 
  (
    stock_num smallint,
    manu_code char(3),
    description char(15),
    unit_price money(6,2),
    unit char(4),
    unit_descr char(15),
    primary key (stock_num,manu_code) 
  );

revoke all on "informix".stock from "public" as "informix";

{ TABLE "informix".items row size = 18 number of columns = 6 index size = 30 }
create table "informix".items 
  (
    item_num smallint,
    order_num integer,
    stock_num smallint not null ,
    manu_code char(3) not null ,
    quantity smallint,
    total_price money(8,2),
    
    check (quantity >= 1 ),
    primary key (item_num,order_num) 
  );

revoke all on "informix".items from "public" as "informix";

{ TABLE "informix".state row size = 17 number of columns = 2 index size = 7 }
create table "informix".state 
  (
    code char(2),
    sname char(15),
    primary key (code) 
  );

revoke all on "informix".state from "public" as "informix";

{ TABLE "informix".call_type row size = 31 number of columns = 2 index size = 6 }
create table "informix".call_type 
  (
    call_code char(1),
    code_descr char(30),
    primary key (call_code) 
  );

revoke all on "informix".call_type from "public" as "informix";

{ TABLE "informix".cust_calls row size = 531 number of columns = 7 index size = 31 
              }
create table "informix".cust_calls 
  (
    customer_num integer,
    call_dtime datetime year to minute,
    user_id char(32) 
        default user,
    call_code char(1),
    call_descr char(240),
    res_dtime datetime year to minute,
    res_descr char(240),
    primary key (customer_num,call_dtime) 
  );

revoke all on "informix".cust_calls from "public" as "informix";

{ TABLE "informix".catalog row size = 377 number of columns = 6 index size = 19 }
create table "informix".catalog 
  (
    catalog_num serial not null ,
    stock_num smallint not null ,
    manu_code char(3) not null ,
    cat_descr text,
    cat_picture byte,
    cat_advert varchar(255,65),
    primary key (catalog_num) 
  );

revoke all on "informix".catalog from "public" as "informix";

{ TABLE "informix".sysblderrorlog row size = 4240 number of columns = 6 index size 
              = 0 }
create table "informix".sysblderrorlog 
  (
    order serial8 not null ,
    bld_id char(64),
    err_operation char(32),
    err_expected char(32),
    err_sql_stmt lvarchar,
    err_sql_state lvarchar
  );

revoke all on "informix".sysblderrorlog from "public" as "informix";

{ TABLE "informix".sysbldobjects row size = 32626 number of columns = 19 index size 
              = 15 }
create table "informix".sysbldobjects 
  (
    create_order serial8 not null ,
    bld_id char(64) not null ,
    obj_kind integer 
        default 0,
    obj_signature lvarchar not null ,
    obj_owner char(64) 
        default 'informix',
    sequence integer 
        default 0,
    create_sql "informix".sysbldsqltext,
    create_can_fail "informix".boolean 
        default 'f',
    drop_sql lvarchar,
    drop_can_fail "informix".boolean 
        default 'f',
    alter_sql lvarchar,
    alter_can_fail "informix".boolean 
        default 'f',
    state char(1) 
        default 'U',
    temp_state char(1) 
        default 'U',
    final_state char(1) 
        default 'U',
    metadata lvarchar,
    reserved1 varchar(255),
    reserved2 integer,
    reserved3 integer
  );

revoke all on "informix".sysbldobjects from "public" as "informix";

{ TABLE "informix".sysbldobjdepends row size = 4569 number of columns = 13 index 
              size = 0 }
create table "informix".sysbldobjdepends 
  (
    bld_id char(64) not null ,
    obj_kind integer 
        default 0,
    obj_signature lvarchar not null ,
    obj_owner char(64) 
        default 'informix',
    need_obj_kind integer 
        default 0,
    need_obj_signature lvarchar not null ,
    need_obj_owner char(64) 
        default 'informix',
    state char(1) 
        default 'U',
    temp_state char(1) 
        default 'U',
    final_state char(1) 
        default 'U',
    reserved1 varchar(255),
    reserved2 integer,
    reserved3 integer
  );

revoke all on "informix".sysbldobjdepends from "public" as "informix";

{ TABLE "informix".sysbldobjkinds row size = 102 number of columns = 3 index size 
              = 9 }
create table "informix".sysbldobjkinds 
  (
    obj_kind integer not null ,
    description varchar(32),
    format varchar(64),
    primary key (obj_kind) 
  );

revoke all on "informix".sysbldobjkinds from "public" as "informix";

{ TABLE "informix".sysbldregistered row size = 64 number of columns = 1 index size 
              = 69 }
create table "informix".sysbldregistered 
  (
    bld_id char(64) not null ,
    primary key (bld_id) 
  );

revoke all on "informix".sysbldregistered from "public" as "informix";

{ TABLE "informix".sysbldiprovided row size = 128 number of columns = 2 index size 
              = 69 }
create table "informix".sysbldiprovided 
  (
    bldi_id char(64) not null ,
    bld_id char(64) not null ,
    primary key (bldi_id) 
  );

revoke all on "informix".sysbldiprovided from "public" as "informix";

{ TABLE "informix".calendarpatterns row size = 8452 number of columns = 2 index size 
              = 261 }
create table "informix".calendarpatterns 
  (
    cp_name varchar(255) not null ,
    cp_pattern "informix".calendarpattern not null ,
    unique (cp_name) 
  );

revoke all on "informix".calendarpatterns from "public" as "informix";

{ TABLE "informix".calendartable row size = 8464 number of columns = 5 index size 
              = 535 }
create table "informix".calendartable 
  (
    c_id serial not null ,
    c_version integer 
        default 0 not null ,
    c_refcount integer 
        default 0 not null ,
    c_name varchar(255) not null ,
    c_calendar "informix".calendar not null ,
    unique (c_id) ,
    unique (c_name) ,
    unique (c_name,c_version) 
  );

revoke all on "informix".calendartable from "public" as "informix";

{ TABLE "informix".tsinstancetable row size = 145 number of columns = 6 index size 
              = 9 }
create table "informix".tsinstancetable 
  (
    id serial not null ,
    cal_id integer,
    flags smallint,
    vers smallint,
    container_name varchar(128,1),
    ref_count integer,
    primary key (id) 
  );

revoke all on "informix".tsinstancetable from "public" as "informix";

{ TABLE "informix".tscontainertable row size = 2442 number of columns = 5 index size 
              = 134 }
create table "informix".tscontainertable 
  (
    name varchar(128,1) not null ,
    subtype varchar(128,1) not null ,
    partitiondesc "informix".tspartitiondesc_t not null ,
    flags integer not null ,
    pool varchar(128,1),
    primary key (name) 
  );

revoke all on "informix".tscontainertable from "public" as "informix";

{ TABLE "informix".ts_data row size = 4144 number of columns = 5 index size = 37 
              }
create table "informix".ts_data 
  (
    loc_esi_id char(20) not null ,
    measure_unit varchar(10) not null ,
    direction char(1) not null ,
    multiplier timeseries(meter_data),
    raw_reads timeseries(meter_data),
    primary key (loc_esi_id,measure_unit,direction) 
  );

revoke all on "informix".ts_data from "public" as "informix";

{ TABLE "informix".customer_ts_data row size = 37 number of columns = 5 index size 
              = 46 }
create table "informix".customer_ts_data 
  (
    loc_esi_id char(20) not null ,
    measure_unit varchar(10) not null ,
    direction char(1) not null ,
    customer_num integer not null ,
    meter_type char(1) 
        default 'E' not null 
  );

revoke all on "informix".customer_ts_data from "public" as "informix";

{ TABLE "informix".ts_data_v row size = 52 number of columns = 5 index size = 0 }
create table "informix".ts_data_v 
  (
    loc_esi_id char(20) not null ,
    measure_unit varchar(10) not null ,
    direction char(1) not null ,
    tstamp datetime year to fraction(5),
    value decimal(14,3)
  );

revoke all on "informix".ts_data_v from "public" as "informix";

{ TABLE "informix".ts_data_multiplier_v row size = 52 number of columns = 5 index 
              size = 0 }
create table "informix".ts_data_multiplier_v 
  (
    loc_esi_id char(20) not null ,
    measure_unit varchar(10) not null ,
    direction char(1) not null ,
    tstamp datetime year to fraction(5),
    value decimal(14,3)
  );

revoke all on "informix".ts_data_multiplier_v from "public" as "informix";

{ TABLE "sde".spatial_references row size = 2433 number of columns = 12 index size 
              = 9 }
create table "sde".spatial_references 
  (
    srid integer not null ,
    description varchar(64),
    auth_name varchar(255),
    auth_srid integer,
    falsex float not null ,
    falsey float not null ,
    xyunits float not null ,
    falsez float not null ,
    zunits float not null ,
    falsem float not null ,
    munits float not null ,
    srtext char(2048) not null ,
    primary key (srid)  constraint "sde".sp_ref_pk
  );

revoke all on "sde".spatial_references from "public" as "sde";

{ TABLE "sde".geometry_columns row size = 340 number of columns = 8 index size = 
              338 }
create table "sde".geometry_columns 
  (
    f_table_catalog varchar(32) not null ,
    f_table_schema varchar(32) not null ,
    f_table_name varchar(128) not null ,
    f_geometry_column varchar(128) not null ,
    storage_type integer,
    geometry_type integer not null ,
    coord_dimension integer,
    srid integer not null ,
    primary key (f_table_catalog,f_table_schema,f_table_name,f_geometry_column)  
              constraint "sde".geocol_pk
  );

revoke all on "sde".geometry_columns from "public" as "sde";

{ TABLE "informix".se_metadatatable row size = 2056 number of columns = 1 index size 
              = 0 }
create table "informix".se_metadatatable 
  (
    smd "informix".se_metadata
  );

revoke all on "informix".se_metadatatable from "public" as "informix";

{ TABLE "informix".se_views row size = 516 number of columns = 4 index size = 0 }
create table "informix".se_views 
  (
    view_name varchar(128) not null ,
    view_col varchar(128) not null ,
    real_tabname varchar(128) not null ,
    real_colname varchar(128) not null 
  );

revoke all on "informix".se_views from "public" as "informix";

{ TABLE "informix".ts_data_location row size = 2072 number of columns = 2 index size 
              = 30 }
create table "informix".ts_data_location 
  (
    loc_esi_id char(20) not null ,
    longlat "informix".st_point,
    primary key (loc_esi_id) 
  );

revoke all on "informix".ts_data_location from "public" as "informix";

{ TABLE "informix".tab row size = 2051 number of columns = 1 index size = 0 }
create table "informix".tab 
  (
    col2 lvarchar
  );

revoke all on "informix".tab from "public" as "informix";

{ TABLE "informix".warehouses row size = 4106 number of columns = 3 index size = 
              0 }
create table "informix".warehouses 
  (
    warehouse_name lvarchar,
    warehouse_id integer,
    warehouse_spec lvarchar
  );

revoke all on "informix".warehouses from "public" as "informix";

{ TABLE "informix".classes row size = 40 number of columns = 3 index size = 0 }
create table "informix".classes 
  (
    classid integer,
    class integer,
    subject char(32)
  );

revoke all on "informix".classes from "public" as "informix";

{ TABLE "informix".employee row size = 232 number of columns = 4 index size = 0 }
create table "informix".employee 
  (
    givenname char(32),
    familyname char(32),
    address "informix".address_t,
    phone char(32)
  );

revoke all on "informix".employee from "public" as "informix";

{ TABLE "informix".sysbldirequired row size = 128 number of columns = 2 index size 
              = 133 }
create table "informix".sysbldirequired 
  (
    bldi_id char(64) not null ,
    bld_id char(64) not null ,
    primary key (bld_id,bldi_id) 
  );

revoke all on "informix".sysbldirequired from "public" as "informix";


{ TABLE "informix".ext_customer row size = 134 number of columns = 10 }
create external table "informix".ext_customer 
  (
    customer_num serial,
    fname char(15),
    lname char(15),
    company char(20),
    address1 char(20),
    address2 char(20),
    city char(15),
    state char(2),
    zipcode char(5),
    phone char(18)
  ) 
using 
  (
    datafiles 
      (
        "disk:INFORMIXDIR/demo/dbaccess/demo_ids/ext_customer.unl"
      ),
    format "delimited",
    numrows 3
  );
revoke all on "informix".ext_customer from "public";

grant select on "informix".customer to "public" as "informix";
grant update on "informix".customer to "public" as "informix";
grant insert on "informix".customer to "public" as "informix";
grant delete on "informix".customer to "public" as "informix";
grant index on "informix".customer to "public" as "informix";
grant select on "informix".orders to "public" as "informix";
grant update on "informix".orders to "public" as "informix";
grant insert on "informix".orders to "public" as "informix";
grant delete on "informix".orders to "public" as "informix";
grant index on "informix".orders to "public" as "informix";
grant select on "informix".manufact to "public" as "informix";
grant update on "informix".manufact to "public" as "informix";
grant insert on "informix".manufact to "public" as "informix";
grant delete on "informix".manufact to "public" as "informix";
grant index on "informix".manufact to "public" as "informix";
grant select on "informix".stock to "public" as "informix";
grant update on "informix".stock to "public" as "informix";
grant insert on "informix".stock to "public" as "informix";
grant delete on "informix".stock to "public" as "informix";
grant index on "informix".stock to "public" as "informix";
grant select on "informix".items to "public" as "informix";
grant update on "informix".items to "public" as "informix";
grant insert on "informix".items to "public" as "informix";
grant delete on "informix".items to "public" as "informix";
grant index on "informix".items to "public" as "informix";
grant select on "informix".state to "public" as "informix";
grant update on "informix".state to "public" as "informix";
grant insert on "informix".state to "public" as "informix";
grant delete on "informix".state to "public" as "informix";
grant index on "informix".state to "public" as "informix";
grant select on "informix".call_type to "public" as "informix";
grant update on "informix".call_type to "public" as "informix";
grant insert on "informix".call_type to "public" as "informix";
grant delete on "informix".call_type to "public" as "informix";
grant index on "informix".call_type to "public" as "informix";
grant select on "informix".cust_calls to "public" as "informix";
grant update on "informix".cust_calls to "public" as "informix";
grant insert on "informix".cust_calls to "public" as "informix";
grant delete on "informix".cust_calls to "public" as "informix";
grant index on "informix".cust_calls to "public" as "informix";
grant select on "informix".catalog to "public" as "informix";
grant update on "informix".catalog to "public" as "informix";
grant insert on "informix".catalog to "public" as "informix";
grant delete on "informix".catalog to "public" as "informix";
grant index on "informix".catalog to "public" as "informix";
grant select on "informix".sysblderrorlog to "public" as "informix";
grant update on "informix".sysblderrorlog to "public" as "informix";
grant insert on "informix".sysblderrorlog to "public" as "informix";
grant delete on "informix".sysblderrorlog to "public" as "informix";
grant index on "informix".sysblderrorlog to "public" as "informix";
grant select on "informix".sysbldobjects to "public" as "informix";
grant update on "informix".sysbldobjects to "public" as "informix";
grant insert on "informix".sysbldobjects to "public" as "informix";
grant delete on "informix".sysbldobjects to "public" as "informix";
grant index on "informix".sysbldobjects to "public" as "informix";
grant select on "informix".sysbldobjdepends to "public" as "informix";
grant update on "informix".sysbldobjdepends to "public" as "informix";
grant insert on "informix".sysbldobjdepends to "public" as "informix";
grant delete on "informix".sysbldobjdepends to "public" as "informix";
grant index on "informix".sysbldobjdepends to "public" as "informix";
grant select on "informix".sysbldobjkinds to "public" as "informix";
grant update on "informix".sysbldobjkinds to "public" as "informix";
grant insert on "informix".sysbldobjkinds to "public" as "informix";
grant delete on "informix".sysbldobjkinds to "public" as "informix";
grant index on "informix".sysbldobjkinds to "public" as "informix";
grant select on "informix".sysbldregistered to "public" as "informix";
grant update on "informix".sysbldregistered to "public" as "informix";
grant insert on "informix".sysbldregistered to "public" as "informix";
grant delete on "informix".sysbldregistered to "public" as "informix";
grant index on "informix".sysbldregistered to "public" as "informix";
grant select on "informix".sysbldiprovided to "public" as "informix";
grant update on "informix".sysbldiprovided to "public" as "informix";
grant insert on "informix".sysbldiprovided to "public" as "informix";
grant delete on "informix".sysbldiprovided to "public" as "informix";
grant index on "informix".sysbldiprovided to "public" as "informix";
grant select on "informix".calendarpatterns to "public" as "informix";
grant update on "informix".calendarpatterns to "public" as "informix";
grant insert on "informix".calendarpatterns to "public" as "informix";
grant delete on "informix".calendarpatterns to "public" as "informix";
grant index on "informix".calendarpatterns to "public" as "informix";
grant select on "informix".calendartable to "public" as "informix";
grant update on "informix".calendartable to "public" as "informix";
grant insert on "informix".calendartable to "public" as "informix";
grant delete on "informix".calendartable to "public" as "informix";
grant index on "informix".calendartable to "public" as "informix";
grant select on "informix".tsinstancetable to "public" as "informix";
grant update on "informix".tsinstancetable to "public" as "informix";
grant insert on "informix".tsinstancetable to "public" as "informix";
grant delete on "informix".tsinstancetable to "public" as "informix";
grant index on "informix".tsinstancetable to "public" as "informix";
grant select on "informix".tscontainertable to "public" as "informix";
grant update on "informix".tscontainertable to "public" as "informix";
grant insert on "informix".tscontainertable to "public" as "informix";
grant delete on "informix".tscontainertable to "public" as "informix";
grant index on "informix".tscontainertable to "public" as "informix";
grant select on "informix".ts_data to "public" as "informix";
grant update on "informix".ts_data to "public" as "informix";
grant insert on "informix".ts_data to "public" as "informix";
grant delete on "informix".ts_data to "public" as "informix";
grant index on "informix".ts_data to "public" as "informix";
grant select on "informix".customer_ts_data to "public" as "informix";
grant update on "informix".customer_ts_data to "public" as "informix";
grant insert on "informix".customer_ts_data to "public" as "informix";
grant delete on "informix".customer_ts_data to "public" as "informix";
grant index on "informix".customer_ts_data to "public" as "informix";
grant select on "informix".ts_data_v to "public" as "informix";
grant update on "informix".ts_data_v to "public" as "informix";
grant insert on "informix".ts_data_v to "public" as "informix";
grant delete on "informix".ts_data_v to "public" as "informix";
grant index on "informix".ts_data_v to "public" as "informix";
grant select on "informix".ts_data_multiplier_v to "public" as "informix";
grant update on "informix".ts_data_multiplier_v to "public" as "informix";
grant insert on "informix".ts_data_multiplier_v to "public" as "informix";
grant delete on "informix".ts_data_multiplier_v to "public" as "informix";
grant index on "informix".ts_data_multiplier_v to "public" as "informix";
grant select on "sde".spatial_references to "public" as "sde";
grant update on "sde".spatial_references to "public" as "sde";
grant insert on "sde".spatial_references to "public" as "sde";
grant delete on "sde".spatial_references to "public" as "sde";
grant index on "sde".spatial_references to "public" as "sde";
grant select on "sde".geometry_columns to "public" as "sde";
grant update on "sde".geometry_columns to "public" as "sde";
grant insert on "sde".geometry_columns to "public" as "sde";
grant delete on "sde".geometry_columns to "public" as "sde";
grant index on "sde".geometry_columns to "public" as "sde";
grant select on "informix".se_views to "public" as "informix";
grant update on "informix".se_views to "public" as "informix";
grant insert on "informix".se_views to "public" as "informix";
grant delete on "informix".se_views to "public" as "informix";
grant index on "informix".se_views to "public" as "informix";
grant select on "informix".ts_data_location to "public" as "informix";
grant update on "informix".ts_data_location to "public" as "informix";
grant insert on "informix".ts_data_location to "public" as "informix";
grant delete on "informix".ts_data_location to "public" as "informix";
grant index on "informix".ts_data_location to "public" as "informix";
grant select on "informix".tab to "public" as "informix";
grant update on "informix".tab to "public" as "informix";
grant insert on "informix".tab to "public" as "informix";
grant delete on "informix".tab to "public" as "informix";
grant index on "informix".tab to "public" as "informix";
grant select on "informix".warehouses to "public" as "informix";
grant update on "informix".warehouses to "public" as "informix";
grant insert on "informix".warehouses to "public" as "informix";
grant delete on "informix".warehouses to "public" as "informix";
grant index on "informix".warehouses to "public" as "informix";
grant select on "informix".classes to "public" as "informix";
grant update on "informix".classes to "public" as "informix";
grant insert on "informix".classes to "public" as "informix";
grant delete on "informix".classes to "public" as "informix";
grant index on "informix".classes to "public" as "informix";
grant select on "informix".employee to "public" as "informix";
grant update on "informix".employee to "public" as "informix";
grant insert on "informix".employee to "public" as "informix";
grant delete on "informix".employee to "public" as "informix";
grant index on "informix".employee to "public" as "informix";
grant select on "informix".sysbldirequired to "public" as "informix";
grant update on "informix".sysbldirequired to "public" as "informix";
grant insert on "informix".sysbldirequired to "public" as "informix";
grant delete on "informix".sysbldirequired to "public" as "informix";
grant index on "informix".sysbldirequired to "public" as "informix";

grant select on "informix".ext_customer to "public" as "informix";
grant insert on "informix".ext_customer to "public" as "informix";


CREATE FUNCTION "informix".tscontainerusage (cname VARCHAR(128))
RETURNING INTEGER AS pages, BIGINT AS slots, INTEGER AS total;
     DEFINE n, nused, npages INTEGER;
     DEFINE nslots BIGINT;
     DEFINE err_msg VARCHAR(255);
     LET n,npages,nslots,nused = 0,NULL,NULL,NULL;
     IF (cname IS NULL) THEN
     	SELECT count(*), sum(up.npused), sum(up.nrows), sum(up.nptotal)
     	  INTO n, nused, nslots, npages
     	  FROM (SELECT NVL(p.npused,0), NVL(p.nrows,0), NVL(p.nptotal,0)
		 FROM tscontainertable c, OUTER sysmaster:sysptnhdr p
	     	WHERE getpartitiondesc (c.partitiondesc) = p.partnum) up(npused,nrows,nptotal);
	LET err_msg = 'No containers found';
     ELSE
     	SELECT count(*), sum(up.npused), sum(up.nrows), sum(up.nptotal)
     	  INTO n, nused, nslots, npages
          FROM (SELECT NVL(p.npused,0), NVL(p.nrows,0), NVL(p.nptotal,0)
		 FROM tscontainertable c, OUTER sysmaster:sysptnhdr p
	     	WHERE c.name = cname
		  AND getpartitiondesc (c.partitiondesc) = p.partnum) up(npused,nrows,nptotal);
	LET err_msg = 'Container <'||cname||'> not found';
     END IF
     IF (n = 0) THEN
     	RAISE EXCEPTION -746, 0, err_msg;
     END IF;
     LET nslots = nslots - nused;
     RETURN nused, nslots, npages;
END FUNCTION;

CREATE FUNCTION "informix".tscontainertotalused (cname VARCHAR(128))
RETURNING INTEGER AS pages;
     DEFINE nused, npages INTEGER;
     DEFINE nslots BIGINT;
     LET nused,nslots,npages = tscontainerusage (cname);
     RETURN nused;
END FUNCTION;

CREATE FUNCTION "informix".tscontainertotalpages (cname VARCHAR(128))
RETURNING INTEGER AS total;
     DEFINE nused, npages INTEGER;
     DEFINE nslots BIGINT;
     LET nused,nslots,npages = tscontainerusage (cname);
     RETURN npages;
END FUNCTION;

CREATE FUNCTION "informix".tscontainernelems (cname VARCHAR(128))
RETURNING BIGINT AS elements;
     DEFINE nused, npages INTEGER;
     DEFINE nslots BIGINT;
     LET nused,nslots,npages = tscontainerusage (cname);
     RETURN nslots;
END FUNCTION;

CREATE FUNCTION "informix".tscontainerpctused (cname VARCHAR(128))
RETURNING DECIMAL(6,3) AS percent;
     DEFINE nused, npages DECIMAL(16,3);
     DEFINE nslots BIGINT;
     LET nused,nslots,npages = tscontainerusage (cname);
     IF (npages = 0.0) THEN
     	RETURN NULL;
     END IF;
     RETURN (100.0 * nused) / npages;
END FUNCTION;

create function "informix".tsmakenullstamp ()
returns datetime year to fraction(5)
return NULL;

end function;

create function "informix".se_metadatainit() returns varchar(255)

define dri_type char(20);
define major_version integer;

select DBINFO('version','major') into major_version from sysmaster:systables where tabid = 1;
if major_version < 11 then
   select lower(type) into dri_type from sysmaster:sysdri;
else
   select decode(ha_type,0,'not initialized',1,'primary','secondary') into dri_type from sysmaster:sysha_type;
end if

if dri_type = 'secondary' then
   begin
   define smd_ret SE_Metadata;
   select smd into smd_ret from SE_MetadataTable;
   execute procedure SE_MetadataInitOnSec(smd_ret);
   return 'SUCCESS: SE_Metadata is reinitialized.';
   end
else
   begin
   delete from SE_MetadataTable;
   insert into SE_MetadataTable values (SE_MetadataPrep());
   return 'SUCCESS: SE_Metadata is reinitialized.';
   end
end if

end function;

CREATE FUNCTION "informix".se_boundingbox (tab_name varchar(128),
                                col_name varchar(128)) RETURNS ST_Polygon

  DEFINE idx_name   varchar(128);
  DEFINE type_name  varchar(128);
  DEFINE retval     ST_Geometry;
  DEFINE nrows      integer;
  DEFINE tab_type   char(1);
  DEFINE real_tab   varchar(128);
  DEFINE real_col   varchar(128);

  LET idx_name  = NULL;
  LET type_name = NULL;
  LET retval    = NULL;
  LET nrows     = 0;
  LET real_tab  = NULL;
  LET real_col  = NULL;

  SELECT count(*) INTO nrows 
    FROM informix.systables st
    WHERE st.tabname = tab_name;

  IF (nrows = 0) THEN
    RAISE EXCEPTION -206, 0, tab_name;
  END IF

  SELECT count(*) INTO nrows 
    FROM informix.systables st, informix.syscolumns sc
    WHERE
      st.tabname = tab_name AND
      sc.tabid = st.tabid AND
      sc.colname = col_name;

  IF (nrows = 0) THEN
    RAISE EXCEPTION -217, 0, col_name;
  END IF

  SELECT tabtype INTO tab_type FROM informix.systables
    WHERE tabname = tab_name;

  IF (tab_type = 'V') THEN
     SELECT real_tabname, real_colname INTO real_tab, real_col
        FROM se_views WHERE view_name = tab_name AND view_col = col_name;
     IF (real_tab IS NULL) THEN
        RAISE EXCEPTION -746, 0, 'The view name is not found in the table se_view.';
     END IF
     IF (real_col IS NULL) THEN
        RAISE EXCEPTION -746, 0, 'The column name is not found in the table se_view.';
     END IF
  ELSE
     LET real_tab = tab_name;
     LET real_col = col_name;
  END IF

  FOREACH
  SELECT si.idxname, sx.name INTO idx_name, type_name
    FROM informix.systables st, informix.syscolumns sc, informix.sysindices si, informix.sysams sa, informix.sysxtdtypes sx
    WHERE
            st.tabname = real_tab AND
            sc.tabid = st.tabid AND
      sc.colname = real_col AND
            si.tabid = sc.tabid AND
      si.indexkeys::lvarchar like sc.colno || ' [%]' AND
      sa.am_id = si.amid AND
      sa.am_name = 'rtree' AND
            sx.extended_id = sc.extended_id

  END FOREACH;

  IF (idx_name IS NULL) THEN
    RAISE EXCEPTION -319;
  END IF

  CALL ST_GeomIn(rtreeRootBB(idx_name, type_name)) RETURNING retval;  

  RETURN retval::ST_Polygon;

END FUNCTION;


grant  execute on function "informix".sysbldsqltextin (lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldsqltextout (sysbldsqltext) to "public" as "informix";
grant  execute on function "informix".sysbldsqltextsend (sysbldsqltext) to "public" as "informix";
grant  execute on function "informix".sysbldsqltextrecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".sysbldsqltextimpt (impexp) to "public" as "informix";
grant  execute on function "informix".sysbldsqltextexpt (sysbldsqltext) to "public" as "informix";
grant  execute on function "informix".sysbldsqltextimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".sysbldsqltextexpb (sysbldsqltext) to "public" as "informix";
grant  execute on function "informix".equal (sysbldsqltext,sysbldsqltext) to "public" as "informix";
grant  execute on function "informix".sysbldlike (sysbldsqltext,sysbldsqltext) to "public" as "informix";
grant  execute on function "informix".sysbldprepare () to "public" as "informix";
grant  execute on function "informix".sysbldregister (char,char) to "public" as "informix";
grant  execute on function "informix".sysbldregister (char) to "public" as "informix";
grant  execute on function "informix".sysbldunregister (char,char) to "public" as "informix";
grant  execute on function "informix".sysbldunregister (char) to "public" as "informix";
grant  execute on function "informix".sysbldtrace (char,integer) to "public" as "informix";
grant  execute on function "informix".sysbldtrace (integer) to "public" as "informix";
grant  execute on function "informix".sysbldcleanuptables () to "public" as "informix";
grant  execute on function "informix".sysbldrelease () to "public" as "informix";
grant  execute on function "informix".sysbldgetsrvrfile (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldlstbldtoprep () to "public" as "informix";
grant  execute on function "informix".sysbldprepblade (lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldtstsbspace (lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldtstvp (lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldunprepare () to "public" as "informix";
grant  execute on function "informix".sysbldaddblddir (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldputsrvrfile (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldgetanysrvrfile (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldhtmltableize (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldhtmlobjdependents (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldhtmlobjdependencies (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldhtmlblddependencies (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldhtmlbeginfile (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldhtmlendfile (lvarchar) to "public" as "informix";
grant  execute on function "informix".sysbldhtmlbldobjs (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".calendarpatternin (lvarchar) to "public" as "informix";
grant  execute on function "informix".calendarpatternout (calendarpattern) to "public" as "informix";
grant  execute on function "informix".calendarpatternsend (calendarpattern) to "public" as "informix";
grant  execute on function "informix".calendarpatternrecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".calendarin (lvarchar) to "public" as "informix";
grant  execute on function "informix".calendarout (calendar) to "public" as "informix";
grant  execute on function "informix".calendarsend (calendar) to "public" as "informix";
grant  execute on function "informix".calendarrecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".timeseriesin (lvarchar) to "public" as "informix";
grant  execute on function "informix".timeseriesout (timeseries) to "public" as "informix";
grant  execute on function "informix".timeseriessend (timeseries) to "public" as "informix";
grant  execute on function "informix".timeseriesrecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".ts_vtam_beginscan (pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_check (pointer,integer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_close (pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_create (pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_delete (pointer,integer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_drop (pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_endscan (pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_getbyid (pointer,pointer,integer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_getnext (pointer,pointer,pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_insert (pointer,pointer,pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_open (pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_rescan (pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_scancost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_stats (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".ts_vtam_update (pointer,pointer,integer) to "public" as "informix";
grant  execute on procedure "informix".calendarcachedel () to "public" as "informix";
grant  execute on procedure "informix".calendarerror (lvarchar,lvarchar) to "public" as "informix";
grant  execute on procedure "informix".calnamecheck (lvarchar) to "public" as "informix";
grant  execute on function "informix".update (tspartitiondesc_t,tspartitiondesc_t) to "public" as "informix";
grant  execute on function "informix".getpartitiondesc (tspartitiondesc_t) to "public" as "informix";
grant  execute on function "informix".assign (calendar) to "public" as "informix";
grant  execute on procedure "informix".destroy (calendar) to "public" as "informix";
grant  execute on function "informix".tscontainerusage (varchar) to "public" as "informix";
grant  execute on function "informix".tscontainertotalused (varchar) to "public" as "informix";
grant  execute on function "informix".tscontainertotalpages (varchar) to "public" as "informix";
grant  execute on function "informix".tscontainernelems (varchar) to "public" as "informix";
grant  execute on function "informix".tscontainerpctused (varchar) to "public" as "informix";
grant  execute on procedure "informix".tsbinload_delcache (varchar,varchar,lvarchar) to "public" as "informix";
grant  execute on procedure "informix".tsbinload_inscache (varchar,varchar,lvarchar,integer,varchar,varchar) to "public" as "informix";
grant  execute on procedure "informix".tsbinload_updcache (varchar,varchar,lvarchar,integer,varchar,varchar) to "public" as "informix";
grant  execute on procedure "informix".tsbinload_inscontainercache (varchar,varchar,integer,integer) to "public" as "informix";
grant  execute on function "informix".expand (calendarpattern,lvarchar) to "public" as "informix";
grant  execute on function "informix".collapse (calendarpattern,lvarchar) to "public" as "informix";
grant  execute on function "informix".notop (calendarpattern) to "public" as "informix";
grant  execute on function "informix".andop (calendarpattern,calendarpattern) to "public" as "informix";
grant  execute on function "informix".orop (calendarpattern,calendarpattern) to "public" as "informix";
grant  execute on function "informix".andop (calendar,calendar) to "public" as "informix";
grant  execute on function "informix".orop (calendar,calendar) to "public" as "informix";
grant  execute on function "informix".calstamp (lvarchar,datetime,integer) to "public" as "informix";
grant  execute on function "informix".calindex (lvarchar,datetime,datetime) to "public" as "informix";
grant  execute on function "informix".calrange (lvarchar,datetime,datetime) to "public" as "informix";
grant  execute on function "informix".calrange (lvarchar,datetime,integer) to "public" as "informix";
grant  execute on procedure "informix".destroy (tspartitiondesc_t) to "public" as "informix";
grant  execute on procedure "informix".tscontainercreate (lvarchar,lvarchar,lvarchar,integer,integer) to "public" as "informix";
grant  execute on procedure "informix".tscontainerdestroy (lvarchar) to "public" as "informix";
grant  execute on function "informix".assign (timeseries) to "public" as "informix";
grant  execute on procedure "informix".destroy (timeseries) to "public" as "informix";
grant  execute on function "informix".update (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".tscreate (lvarchar,datetime,integer,integer,integer,lvarchar,timeseriesmeta) to "public" as "informix";
grant  execute on function "informix".tscreate (lvarchar,datetime,integer,integer,lvarchar,timeseriesmeta,multiset) to "public" as "informix";
grant  execute on function "informix".tscreateirr (lvarchar,datetime,integer,integer,integer,lvarchar,timeseriesmeta) to "public" as "informix";
grant  execute on function "informix".tscreateirr (lvarchar,datetime,integer,integer,lvarchar,timeseriesmeta,multiset) to "public" as "informix";
grant  execute on function "informix".getmetadata (timeseries) to "public" as "informix";
grant  execute on function "informix".updmetadata (timeseries,timeseriesmeta) to "public" as "informix";
grant  execute on function "informix".getmetatypename (timeseries) to "public" as "informix";
grant  execute on function "informix".getindex (timeseries,datetime) to "public" as "informix";
grant  execute on function "informix".getstamp (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".getnelems (timeseries) to "public" as "informix";
grant  execute on function "informix".tscreate (lvarchar,datetime,integer,integer,integer,lvarchar) to "public" as "informix";
grant  execute on function "informix".tscreate (lvarchar,datetime,integer,integer,lvarchar,multiset) to "public" as "informix";
grant  execute on function "informix".tscreateirr (lvarchar,datetime,integer,integer,integer,lvarchar) to "public" as "informix";
grant  execute on function "informix".tscreateirr (lvarchar,datetime,integer,integer,lvarchar,multiset) to "public" as "informix";
grant  execute on function "informix".bulkload (timeseries,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".puttimeseries (timeseries,timeseries,integer) to "public" as "informix";
grant  execute on function "informix".getorigin (timeseries) to "public" as "informix";
grant  execute on function "informix".setorigin (timeseries,datetime) to "public" as "informix";
grant  execute on function "informix".getinterval (timeseries) to "public" as "informix";
grant  execute on function "informix".getcalendar (timeseries) to "public" as "informix";
grant  execute on function "informix".getcalendarname (timeseries) to "public" as "informix";
grant  execute on function "informix".getcontainername (timeseries) to "public" as "informix";
grant  execute on function "informix".instanceid (timeseries) to "public" as "informix";
grant  execute on function "informix".putnthelem (timeseries,row,integer,integer) to "public" as "informix";
grant  execute on function "informix".putelem (timeseries,row,integer) to "public" as "informix";
grant  execute on function "informix".putelemnodups (timeseries,row,integer) to "public" as "informix";
grant  execute on function "informix".putset (timeseries,multiset,integer) to "public" as "informix";
grant  execute on function "informix".inselem (timeseries,row,integer) to "public" as "informix";
grant  execute on function "informix".insset (timeseries,multiset,integer) to "public" as "informix";
grant  execute on function "informix".updelem (timeseries,row,integer) to "public" as "informix";
grant  execute on function "informix".updset (timeseries,multiset,integer) to "public" as "informix";
grant  execute on function "informix".delelem (timeseries,datetime,integer) to "public" as "informix";
grant  execute on function "informix".hideelem (timeseries,MULTISET(datetime year to fraction(5) not null),integer) to "public" as "informix";
grant  execute on function "informix".hideelem (timeseries,datetime,integer) to "public" as "informix";
grant  execute on function "informix".revealelem (timeseries,datetime) to "public" as "informix";
grant  execute on function "informix".revealelem (timeseries,MULTISET(datetime year to fraction(5) not null)) to "public" as "informix";
grant  execute on function "informix".delclip (timeseries,datetime,datetime,integer) to "public" as "informix";
grant  execute on function "informix".getnthelem (timeseries,integer,integer) to "public" as "informix";
grant  execute on function "informix".getelem (timeseries,datetime,integer) to "public" as "informix";
grant  execute on function "informix".getlastvalid (timeseries,datetime,integer) to "public" as "informix";
grant  execute on function "informix".getnextvalid (timeseries,datetime,integer) to "public" as "informix";
grant  execute on function "informix".getpreviousvalid (timeseries,datetime,integer) to "public" as "informix";
grant  execute on function "informix".getlastelem (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".getfirstelem (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".clip (timeseries,datetime,datetime) to "public" as "informix";
grant  execute on function "informix".clip (timeseries,datetime,datetime,integer) to "public" as "informix";
grant  execute on function "informix".clip (timeseries,datetime,integer) to "public" as "informix";
grant  execute on function "informix".clip (timeseries,integer,datetime) to "public" as "informix";
grant  execute on function "informix".clip (timeseries,datetime,integer,integer) to "public" as "informix";
grant  execute on function "informix".clip (timeseries,integer,datetime,integer) to "public" as "informix";
grant  execute on function "informix".clip (timeseries,integer,integer) to "public" as "informix";
grant  execute on function "informix".clip (timeseries,integer,integer,integer) to "public" as "informix";
grant  execute on function "informix".clipcount (timeseries,datetime,integer) to "public" as "informix";
grant  execute on function "informix".clipcount (timeseries,datetime,integer,integer) to "public" as "informix";
grant  execute on function "informix".clipgetcount (timeseries,datetime,datetime,integer) to "public" as "informix";
grant  execute on function "informix".lag (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".withinc (timeseries,datetime,lvarchar,integer,lvarchar) to "public" as "informix";
grant  execute on function "informix".withinr (timeseries,datetime,lvarchar,integer,lvarchar) to "public" as "informix";
grant  execute on function "informix".intersect (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (multiset) to "public" as "informix";
grant  execute on function "informix".intersect (datetime,datetime,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (datetime,datetime,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (datetime,datetime,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".intersect (datetime,datetime,multiset) to "public" as "informix";
grant  execute on function "informix".union (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (multiset) to "public" as "informix";
grant  execute on function "informix".union (datetime,datetime,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (datetime,datetime,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (datetime,datetime,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".union (datetime,datetime,multiset) to "public" as "informix";
grant  execute on function "informix".isregular (timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,datetime,datetime,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,datetime,datetime,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,datetime,datetime,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,datetime,datetime,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,datetime,datetime,multiset) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,datetime,datetime,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,datetime,datetime,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,datetime,datetime,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,datetime,datetime,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,datetime,datetime,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,datetime,datetime,multiset) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,multiset) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".apply (lvarchar,lvarchar,multiset) to "public" as "informix";
grant  execute on function "informix".setcontainername (timeseries,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsrunningavg (smallfloat,integer) to "public" as "informix";
grant  execute on function "informix".tsrunningavg (float,integer) to "public" as "informix";
grant  execute on function "informix".tsrunningsum (smallfloat,integer) to "public" as "informix";
grant  execute on function "informix".tsrunningsum (float,integer) to "public" as "informix";
grant  execute on function "informix".tsprevious (integer) to "public" as "informix";
grant  execute on function "informix".tsprevious (smallfloat) to "public" as "informix";
grant  execute on function "informix".tsprevious (float) to "public" as "informix";
grant  execute on function "informix".tsaddprevious (smallfloat) to "public" as "informix";
grant  execute on function "informix".tsaddprevious (float) to "public" as "informix";
grant  execute on function "informix".tsdecay (smallfloat,smallfloat,smallfloat) to "public" as "informix";
grant  execute on function "informix".tsdecay (float,float,float) to "public" as "informix";
grant  execute on function "informix".tscmp (smallfloat,smallfloat) to "public" as "informix";
grant  execute on function "informix".tscmp (float,float) to "public" as "informix";
grant  execute on function "informix".tsmakenullstamp () to "public" as "informix";
grant  execute on function "informix".applycalendar (timeseries,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".transpose (timeseries,datetime,datetime,integer) to "public" as "informix";
grant  execute on function "informix".aggregateby (lvarchar,lvarchar,timeseries,integer,datetime,datetime) to "public" as "informix";
grant  execute on function "informix".timeseriesbsapi () to "public" as "informix";
grant  execute on function "informix".timeseriesnextapi () to "public" as "informix";
grant  execute on function "informix".timeseriescoapi () to "public" as "informix";
grant  execute on function "informix".timeseriescsapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgcbnapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgcbnmapi () to "public" as "informix";
grant  execute on function "informix".timeseriesesapi () to "public" as "informix";
grant  execute on function "informix".timeseriesmakeapi () to "public" as "informix";
grant  execute on function "informix".tsupdmetaapi () to "public" as "informix";
grant  execute on function "informix".tsgetmetaapi () to "public" as "informix";
grant  execute on function "informix".timeseriesputleapi () to "public" as "informix";
grant  execute on function "informix".timeseriespneapi () to "public" as "informix";
grant  execute on function "informix".timeseriespeapi () to "public" as "informix";
grant  execute on function "informix".timeseriespendapi () to "public" as "informix";
grant  execute on function "informix".timeseriesieapi () to "public" as "informix";
grant  execute on function "informix".timeseriesueapi () to "public" as "informix";
grant  execute on function "informix".timeseriesdelapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgneapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgleapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgeapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgfeapi () to "public" as "informix";
grant  execute on function "informix".timeseriesnvapi () to "public" as "informix";
grant  execute on function "informix".timeseriespvapi () to "public" as "informix";
grant  execute on function "informix".timeserieslvapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgiapi () to "public" as "informix";
grant  execute on function "informix".timeseriesheapi () to "public" as "informix";
grant  execute on function "informix".timeseriesdeapi () to "public" as "informix";
grant  execute on function "informix".timeseriesmeapi () to "public" as "informix";
grant  execute on function "informix".timeseriesmebapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgnmapi () to "public" as "informix";
grant  execute on function "informix".timeseriesopenapi () to "public" as "informix";
grant  execute on function "informix".timeseriescloseapi () to "public" as "informix";
grant  execute on function "informix".timeseriescpapi () to "public" as "informix";
grant  execute on function "informix".timeseriestptapi () to "public" as "informix";
grant  execute on function "informix".timeseriesfreeapi () to "public" as "informix";
grant  execute on function "informix".timeseriesfrelapi () to "public" as "informix";
grant  execute on function "informix".timeseriescolidapi () to "public" as "informix";
grant  execute on function "informix".timeseriescnameapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgcnapi () to "public" as "informix";
grant  execute on function "informix".timeseriesclstapi () to "public" as "informix";
grant  execute on function "informix".timeseriesclndxapi () to "public" as "informix";
grant  execute on function "informix".timeseriesclrngapi () to "public" as "informix";
grant  execute on function "informix".timeseriesclrgnapi () to "public" as "informix";
grant  execute on function "informix".timeseriesamrapi () to "public" as "informix";
grant  execute on function "informix".timeseriesreapi () to "public" as "informix";
grant  execute on function "informix".timeseriestcmpapi () to "public" as "informix";
grant  execute on function "informix".timeseriesrteapi () to "public" as "informix";
grant  execute on function "informix".timeseriesetrapi () to "public" as "informix";
grant  execute on function "informix".timeseriesmewbapi () to "public" as "informix";
grant  execute on function "informix".timeseriescverapi (integer) to "public" as "informix";
grant  execute on function "informix".plus (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".plus (decimal,timeseries) to "public" as "informix";
grant  execute on function "informix".plus (timeseries,decimal) to "public" as "informix";
grant  execute on function "informix".plus (float,timeseries) to "public" as "informix";
grant  execute on function "informix".plus (timeseries,float) to "public" as "informix";
grant  execute on function "informix".plus (integer,timeseries) to "public" as "informix";
grant  execute on function "informix".plus (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".plus (money,timeseries) to "public" as "informix";
grant  execute on function "informix".plus (timeseries,money) to "public" as "informix";
grant  execute on function "informix".plus (smallfloat,timeseries) to "public" as "informix";
grant  execute on function "informix".plus (timeseries,smallfloat) to "public" as "informix";
grant  execute on function "informix".plus (smallint,timeseries) to "public" as "informix";
grant  execute on function "informix".plus (timeseries,smallint) to "public" as "informix";
grant  execute on function "informix".plus (row,timeseries) to "public" as "informix";
grant  execute on function "informix".plus (timeseries,row) to "public" as "informix";
grant  execute on function "informix".minus (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".minus (decimal,timeseries) to "public" as "informix";
grant  execute on function "informix".minus (timeseries,decimal) to "public" as "informix";
grant  execute on function "informix".minus (float,timeseries) to "public" as "informix";
grant  execute on function "informix".minus (timeseries,float) to "public" as "informix";
grant  execute on function "informix".minus (integer,timeseries) to "public" as "informix";
grant  execute on function "informix".minus (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".minus (money,timeseries) to "public" as "informix";
grant  execute on function "informix".minus (timeseries,money) to "public" as "informix";
grant  execute on function "informix".minus (smallfloat,timeseries) to "public" as "informix";
grant  execute on function "informix".minus (timeseries,smallfloat) to "public" as "informix";
grant  execute on function "informix".minus (smallint,timeseries) to "public" as "informix";
grant  execute on function "informix".minus (timeseries,smallint) to "public" as "informix";
grant  execute on function "informix".minus (row,timeseries) to "public" as "informix";
grant  execute on function "informix".minus (timeseries,row) to "public" as "informix";
grant  execute on function "informix".times (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".times (decimal,timeseries) to "public" as "informix";
grant  execute on function "informix".times (timeseries,decimal) to "public" as "informix";
grant  execute on function "informix".times (float,timeseries) to "public" as "informix";
grant  execute on function "informix".times (timeseries,float) to "public" as "informix";
grant  execute on function "informix".times (integer,timeseries) to "public" as "informix";
grant  execute on function "informix".times (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".times (money,timeseries) to "public" as "informix";
grant  execute on function "informix".times (timeseries,money) to "public" as "informix";
grant  execute on function "informix".times (smallfloat,timeseries) to "public" as "informix";
grant  execute on function "informix".times (timeseries,smallfloat) to "public" as "informix";
grant  execute on function "informix".times (smallint,timeseries) to "public" as "informix";
grant  execute on function "informix".times (timeseries,smallint) to "public" as "informix";
grant  execute on function "informix".times (row,timeseries) to "public" as "informix";
grant  execute on function "informix".times (timeseries,row) to "public" as "informix";
grant  execute on function "informix".mod (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".mod (decimal,timeseries) to "public" as "informix";
grant  execute on function "informix".mod (timeseries,decimal) to "public" as "informix";
grant  execute on function "informix".mod (float,timeseries) to "public" as "informix";
grant  execute on function "informix".mod (timeseries,float) to "public" as "informix";
grant  execute on function "informix".mod (integer,timeseries) to "public" as "informix";
grant  execute on function "informix".mod (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".mod (money,timeseries) to "public" as "informix";
grant  execute on function "informix".mod (timeseries,money) to "public" as "informix";
grant  execute on function "informix".mod (smallfloat,timeseries) to "public" as "informix";
grant  execute on function "informix".mod (timeseries,smallfloat) to "public" as "informix";
grant  execute on function "informix".mod (smallint,timeseries) to "public" as "informix";
grant  execute on function "informix".mod (timeseries,smallint) to "public" as "informix";
grant  execute on function "informix".mod (row,timeseries) to "public" as "informix";
grant  execute on function "informix".mod (timeseries,row) to "public" as "informix";
grant  execute on function "informix".divide (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".divide (decimal,timeseries) to "public" as "informix";
grant  execute on function "informix".divide (timeseries,decimal) to "public" as "informix";
grant  execute on function "informix".divide (float,timeseries) to "public" as "informix";
grant  execute on function "informix".divide (timeseries,float) to "public" as "informix";
grant  execute on function "informix".divide (integer,timeseries) to "public" as "informix";
grant  execute on function "informix".divide (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".divide (money,timeseries) to "public" as "informix";
grant  execute on function "informix".divide (timeseries,money) to "public" as "informix";
grant  execute on function "informix".divide (smallfloat,timeseries) to "public" as "informix";
grant  execute on function "informix".divide (timeseries,smallfloat) to "public" as "informix";
grant  execute on function "informix".divide (smallint,timeseries) to "public" as "informix";
grant  execute on function "informix".divide (timeseries,smallint) to "public" as "informix";
grant  execute on function "informix".divide (row,timeseries) to "public" as "informix";
grant  execute on function "informix".divide (timeseries,row) to "public" as "informix";
grant  execute on function "informix".pow (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".pow (decimal,timeseries) to "public" as "informix";
grant  execute on function "informix".pow (float,timeseries) to "public" as "informix";
grant  execute on function "informix".pow (timeseries,float) to "public" as "informix";
grant  execute on function "informix".pow (integer,timeseries) to "public" as "informix";
grant  execute on function "informix".pow (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".pow (money,timeseries) to "public" as "informix";
grant  execute on function "informix".pow (timeseries,money) to "public" as "informix";
grant  execute on function "informix".pow (smallfloat,timeseries) to "public" as "informix";
grant  execute on function "informix".pow (timeseries,smallfloat) to "public" as "informix";
grant  execute on function "informix".pow (smallint,timeseries) to "public" as "informix";
grant  execute on function "informix".pow (timeseries,smallint) to "public" as "informix";
grant  execute on function "informix".pow (row,timeseries) to "public" as "informix";
grant  execute on function "informix".pow (timeseries,row) to "public" as "informix";
grant  execute on function "informix".root (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".root (decimal,timeseries) to "public" as "informix";
grant  execute on function "informix".root (timeseries,decimal) to "public" as "informix";
grant  execute on function "informix".root (float,timeseries) to "public" as "informix";
grant  execute on function "informix".root (timeseries,float) to "public" as "informix";
grant  execute on function "informix".root (integer,timeseries) to "public" as "informix";
grant  execute on function "informix".root (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".root (money,timeseries) to "public" as "informix";
grant  execute on function "informix".root (timeseries,money) to "public" as "informix";
grant  execute on function "informix".root (smallfloat,timeseries) to "public" as "informix";
grant  execute on function "informix".root (timeseries,smallfloat) to "public" as "informix";
grant  execute on function "informix".root (smallint,timeseries) to "public" as "informix";
grant  execute on function "informix".root (timeseries,smallint) to "public" as "informix";
grant  execute on function "informix".root (row,timeseries) to "public" as "informix";
grant  execute on function "informix".root (timeseries,row) to "public" as "informix";
grant  execute on function "informix".atan2 (timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".atan2 (decimal,timeseries) to "public" as "informix";
grant  execute on function "informix".atan2 (timeseries,decimal) to "public" as "informix";
grant  execute on function "informix".atan2 (float,timeseries) to "public" as "informix";
grant  execute on function "informix".atan2 (timeseries,float) to "public" as "informix";
grant  execute on function "informix".atan2 (integer,timeseries) to "public" as "informix";
grant  execute on function "informix".atan2 (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".atan2 (money,timeseries) to "public" as "informix";
grant  execute on function "informix".atan2 (smallfloat,timeseries) to "public" as "informix";
grant  execute on function "informix".atan2 (timeseries,smallfloat) to "public" as "informix";
grant  execute on function "informix".atan2 (smallint,timeseries) to "public" as "informix";
grant  execute on function "informix".atan2 (timeseries,smallint) to "public" as "informix";
grant  execute on function "informix".atan2 (row,timeseries) to "public" as "informix";
grant  execute on function "informix".atan2 (timeseries,row) to "public" as "informix";
grant  execute on function "informix".negate (timeseries) to "public" as "informix";
grant  execute on function "informix".positive (timeseries) to "public" as "informix";
grant  execute on function "informix".abs (timeseries) to "public" as "informix";
grant  execute on function "informix".sqrt (timeseries) to "public" as "informix";
grant  execute on function "informix".exp (timeseries) to "public" as "informix";
grant  execute on function "informix".logn (timeseries) to "public" as "informix";
grant  execute on function "informix".log10 (timeseries) to "public" as "informix";
grant  execute on function "informix".cos (timeseries) to "public" as "informix";
grant  execute on function "informix".sin (timeseries) to "public" as "informix";
grant  execute on function "informix".tan (timeseries) to "public" as "informix";
grant  execute on function "informix".asin (timeseries) to "public" as "informix";
grant  execute on function "informix".acos (timeseries) to "public" as "informix";
grant  execute on function "informix".atan (timeseries) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,timeseries,timeseries) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,decimal,timeseries) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,timeseries,decimal) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,float,timeseries) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,timeseries,float) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,integer,timeseries) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,timeseries,integer) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,money,timeseries) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,timeseries,money) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,smallfloat,timeseries) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,timeseries,smallfloat) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,smallint,timeseries) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,timeseries,smallint) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,int8,timeseries) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,timeseries,int8) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,row,timeseries) to "public" as "informix";
grant  execute on function "informix".applybinarytsop (lvarchar,timeseries,row) to "public" as "informix";
grant  execute on function "informix".applyunarytsop (lvarchar,timeseries) to "public" as "informix";
grant  execute on function "informix".applyoptotsset (lvarchar,multiset) to "public" as "informix";
grant  execute on function "informix".round (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".trunc (timeseries,integer) to "public" as "informix";
grant  execute on procedure "informix".tscreatevirtualtab (lvarchar,lvarchar,integer,lvarchar) to "public" as "informix";
grant  execute on function "informix".tssettracelevel (lvarchar) to "public" as "informix";
grant  execute on function "informix".tssettracefile (lvarchar) to "public" as "informix";
grant  execute on function "informix".calstartdate (lvarchar) to "public" as "informix";
grant  execute on function "informix".calpattstartdate (lvarchar) to "public" as "informix";
grant  execute on function "informix".timeseriessdapi () to "public" as "informix";
grant  execute on function "informix".timeseriespsdapi () to "public" as "informix";
grant  execute on function "informix".getthreshold (timeseries) to "public" as "informix";
grant  execute on procedure "informix".tscreatevirtualtab (lvarchar,lvarchar,lvarchar,integer,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsrunningvar (float,integer) to "public" as "informix";
grant  execute on function "informix".tsrunningvar (smallfloat,integer) to "public" as "informix";
grant  execute on function "informix".tsrunningmed (float,integer) to "public" as "informix";
grant  execute on function "informix".tsrunningmed (smallfloat,integer) to "public" as "informix";
grant  execute on function "informix".tsrunningcor (float,float,integer) to "public" as "informix";
grant  execute on function "informix".tsrunningcor (smallfloat,smallfloat,integer) to "public" as "informix";
grant  execute on function "informix".timeseriesrelease () to "public" as "informix";
grant  execute on function "informix".deltrim (timeseries,datetime,datetime,integer) to "public" as "informix";
grant  execute on function "informix".getlastnonnull (timeseries,datetime,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".timeseriesgnnapi () to "public" as "informix";
grant  execute on function "informix".getnextnonnull (timeseries,datetime,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".elemishidden (timeseries,datetime) to "public" as "informix";
grant  execute on function "informix".elemishidden (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".timeseriesplusapi () to "public" as "informix";
grant  execute on function "informix".timeseriesminapi () to "public" as "informix";
grant  execute on function "informix".timeseriesdiffapi () to "public" as "informix";
grant  execute on function "informix".timeseriesceapi () to "public" as "informix";
grant  execute on function "informix".getclosestelem (timeseries,datetime,lvarchar,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".hiderange (timeseries,datetime,datetime,integer) to "public" as "informix";
grant  execute on function "informix".revealrange (timeseries,datetime,datetime) to "public" as "informix";
grant  execute on function "informix".findhidden (timeseries,datetime,datetime) to "public" as "informix";
grant  execute on function "informix".aggregaterange (lvarchar,timeseries,integer,datetime,datetime) to "public" as "informix";
grant  execute on function "informix".transpose (lvarchar,row,datetime,datetime,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".tsjavadelete (timeseries,datetime) to "public" as "informix";
grant  execute on function "informix".tsjavaupdate (timeseries,row) to "public" as "informix";
grant  execute on function "informix".tsjavainsert (timeseries,row) to "public" as "informix";
grant  execute on function "informix".elemisnull (timeseries,datetime) to "public" as "informix";
grant  execute on function "informix".elemisnull (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".timeseriesamciapi () to "public" as "informix";
grant  execute on function "informix".timeseriesamcynapi () to "public" as "informix";
grant  execute on function "informix".timeseriesameiapi () to "public" as "informix";
grant  execute on function "informix".timeseriesammeapi () to "public" as "informix";
grant  execute on function "informix".timeseriesamwapi () to "public" as "informix";
grant  execute on function "informix".timeseriesamgedapi () to "public" as "informix";
grant  execute on function "informix".timeseriesametrapi () to "public" as "informix";
grant  execute on function "informix".timeseriesamoapi () to "public" as "informix";
grant  execute on function "informix".timeseriesamcapi () to "public" as "informix";
grant  execute on function "informix".timeseriesamfedapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgsapi () to "public" as "informix";
grant  execute on function "informix".timeseriescwtapi () to "public" as "informix";
grant  execute on function "informix".timeseriesvchapi () to "public" as "informix";
grant  execute on function "informix".timeseriesgnhapi () to "public" as "informix";
grant  execute on function "informix".update (calendar,calendar) to "public" as "informix";
grant  execute on function "informix".deepcopy (timeseries) to "public" as "informix";
grant  execute on function "informix".tsusingdeepcopy () to "public" as "informix";
grant  execute on function "informix".tsgetsubtype (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsupgrade_401xc1_401xc4 (timeseries) to "public" as "informix";
grant  execute on function "informix".tstoxml (lvarchar,lvarchar,timeseries,integer) to "public" as "informix";
grant  execute on function "informix".tspartitiondescgetdbspace (tspartitiondesc_t) to "public" as "informix";
grant  execute on procedure "informix".tscontainersetpool (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".tscontainerpoolroundrobin (lvarchar,lvarchar,lvarchar,integer,lvarchar) to "public" as "informix";
grant  execute on procedure "informix".tscreateexpressionvirtualtab (lvarchar,lvarchar,lvarchar,lvarchar,integer,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsvariableget (lvarchar) to "public" as "informix";
grant  execute on function "informix".tsvariableset (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsvariableenv (lvarchar) to "public" as "informix";
grant  execute on function "informix".tsvariableunset (lvarchar) to "public" as "informix";
grant  execute on function "informix".tsvariablesetvti (datetime,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsvariableenvclear (lvarchar) to "public" as "informix";
grant  execute on function "informix".tsvariablesubstitute (lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsexpressionsql (lvarchar,datetime,datetime,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsbinload_init (varchar,varchar,integer,varchar,varchar,lvarchar) to "public" as "informix";
grant  execute on procedure "informix".tsbinload_shutdown (lvarchar) to "public" as "informix";
grant  execute on function "informix".tsbinload_put (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsbinload_flush (lvarchar,integer,integer) to "public" as "informix";
grant  execute on function "informix".tsbinload_put (lvarchar,clob) to "public" as "informix";
grant  execute on function "informix".tsbinload_status (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".tsbinload_sessionstatus (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".tsbinload_setlogmode (lvarchar,integer,integer,varchar) to "public" as "informix";
grant  execute on function "informix".tsbinload_getlogmessage (lvarchar) to "public" as "informix";
grant  execute on function "informix".tsbinload_release () to "public" as "informix";
grant  execute on function "informix".tsbinload_sessionclose (lvarchar) to "public" as "informix";
grant  execute on function "informix".tsbinload_init (varchar,varchar) to "public" as "informix";
grant  execute on function "informix".tsbinload_init (varchar,varchar,varchar) to "public" as "informix";
grant  execute on function "informix".tsbinload_init (varchar,varchar,varchar,varchar) to "public" as "informix";
grant  execute on function "informix".tsbinload_setlogmode (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".tsrollup_tracing (lvarchar,integer,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsbinload_getkeycontainer (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".delrange (timeseries,datetime,datetime,integer) to "public" as "informix";
grant  execute on function "informix".nullcleanup (timeseries,datetime,datetime,integer) to "public" as "informix";
grant  execute on function "informix".partitionexport (tspartitiondesc_t) to "public" as "informix";
grant  execute on function "informix".partitionimport (impexp) to "public" as "informix";
grant  execute on function "informix".statetolist (timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_init (timeseries) to "public" as "informix";
grant  execute on function "informix".ts_agg_iter (timeseriesaggstate,timeseries) to "public" as "informix";
grant  execute on function "informix".ts_agg_combine (timeseriesaggstate,timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_final (timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_colnum_init (timeseries,integer) to "public" as "informix";
grant  execute on function "informix".ts_agg_colnum_iter (timeseriesaggstate,timeseries) to "public" as "informix";
grant  execute on function "informix".ts_agg_colnum_comb (timeseriesaggstate,timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_colnum_fin (timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_colnam_init (timeseries,lvarchar) to "public" as "informix";
grant  execute on function "informix".ts_agg_colnam_iter (timeseriesaggstate,timeseries) to "public" as "informix";
grant  execute on function "informix".ts_agg_colnam_comb (timeseriesaggstate,timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_colnam_fin (timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_row_init (row) to "public" as "informix";
grant  execute on function "informix".ts_agg_row_iter (timeseriesaggstate,row) to "public" as "informix";
grant  execute on function "informix".ts_agg_row_comb (timeseriesaggstate,timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_row_fin (timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_rownum_init (row,integer) to "public" as "informix";
grant  execute on function "informix".ts_agg_rownum_iter (timeseriesaggstate,row) to "public" as "informix";
grant  execute on function "informix".ts_agg_rownum_comb (timeseriesaggstate,timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_rownum_fin (timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_rownam_init (row,lvarchar) to "public" as "informix";
grant  execute on function "informix".ts_agg_rownam_iter (timeseriesaggstate,row) to "public" as "informix";
grant  execute on function "informix".ts_agg_rownam_comb (timeseriesaggstate,timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".ts_agg_rownam_fin (timeseriesaggstate) to "public" as "informix";
grant  execute on function "informix".tsrollup_init (timeseries,lvarchar) to "public" as "informix";
grant  execute on function "informix".tsrollup_iter (tsrollup_t,timeseries) to "public" as "informix";
grant  execute on function "informix".tsrollup_combine (tsrollup_t,tsrollup_t) to "public" as "informix";
grant  execute on function "informix".tsrollup_final (tsrollup_t) to "public" as "informix";
grant  execute on procedure "informix".se_hdrlogreq (lvarchar) to "public" as "informix";
grant  execute on procedure "informix".se_hdrlogreq (integer,lvarchar) to "public" as "informix";
grant  execute on function "informix".se_testsbspace (varchar) to "public" as "informix";
grant  execute on procedure "informix".se_sprefbeforetrig () to "public" as "informix";
grant  execute on procedure "informix".se_sprefaftertrig () to "public" as "informix";
grant  execute on function "informix".se_metadatain (lvarchar) to "public" as "informix";
grant  execute on function "informix".se_metadataout (se_metadata) to "public" as "informix";
grant  execute on function "informix".se_metadatasend (se_metadata) to "public" as "informix";
grant  execute on function "informix".se_metadatarecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".se_metadataimpt (impexp) to "public" as "informix";
grant  execute on function "informix".se_metadataexpt (se_metadata) to "public" as "informix";
grant  execute on function "informix".se_metadataimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".se_metadataexpb (se_metadata) to "public" as "informix";
grant  execute on procedure "informix".destroy (se_metadata) to "public" as "informix";
grant  execute on function "informix".lohandles (se_metadata) to "public" as "informix";
grant  execute on function "informix".se_metadatadump (integer) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_geometry) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_curve) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_multicurve) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_surface) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_multisurface) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_point) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_multipoint) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_linestring) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_polygon) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".deepcopy (st_geomcollection) to "public" as "informix";
grant  execute on function "informix".assign (se_metadata) to "public" as "informix";
grant  execute on function "informix".se_metadataprep () to "public" as "informix";
grant  execute on procedure "informix".se_metadatainitonsec (se_metadata) to "public" as "informix";
grant  execute on procedure "informix".se_metadatainitfromlo (lvarchar) to "public" as "informix";
grant  execute on procedure "informix".se_metadatadestroylo (lvarchar) to "public" as "informix";
grant  execute on function "informix".se_metadatainit () to "public" as "informix";
grant  execute on function "informix".se_mifunc_check (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_geomin (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_geomout (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_geomsend (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_geomrecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_geomimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_geomexpt (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_geomimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_geomexpb (st_geometry) to "public" as "informix";
grant  execute on function "informix".assign (st_geometry) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_geometry) to "public" as "informix";
grant  execute on function "informix".lohandles (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_geomfromsde (lvarchar,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_geomfromshape (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_geomfromtext (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_geomfromwkb (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_shapetosql (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_wkttosql (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_wkbtosql (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_pointin (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_pointout (st_point) to "public" as "informix";
grant  execute on function "informix".st_pointsend (st_point) to "public" as "informix";
grant  execute on function "informix".st_pointrecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_pointimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_pointexpt (st_point) to "public" as "informix";
grant  execute on function "informix".st_pointimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_pointexpb (st_point) to "public" as "informix";
grant  execute on function "informix".assign (st_point) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_point) to "public" as "informix";
grant  execute on function "informix".lohandles (st_point) to "public" as "informix";
grant  execute on function "informix".st_point (float,float,integer) to "public" as "informix";
grant  execute on function "informix".se_pointfromsde (lvarchar,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_pointfromshape (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_pointfromtext (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_pointfromwkb (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_m (st_point) to "public" as "informix";
grant  execute on function "informix".st_x (st_point) to "public" as "informix";
grant  execute on function "informix".st_y (st_point) to "public" as "informix";
grant  execute on function "informix".se_z (st_point) to "public" as "informix";
grant  execute on function "informix".st_polyin (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_polyout (st_polygon) to "public" as "informix";
grant  execute on function "informix".st_polysend (st_polygon) to "public" as "informix";
grant  execute on function "informix".st_polyrecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_polyimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_polyexpt (st_polygon) to "public" as "informix";
grant  execute on function "informix".st_polyimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_polyexpb (st_polygon) to "public" as "informix";
grant  execute on function "informix".assign (st_polygon) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_polygon) to "public" as "informix";
grant  execute on function "informix".lohandles (st_polygon) to "public" as "informix";
grant  execute on function "informix".se_polyfromsde (lvarchar,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_polyfromshape (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_polyfromtext (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_polyfromwkb (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_polygon (st_linestring) to "public" as "informix";
grant  execute on function "informix".st_exteriorring (st_polygon) to "public" as "informix";
grant  execute on function "informix".st_interiorringn (st_polygon,integer) to "public" as "informix";
grant  execute on function "informix".st_numinteriorring (st_polygon) to "public" as "informix";
grant  execute on function "informix".st_linein (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_lineout (st_linestring) to "public" as "informix";
grant  execute on function "informix".st_linesend (st_linestring) to "public" as "informix";
grant  execute on function "informix".st_linerecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_lineimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_lineexpt (st_linestring) to "public" as "informix";
grant  execute on function "informix".st_lineimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_lineexpb (st_linestring) to "public" as "informix";
grant  execute on function "informix".assign (st_linestring) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_linestring) to "public" as "informix";
grant  execute on function "informix".lohandles (st_linestring) to "public" as "informix";
grant  execute on function "informix".se_linefromsde (lvarchar,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_linefromshape (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_linefromtext (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_linefromwkb (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_length (st_curve) to "public" as "informix";
grant  execute on function "informix".st_pointn (st_linestring,integer) to "public" as "informix";
grant  execute on function "informix".se_midpoint (st_linestring) to "public" as "informix";
grant  execute on function "informix".st_mlinein (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_mlineout (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".st_mlinesend (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".st_mlinerecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_mlineimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_mlineexpt (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".st_mlineimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_mlineexpb (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".assign (st_multilinestring) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".lohandles (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".se_mlinefromsde (lvarchar,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_mlinefromshape (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mlinefromtext (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mlinefromwkb (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_length (st_multicurve) to "public" as "informix";
grant  execute on function "informix".st_mpointin (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_mpointout (st_multipoint) to "public" as "informix";
grant  execute on function "informix".st_mpointsend (st_multipoint) to "public" as "informix";
grant  execute on function "informix".st_mpointrecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_mpointimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_mpointexpt (st_multipoint) to "public" as "informix";
grant  execute on function "informix".st_mpointimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_mpointexpb (st_multipoint) to "public" as "informix";
grant  execute on function "informix".assign (st_multipoint) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_multipoint) to "public" as "informix";
grant  execute on function "informix".lohandles (st_multipoint) to "public" as "informix";
grant  execute on function "informix".se_mpointfromsde (lvarchar,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_mpointfromshape (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mpointfromtext (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mpointfromwkb (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mpolyin (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_mpolyout (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".st_mpolysend (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".st_mpolyrecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_mpolyimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_mpolyexpt (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".st_mpolyimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_mpolyexpb (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".assign (st_multipolygon) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".lohandles (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".se_mpolyfromsde (lvarchar,lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_mpolyfromshape (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mpolyfromtext (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mpolyfromwkb (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_surfacein (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_surfaceout (st_surface) to "public" as "informix";
grant  execute on function "informix".st_surfacesend (st_surface) to "public" as "informix";
grant  execute on function "informix".st_surfacerecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_surfaceimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_surfaceexpt (st_surface) to "public" as "informix";
grant  execute on function "informix".st_surfaceimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_surfaceexpb (st_surface) to "public" as "informix";
grant  execute on function "informix".assign (st_surface) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_surface) to "public" as "informix";
grant  execute on function "informix".lohandles (st_surface) to "public" as "informix";
grant  execute on function "informix".st_area (st_surface) to "public" as "informix";
grant  execute on function "informix".st_centroid (st_surface) to "public" as "informix";
grant  execute on function "informix".st_perimeter (st_surface) to "public" as "informix";
grant  execute on function "informix".st_pointonsurface (st_surface) to "public" as "informix";
grant  execute on function "informix".st_msurfacein (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_msurfaceout (st_multisurface) to "public" as "informix";
grant  execute on function "informix".st_msurfacesend (st_multisurface) to "public" as "informix";
grant  execute on function "informix".st_msurfacerecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_msurfaceimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_msurfaceexpt (st_multisurface) to "public" as "informix";
grant  execute on function "informix".st_msurfaceimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_msurfaceexpb (st_multisurface) to "public" as "informix";
grant  execute on function "informix".assign (st_multisurface) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_multisurface) to "public" as "informix";
grant  execute on function "informix".lohandles (st_multisurface) to "public" as "informix";
grant  execute on function "informix".st_area (st_multisurface) to "public" as "informix";
grant  execute on function "informix".st_centroid (st_multisurface) to "public" as "informix";
grant  execute on function "informix".st_perimeter (st_multisurface) to "public" as "informix";
grant  execute on function "informix".st_pointonsurface (st_multisurface) to "public" as "informix";
grant  execute on function "informix".st_curvein (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_curveout (st_curve) to "public" as "informix";
grant  execute on function "informix".st_curvesend (st_curve) to "public" as "informix";
grant  execute on function "informix".st_curverecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_curveimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_curveexpt (st_curve) to "public" as "informix";
grant  execute on function "informix".st_curveimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_curveexpb (st_curve) to "public" as "informix";
grant  execute on function "informix".assign (st_curve) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_curve) to "public" as "informix";
grant  execute on function "informix".lohandles (st_curve) to "public" as "informix";
grant  execute on function "informix".st_endpoint (st_curve) to "public" as "informix";
grant  execute on function "informix".st_isclosed (st_curve) to "public" as "informix";
grant  execute on function "informix".st_isring (st_curve) to "public" as "informix";
grant  execute on function "informix".st_startpoint (st_curve) to "public" as "informix";
grant  execute on function "informix".st_mcurvein (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_mcurveout (st_multicurve) to "public" as "informix";
grant  execute on function "informix".st_mcurvesend (st_multicurve) to "public" as "informix";
grant  execute on function "informix".st_mcurverecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_mcurveimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_mcurveexpt (st_multicurve) to "public" as "informix";
grant  execute on function "informix".st_mcurveimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_mcurveexpb (st_multicurve) to "public" as "informix";
grant  execute on function "informix".assign (st_multicurve) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_multicurve) to "public" as "informix";
grant  execute on function "informix".lohandles (st_multicurve) to "public" as "informix";
grant  execute on function "informix".st_isclosed (st_multicurve) to "public" as "informix";
grant  execute on function "informix".st_geomcollin (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_geomcollout (st_geomcollection) to "public" as "informix";
grant  execute on function "informix".st_geomcollsend (st_geomcollection) to "public" as "informix";
grant  execute on function "informix".st_geomcollrecv (sendrecv) to "public" as "informix";
grant  execute on function "informix".st_geomcollimpt (impexp) to "public" as "informix";
grant  execute on function "informix".st_geomcollexpt (st_geomcollection) to "public" as "informix";
grant  execute on function "informix".st_geomcollimpb (impexpbin) to "public" as "informix";
grant  execute on function "informix".st_geomcollexpb (st_geomcollection) to "public" as "informix";
grant  execute on function "informix".assign (st_geomcollection) to "public" as "informix";
grant  execute on procedure "informix".destroy (st_geomcollection) to "public" as "informix";
grant  execute on function "informix".lohandles (st_geomcollection) to "public" as "informix";
grant  execute on function "informix".st_numgeometries (st_geomcollection) to "public" as "informix";
grant  execute on function "informix".st_geometryn (st_geomcollection,integer) to "public" as "informix";
grant  execute on function "informix".compare (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".notequal (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".se_anno_text (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_area (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_asbinary (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_astext (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_asshape (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_assde (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_boundary (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_buffer (st_geometry,float) to "public" as "informix";
grant  execute on function "informix".st_convexhull (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_coorddim (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_difference (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_dimension (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_disjoint (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_distance (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_envelope (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_generalize (st_geometry,float) to "public" as "informix";
grant  execute on function "informix".st_geometrytype (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_intersection (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".se_is3d (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_isempty (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_ismeasured (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_issimple (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_isvalid (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_length (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_locatealong (st_geometry,float) to "public" as "informix";
grant  execute on function "informix".se_locatebetween (st_geometry,float,float) to "public" as "informix";
grant  execute on function "informix".se_mmax (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_mmin (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_numpoints (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_relate (st_geometry,st_geometry,lvarchar) to "public" as "informix";
grant  execute on function "informix".se_sdeentity (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_spatialkey (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_srid (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_srid_authority (integer) to "public" as "informix";
grant  execute on function "informix".st_symdifference (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_union (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_transform (st_geometry,integer) to "public" as "informix";
grant  execute on function "informix".se_xmax (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_xmin (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_ymax (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_ymin (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_zmax (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_zmin (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_overlaps (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_equals (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_contains (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_within (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".se_envelopesintersect (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_touches (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_crosses (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_intersects (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_orderingequals (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".se_nearest (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".se_nearest (st_geometry,st_geometry,integer) to "public" as "informix";
grant  execute on function "informix".se_nearestbbox (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".se_nearestbbox (st_geometry,st_geometry,integer) to "public" as "informix";
grant  execute on function "informix".equal (st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".rtunion (st_geometry,st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".rtunion (st_curve,st_curve,st_curve) to "public" as "informix";
grant  execute on function "informix".rtunion (st_geomcollection,st_geomcollection,st_geomcollection) to "public" as "informix";
grant  execute on function "informix".rtunion (st_linestring,st_linestring,st_linestring) to "public" as "informix";
grant  execute on function "informix".rtunion (st_multicurve,st_multicurve,st_multicurve) to "public" as "informix";
grant  execute on function "informix".rtunion (st_multilinestring,st_multilinestring,st_multilinestring) to "public" as "informix";
grant  execute on function "informix".rtunion (st_multipoint,st_multipoint,st_multipoint) to "public" as "informix";
grant  execute on function "informix".rtunion (st_multipolygon,st_multipolygon,st_multipolygon) to "public" as "informix";
grant  execute on function "informix".rtunion (st_multisurface,st_multisurface,st_multisurface) to "public" as "informix";
grant  execute on function "informix".rtunion (st_point,st_point,st_point) to "public" as "informix";
grant  execute on function "informix".rtunion (st_polygon,st_polygon,st_polygon) to "public" as "informix";
grant  execute on function "informix".rtunion (st_surface,st_surface,st_surface) to "public" as "informix";
grant  execute on function "informix".rtsize (st_geometry,float) to "public" as "informix";
grant  execute on function "informix".rtinter (st_geometry,st_geometry,st_geometry) to "public" as "informix";
grant  execute on function "informix".rtsfcbits (st_geometry,pointer) to "public" as "informix";
grant  execute on function "informix".rtobjlength (st_geometry,pointer) to "public" as "informix";
grant  execute on function "informix".rtsfcvalue (st_geometry,integer,pointer) to "public" as "informix";
grant  execute on function "informix".rtsetunion (st_geometry,integer,pointer) to "public" as "informix";
grant  execute on function "informix".rtreeinfo (st_geometry,pointer,pointer,pointer) to "public" as "informix";
grant  execute on function "informix".se_release () to "public" as "informix";
grant  execute on function "informix".se_initsrid (integer) to "public" as "informix";
grant  execute on function "informix".se_trace (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_refcount (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_sbspace (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_createsrid (float,float,float,float,varchar) to "public" as "informix";
grant  execute on function "informix".se_createsrtext (integer) to "public" as "informix";
grant  execute on function "informix".se_udtmigrate (pointer) to "public" as "informix";
grant  execute on function "informix".se_inrowsize (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_outofrowsize (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_totalsize (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_instr (lvarchar,char) to "public" as "informix";
grant  execute on function "informix".se_stringcat (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".se_tochar (float) to "public" as "informix";
grant  execute on function "informix".se_tonumber (lvarchar) to "public" as "informix";
grant  execute on function "informix".se_rtrim (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".se_ltrim (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".se_lineage_delete (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_lineage_insert (lvarchar,integer,char) to "public" as "informix";
grant  execute on function "informix".se_lineage_update (lvarchar,integer,char) to "public" as "informix";
grant  execute on function "informix".se_lineage_exists (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_dissolve_init (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_dissolve_iter (pointer,st_geometry) to "public" as "informix";
grant  execute on function "informix".se_dissolve_combine (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".se_dissolve_final (pointer) to "public" as "informix";
grant  execute on function "informix".se_boundingbox (varchar,varchar) to "public" as "informix";
grant  execute on function "informix".se_askml (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_askml (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_askml (st_geometry,lvarchar) to "public" as "informix";
grant  execute on function "informix".se_envelopeaskml (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_geomfromkml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_geomfromkml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_pointfromkml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_pointfromkml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_linefromkml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_linefromkml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_polyfromkml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_polyfromkml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mpointfromkml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_mpointfromkml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mlinefromkml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_mlinefromkml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mpolyfromkml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_mpolyfromkml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_envelopefromkml (lvarchar) to "public" as "informix";
grant  execute on function "informix".se_envelopefromkml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".wfsdesckmltype (st_point) to "public" as "informix";
grant  execute on function "informix".wfsdesckmltype (st_linestring) to "public" as "informix";
grant  execute on function "informix".wfsdesckmltype (st_polygon) to "public" as "informix";
grant  execute on function "informix".wfsdesckmltype (st_multipoint) to "public" as "informix";
grant  execute on function "informix".wfsdesckmltype (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".wfsdesckmltype (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".wfsreadkmltype (st_point) to "public" as "informix";
grant  execute on function "informix".wfsreadkmltype (st_linestring) to "public" as "informix";
grant  execute on function "informix".wfsreadkmltype (st_polygon) to "public" as "informix";
grant  execute on function "informix".wfsreadkmltype (st_multipoint) to "public" as "informix";
grant  execute on function "informix".wfsreadkmltype (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".wfsreadkmltype (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".wfswritekmltype (st_point) to "public" as "informix";
grant  execute on function "informix".wfswritekmltype (st_linestring) to "public" as "informix";
grant  execute on function "informix".wfswritekmltype (st_polygon) to "public" as "informix";
grant  execute on function "informix".wfswritekmltype (st_multipoint) to "public" as "informix";
grant  execute on function "informix".wfswritekmltype (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".wfswritekmltype (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".se_asgml (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_asgml (st_geometry) to "public" as "informix";
grant  execute on function "informix".st_asgml (st_geometry,integer) to "public" as "informix";
grant  execute on function "informix".se_envelopeasgml (st_geometry) to "public" as "informix";
grant  execute on function "informix".se_envelopeasgml (st_geometry,integer) to "public" as "informix";
grant  execute on function "informix".st_geomfromgml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_geomfromgml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_pointfromgml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_pointfromgml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_linefromgml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_linefromgml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_polyfromgml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_polyfromgml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mpointfromgml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_mpointfromgml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mlinefromgml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_mlinefromgml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".st_mpolyfromgml (lvarchar) to "public" as "informix";
grant  execute on function "informix".st_mpolyfromgml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".se_envelopefromgml (lvarchar) to "public" as "informix";
grant  execute on function "informix".se_envelopefromgml (lvarchar,integer) to "public" as "informix";
grant  execute on function "informix".wfsdescschematype (st_point) to "public" as "informix";
grant  execute on function "informix".wfsdescschematype (st_linestring) to "public" as "informix";
grant  execute on function "informix".wfsdescschematype (st_polygon) to "public" as "informix";
grant  execute on function "informix".wfsdescschematype (st_multipoint) to "public" as "informix";
grant  execute on function "informix".wfsdescschematype (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".wfsdescschematype (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".wfsdescgml2type (st_point) to "public" as "informix";
grant  execute on function "informix".wfsdescgml2type (st_linestring) to "public" as "informix";
grant  execute on function "informix".wfsdescgml2type (st_polygon) to "public" as "informix";
grant  execute on function "informix".wfsdescgml2type (st_multipoint) to "public" as "informix";
grant  execute on function "informix".wfsdescgml2type (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".wfsdescgml2type (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".wfsdescgml3type (st_point) to "public" as "informix";
grant  execute on function "informix".wfsdescgml3type (st_linestring) to "public" as "informix";
grant  execute on function "informix".wfsdescgml3type (st_polygon) to "public" as "informix";
grant  execute on function "informix".wfsdescgml3type (st_multipoint) to "public" as "informix";
grant  execute on function "informix".wfsdescgml3type (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".wfsdescgml3type (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".wfsreadgml2type (st_point) to "public" as "informix";
grant  execute on function "informix".wfsreadgml2type (st_linestring) to "public" as "informix";
grant  execute on function "informix".wfsreadgml2type (st_polygon) to "public" as "informix";
grant  execute on function "informix".wfsreadgml2type (st_multipoint) to "public" as "informix";
grant  execute on function "informix".wfsreadgml2type (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".wfsreadgml2type (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".wfsreadgml3type (st_point) to "public" as "informix";
grant  execute on function "informix".wfsreadgml3type (st_linestring) to "public" as "informix";
grant  execute on function "informix".wfsreadgml3type (st_polygon) to "public" as "informix";
grant  execute on function "informix".wfsreadgml3type (st_multipoint) to "public" as "informix";
grant  execute on function "informix".wfsreadgml3type (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".wfsreadgml3type (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".wfswritegml2type (st_point) to "public" as "informix";
grant  execute on function "informix".wfswritegml2type (st_linestring) to "public" as "informix";
grant  execute on function "informix".wfswritegml2type (st_polygon) to "public" as "informix";
grant  execute on function "informix".wfswritegml2type (st_multipoint) to "public" as "informix";
grant  execute on function "informix".wfswritegml2type (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".wfswritegml2type (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".wfswritegml3type (st_point) to "public" as "informix";
grant  execute on function "informix".wfswritegml3type (st_linestring) to "public" as "informix";
grant  execute on function "informix".wfswritegml3type (st_polygon) to "public" as "informix";
grant  execute on function "informix".wfswritegml3type (st_multipoint) to "public" as "informix";
grant  execute on function "informix".wfswritegml3type (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".wfswritegml3type (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".se_vertexupdate (st_geometry,st_point,st_point) to "public" as "informix";
grant  execute on function "informix".se_vertexappend (st_linestring,st_point) to "public" as "informix";
grant  execute on function "informix".se_vertexdelete (st_geometry,st_point) to "public" as "informix";
grant  execute on function "informix".se_perpendicularpoint (st_linestring,st_point) to "public" as "informix";
grant  execute on function "informix".se_perpendicularpoint (st_multilinestring,st_point) to "public" as "informix";
grant  execute on function "informix".statcollect (st_geometry,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_curve,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_geomcollection,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_linestring,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_multicurve,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_multilinestring,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_multipoint,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_multipolygon,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_multisurface,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_point,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_polygon,float,float) to "public" as "informix";
grant  execute on function "informix".statcollect (st_surface,float,float) to "public" as "informix";
grant  execute on function "informix".statprint (st_geometry,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_curve,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_geomcollection,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_linestring,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_multicurve,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_multilinestring,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_multipoint,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_multipolygon,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_multisurface,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_point,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_polygon,stat) to "public" as "informix";
grant  execute on function "informix".statprint (st_surface,stat) to "public" as "informix";
grant  execute on function "informix".st_statdump (lvarchar,lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".tempassign (st_geometry) to "public" as "informix";
grant  execute on function "informix".tempassign (st_curve) to "public" as "informix";
grant  execute on function "informix".tempassign (st_multicurve) to "public" as "informix";
grant  execute on function "informix".tempassign (st_surface) to "public" as "informix";
grant  execute on function "informix".tempassign (st_multisurface) to "public" as "informix";
grant  execute on function "informix".tempassign (st_point) to "public" as "informix";
grant  execute on function "informix".tempassign (st_multipoint) to "public" as "informix";
grant  execute on function "informix".tempassign (st_linestring) to "public" as "informix";
grant  execute on function "informix".tempassign (st_multilinestring) to "public" as "informix";
grant  execute on function "informix".tempassign (st_polygon) to "public" as "informix";
grant  execute on function "informix".tempassign (st_multipolygon) to "public" as "informix";
grant  execute on function "informix".tempassign (st_geomcollection) to "public" as "informix";
grant  execute on function "informix".st_overlapscost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".se_equalcost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_containscost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_withincost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".se_envelopesintersectcost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_intersectscost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_touchescost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_crossescost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_equalscost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_disjointcost (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_costtest (lvarchar,lvarchar,lvarchar,st_geometry) to "public" as "informix";
grant  execute on function "informix".st_overlapsselectivity (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".se_equalselectivity (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_containsselectivity (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_withinselectivity (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".se_envelopesintersectselectivity (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_intersectsselectivity (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_touchesselectivity (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_crossesselectivity (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_equalsselectivity (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_disjointselectivity (pointer,pointer) to "public" as "informix";
grant  execute on function "informix".st_selectivitytest (lvarchar,lvarchar,lvarchar,st_geometry) to "public" as "informix";
grant  execute on function "informix".se_paramset (lvarchar,lvarchar) to "public" as "informix";
grant  execute on function "informix".se_paramset () to "public" as "informix";
grant  execute on function "informix".se_paramget (lvarchar) to "public" as "informix";
grant  execute on function "informix".se_paramget () to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_point) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_point) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_multipoint) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_multipoint) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_linestring) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_linestring) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_multilinestring) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_multilinestring) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_polygon) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_polygon) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_multipolygon) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_multipolygon) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_curve) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_curve) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_multicurve) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_multicurve) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_surface) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_surface) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_multisurface) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_multisurface) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_geomcollection) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_geomcollection) to "public" as "informix";
grant  execute on function "informix".streamwrite (stream,st_geometry) to "public" as "informix";
grant  execute on function "informix".streamread (stream, st_geometry) to "public" as "informix";
grant  execute on function "informix".se_supprelease () to "public" as "informix";

revoke usage on language SPL from public ;

grant usage on language SPL to public ;


create view "informix".bld_registered (bld_id) as 
  select x0.bld_id from "informix".sysbldregistered x0 ;       
                     
create view "informix".bldi_provided (bldi_id,bld_id) as 
  select x0.bldi_id ,x0.bld_id from "informix".sysbldiprovided 
    x0 ;      
create view "sde".spatial_ref_sys (srid,auth_name,auth_srid,srtext) as 
  select x0.srid ,x0.auth_name ,x0.auth_srid ,x0.srtext from "sde"
    .spatial_references x0 ;                                 
    
create view "informix".bldi_required (bldi_id,bld_id) as 
  select x0.bldi_id ,x0.bld_id from "informix".sysbldirequired 
    x0 ;      

create primary access_method "informix".ts_vtam 
	(
	am_readwrite,
	am_parallel,
	am_create = ts_vtam_create,
	am_drop = ts_vtam_drop,
	am_open = ts_vtam_open,
	am_close = ts_vtam_close,
	am_insert = ts_vtam_insert,
	am_stats = ts_vtam_stats,
	am_scancost = ts_vtam_scancost,
	am_check = ts_vtam_check,
	am_beginscan = ts_vtam_beginscan,
	am_endscan = ts_vtam_endscan,
	am_rescan = ts_vtam_rescan,
	am_getnext = ts_vtam_getnext
	);

create opclass "informix".st_geometry_ops for rtree 
	strategies ( st_overlaps,equal,st_contains,st_within,se_envelopesintersect,st_intersects,st_touches,st_crosses,st_orderingequals,se_nearest,se_nearestbbox,st_equals ) 
	support ( rtunion,rtsize,rtinter,rtsfcbits,rtobjlength,rtsfcvalue,rtsetunion );

create index "informix".zip_ix on "informix".customer (zipcode) 
    using btree ;
create index "informix".sysbldobjindex on "informix".sysbldobjects 
    (create_order) using btree ;
create index "informix".ts_data_location_spix on "informix".ts_data_location 
    (longlat st_geometry_ops) using rtree ;


alter table "informix".orders add constraint (foreign key (customer_num) 
    references "informix".customer );
alter table "informix".stock add constraint (foreign key (manu_code) 
    references "informix".manufact );
alter table "informix".items add constraint (foreign key (order_num) 
    references "informix".orders );
alter table "informix".items add constraint (foreign key (stock_num,
    manu_code) references "informix".stock );
alter table "informix".cust_calls add constraint (foreign key 
    (customer_num) references "informix".customer );
alter table "informix".cust_calls add constraint (foreign key 
    (call_code) references "informix".call_type );
alter table "informix".catalog add constraint (foreign key (stock_num,
    manu_code) references "informix".stock  constraint "informix"
    .aa);
alter table "informix".customer_ts_data add constraint (foreign 
    key (customer_num) references "informix".customer );
alter table "informix".customer_ts_data add constraint (foreign 
    key (loc_esi_id,measure_unit,direction) references "informix"
    .ts_data );
alter table "sde".geometry_columns add constraint (foreign key 
    (srid) references "sde".spatial_references  constraint "sde"
    .geocol_fk);


create trigger "informix".calpattins insert on "informix".calendarpatterns 
    referencing new as pattern
    for each row
        (
        execute procedure "informix".calnamecheck(pattern.cp_name 
    ));

create trigger "informix".calpattnameupd update of cp_name on 
    "informix".calendarpatterns referencing new as new_pattern
    
    for each row
        (
        execute procedure "informix".calnamecheck(new_pattern.cp_name 
    ));

create trigger "informix".calendarins insert on "informix".calendartable 
    referencing new as calendar
    for each row
        (
        execute procedure "informix".calnamecheck(calendar.c_name 
    ));

create trigger "informix".calendardelete delete on "informix".calendartable 
    referencing old as calendar
    for each row
        when (((calendar.c_refcount > 0 ) OR EXISTS (select 
    x0.id from "informix".tsinstancetable x0 where (x0.cal_id = calendar.c_id 
    ) ) ) )
            (
            execute procedure "informix".calendarerror('UTSA6'
     ,calendar.c_name ))
    after
        (
        execute procedure "informix".calendarcachedel());

create trigger "informix".calendarnameupd update of c_name,c_calendar 
    on "informix".calendartable referencing old as old_calendar 
    new as new_calendar
    for each row
        when (((old_calendar.c_refcount > 0 ) OR EXISTS (select 
    x0.id from "informix".tsinstancetable x0 where (x0.cal_id = old_calendar.c_id 
    ) ) ) )
            (
            execute procedure "informix".calendarerror('UTSA7'
     ,old_calendar.c_name )),
        (
        execute procedure "informix".calnamecheck(new_calendar.c_name 
    ))
    after
        (
        execute procedure "informix".calendarcachedel());

create trigger "informix".calendarrefupd update of c_refcount 
    on "informix".calendartable referencing old as origcalendar 
    new as newcalendar
    for each row
        when ((((origcalendar.c_refcount > 0 ) AND (origcalendar.c_refcount 
    != (newcalendar.c_refcount + 1 ) ) ) AND (origcalendar.c_refcount 
    != (newcalendar.c_refcount - 1 ) ) ) )
            (
            execute procedure "informix".calendarerror('UTSA7'
     ,origcalendar.c_name ));

create trigger "informix".tsinstancedelete delete on "informix"
    .tsinstancetable referencing old as instance
    for each row
        when ((instance.ref_count > 0 ) )
            (
            execute procedure "informix".calendarerror('UTSDA'
     ,instance.container_name ));

create trigger "informix".tsinstancenameupd update of container_name 
    on "informix".tsinstancetable referencing old as instance
    for each row
        (
        execute procedure "informix".calendarerror('UTSDB' ,instance.container_name 
    ));

create trigger "informix".tsinstancerefupd update of ref_count 
    on "informix".tsinstancetable referencing old as originstance 
    new as newinstance
    for each row
        when ((((originstance.ref_count > 0 ) AND (originstance.ref_count 
    != (newinstance.ref_count + 1 ) ) ) AND (originstance.ref_count != 
    (newinstance.ref_count - 1 ) ) ) )
            (
            execute procedure "informix".calendarerror('UTSDC'
     ,originstance.container_name ));

create trigger "informix".tscontainerupd update of name,subtype 
    on "informix".tscontainertable referencing old as container
    
    for each row
        (
        execute procedure "informix".calendarerror('UTSD0' ,container.name 
    ::lvarchar(2048) ));

create trigger "informix".tscontainerdel delete on "informix".tscontainertable 
    referencing old as container
    for each row
        when (EXISTS (select x0.id from "informix".tsinstancetable 
    x0 where (x0.container_name = container.name ) ) )
            (
            execute procedure "informix".calendarerror('UTSDA'
     ,container.name ::lvarchar(2048) ));

create trigger "informix".tscontainerins insert on "informix".tscontainertable 
    referencing new as new
    for each row
        (
        execute procedure "informix".tsbinload_inscontainercache(new.subtype 
    ,new.name ,new.flags ,"informix".getpartitiondesc(new.partitiondesc 
    )));

create trigger "informix".tscontainerupdpf update of partitiondesc,
    flags on "informix".tscontainertable referencing new as new
    
    for each row
        (
        execute procedure "informix".tsbinload_inscontainercache(new.subtype 
    ,new.name ,new.flags ,"informix".getpartitiondesc(new.partitiondesc 
    )));

create trigger "informix".se_sprefinstrig insert on "sde".spatial_references
    
    before
        (
        execute procedure "informix".se_sprefbeforetrig())
    after
        (
        execute procedure "informix".se_sprefaftertrig());

create trigger "informix".se_sprefupdtrig update on "sde".spatial_references
    
    before
        (
        execute procedure "informix".se_sprefbeforetrig())
    after
        (
        execute procedure "informix".se_sprefaftertrig());

create trigger "informix".se_sprefdeltrig delete on "sde".spatial_references
    
    before
        (
        execute procedure "informix".se_sprefbeforetrig())
    after
        (
        execute procedure "informix".se_sprefaftertrig());

