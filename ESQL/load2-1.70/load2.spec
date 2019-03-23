Summary: Informix load/unload utilities.
Name: load2
Version: 1.70
Release: 1
License: Freeware
Group: Applications/Databases
URL: http://www.iiug.org/software/
Source: %{name}-%{version}.tar.gz
BuildRoot: %{_tmppath}/%{name}-%{version}-root
AutoReqProv: no

provides: load unload loadx unloadx loadinc tbcopy dbdiff libload2.so libload2.a

%description
Library for loading/unloading data within ESQL/C application.
Collection of utilities to load/unload Informix databases:
load - for loading, unload - for unloading,
loadx - loading XML data, unloadx - unloading in XML format,
loadinc - loading incremental,
tbcopy - copying data betweentables,
dbdiff - finding data differences between tables

%prep
%setup -q

%build

./configure --prefix=/usr/local

export PATH=$PATH:.
cd src
make
cd ..

%install
rm -rf $RPM_BUILD_ROOT

#makeinstall
cd src
make DESTDIR=$RPM_BUILD_ROOT install
cd ..

%clean
rm -rf $RPM_BUILD_ROOT

%files
%defattr(-,informix,informix)
/usr/local/bin/load
/usr/local/bin/loadx
/usr/local/bin/unload
/usr/local/bin/unloadx
/usr/local/bin/loadinc
/usr/local/bin/dbdiff
/usr/local/bin/tbcopy
/usr/local/lib/libload2.so
/usr/local/lib/libload2.a

%doc README.1st dbdiff.txt

