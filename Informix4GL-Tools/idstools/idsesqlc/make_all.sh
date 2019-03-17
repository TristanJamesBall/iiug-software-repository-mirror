date > make.log

for bin in calctime cr_all_idx cr_dev_table cr_index cr_s_index cr_table db_ccx db_indexes db_tab1 db_tab2 db_tab3 get_col_width get_cw length prefix suffix timestamp mk_cstruct asc_cols_ccx
do
	echo "Checking $bin"
	if [ -f "$bin" ] ; then
		echo rm $bin
		rm $bin
	fi
done

echo rm *.o
rm *.o

for mk in `ls *.mk`
do
	echo "BEGIN `date` $mk" >>make.log
	echo "`date` $mk" >>make.log
	make -f $mk  >>make.log 2>&1
	echo "END   `date` $mk
" >>make.log
done
