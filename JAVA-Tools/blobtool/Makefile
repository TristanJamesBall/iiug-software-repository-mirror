#
# Makefile for compiling and testing the BlobTool class.
# Change the parameters below for your own environment as
# appropriate.
#
USERSTR=your_dbname/your_dbpass
DBSTR=your_dbhost:your_dbport/your_dbname@your_informixserver
DBNAME=your_dbname

INTEXT=BlobTool.java
INBLOB=$HOME/lib/BlobTool.class
INTERTEXT=BlobTool.tmp
OUTTEXT=BlobTool.out
OUTBLOB=BlobTool.class

all:\
	BlobTool.class

BlobTool.class:
	javac -d $(HOME)/lib BlobTool.java

text_test:
	java BlobTool -i $(INTEXT) $(USERSTR) \
		$(DBSTR) texttest textvalue -k textid 1 -k textname $(INTEXT)
	java BlobTool -i $(INTEXT) $(USERSTR) \
		$(DBSTR) texttest textvalue -k textid 2 -k textname $(INTERTEXT)
	cat $(INTEXT) | sed -e 's/Sujit Pal/S Pal/g' > $(INTERTEXT)
	java BlobTool -u $(INTERTEXT) $(USERSTR) \
		$(DBSTR) texttest textvalue -k textid 2 -k textname $(INTERTEXT)
	java BlobTool -s $(OUTTEXT) $(USERSTR) \
		$(DBSTR) texttest textvalue -k textid 2 -k textname $(INTERTEXT)
	diff $(INTERTEXT) $(OUTTEXT)
	rm -f $(INTERTEXT) $(OUTTEXT)

blob_test:
	java BlobTool -i $(INBLOB) $(USERSTR) \
		$(DBSTR) blobtest blobvalue -k blobid 1 -k blobname $(OUTBLOB)
	java BlobTool -s $(OUTBLOB) $(USERSTR) \
		$(DBSTR) blobtest blobvalue -k blobid 1 -k blobname $(OUTBLOB)
	cmp $(INBLOB) $(OUTBLOB)
	rm -f $(OUTBLOB)

init_db:
	echo "drop table texttest" | dbaccess $(DBNAME)
	echo "drop table blobtest" | dbaccess $(DBNAME)
	echo "create table texttest (textid serial not null,\
		textname char(20) not null,\
		textvalue text)" | dbaccess $(DBNAME)
	echo "create table blobtest (blobid serial not null,\
		blobname char(20) not null,\
		blobvalue byte)" | dbaccess $(DBNAME)

test:\
	init_db\
	text_test\
	blob_test
