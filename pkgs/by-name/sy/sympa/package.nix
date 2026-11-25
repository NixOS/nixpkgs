{
  lib,
  stdenv,
  perl,
  fetchFromGitHub,
  autoreconfHook,
  nixosTests,
}:

let
  dataDir = "/var/lib/sympa";
  runtimeDir = "/run/sympa";
  perlEnv = perl.withPackages (
    p: with p; [
      ArchiveZipSimpleZip
      CGI
      CGIFast
      ClassSingleton
      DateTime
      DBI
      DateTimeFormatMail
      DateTimeTimeZone
      Encode
      FCGI
      FileCopyRecursive
      FileNFSLock
      FilePath
      GetoptLong
      HTMLParser
      HTMLFormatter
      HTMLTree
      HTMLStripScriptsParser
      IO
      IOStringy
      LWP
      libintl-perl

      MHonArc
      MIMECharset
      MIMETools
      MIMEEncWords
      MIMELiteHTML
      MailTools
      NetCIDR
      ScalarListUtils
      SysSyslog
      TermProgressBar
      TemplateToolkit
      URI
      URIFind
      UnicodeLineBreak
      UnicodeUTF8
      XMLLibXML

      ### Features
      AuthCAS
      Clone
      CryptEksblowfish
      CryptOpenSSLX509
      CryptSMIME
      CryptX
      LWPProtocolHttps

      DBDCSV
      DBDPg
      DBDSQLite
      DBDmysql

      DataPassword
      EncodeLocale
      IOSocketSSL
      MailDKIM
      NetDNS
      perlldap
      libnet
      SOAPLite
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "sympa";
  version = "6.2.80";

  src = fetchFromGitHub {
    owner = "sympa-community";
    repo = "sympa";
    rev = finalAttrs.version;
    sha256 = "sha256-VTIJzq6oELAFUXIVJjf8Z5G5fu3KWdukkhbKHGyC+lc=";
  };

  configureFlags = [
    "--enable-fhs"
    "--without-initdir"
    "--without-unitsdir"
    "--without-smrshdir"

    "--with-lockdir=${runtimeDir}"
    "--with-piddir=${runtimeDir}"
    "--with-confdir=${dataDir}/etc"
    "--sysconfdir=${dataDir}/etc"
    "--with-spooldir=${dataDir}/spool"
    "--with-expldir=${dataDir}/list_data"
  ];
  nativeBuildInputs = [
    autoreconfHook
    perlEnv
  ];
  strictDeps = true;
  patches = [
    ./make-docs.patch
  ];

  preInstall = ''
    mkdir "$TMP/bin"
    for i in chown chgrp chmod; do
      echo '#!${stdenv.shell}' >> "$TMP/bin/$i"
      chmod +x "$TMP/bin/$i"
    done
    PATH="$TMP/bin:$PATH"
  '';

  installFlags = [
    "confdir=${placeholder "out"}/var/lib/sympa/etc"
    "expldir=${placeholder "out"}/var/lib/sympa/list_data"
    "lockdir=${placeholder "out"}/run/sympa"
    "piddir=${placeholder "out"}/run/sympa"
    "spooldir=${placeholder "out"}/var/lib/sympa/spool"
    "sysconfdir=${placeholder "out"}/var/lib/sympa/etc"
  ];

  postInstall = ''
    rm -rf "$TMP/bin"
  '';

  passthru.tests = {
    inherit (nixosTests) sympa;
  };

  meta = {
    description = "Open source mailing list manager";
    homepage = "https://www.sympa.community/sympa/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      sorki
    ];
    platforms = lib.platforms.all;
  };
})
