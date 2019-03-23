@SET_MAKE@

all:
	cd src; $(MAKE) all; cd ..
clean:
	cd src; $(MAKE) clean; cd ..
install:
	cd src; $(MAKE) install; cd ..
uninstall:
	cd src; $(MAKE) uninstall; cd ..
