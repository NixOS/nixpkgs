{
  lib,
  callPackage,
  stdenv,
  llvmPackages,
  pcre2,
}:

let
  mkPhp =
    {
      version,
      hash ? null,
      phpSrc ? null,
      knownVulnerabilities ? [ ],
    }:
    let
      base = callPackage ./generic.nix {
        stdenv = if stdenv.cc.isClang then llvmPackages.stdenv else stdenv;
        inherit
          version
          hash
          phpSrc
          knownVulnerabilities
          ;
      };
    in
    base.withExtensions (
      { all, ... }:
      with all;
      [
        bcmath
        calendar
        curl
        ctype
        dom
        exif
        fileinfo
        filter
        ftp
        gd
        gettext
        gmp
        iconv
        intl
        ldap
        mbstring
        mysqli
        mysqlnd
        openssl
        pcntl
        pdo
        pdo_mysql
        pdo_odbc
        pdo_pgsql
        pdo_sqlite
        pgsql
        posix
        readline
        session
        simplexml
        sockets
        soap
        sodium
        sysvsem
        sqlite3
        tokenizer
        xmlreader
        xmlwriter
        zip
        zlib
      ]
      ++ lib.optionals (lib.versionOlder version "8.4") [ all.imap ]
      ++ lib.optionals (lib.versionOlder version "8.5") [ all.opcache ]
    );
in
{
  # NOTE TO all contributors: from 2026-11 we no longer accept release candidates.

  php83 = mkPhp {
    version = "8.3.38";
    hash = "sha256-wIU8RNzY6SrEfLqQg72FQ97nVyVtNf/ZB4HwC/QoNcc=";
  };
  php84 = mkPhp {
    version = "8.4.29";
    hash = "sha256-eJUQUG+RV7Z8hIyfFnTXL8/LNK7egOGGYNM2aeTa+fc=";
  };
  php85 = mkPhp {
    version = "8.5.14";
    hash = "sha256-WUYwOQMRtaVBTBCXYpDBx8zInf1lJ+qMqSh7ZkMJPFU=";
  };
  php86 = mkPhp {
    version = "8.6.1";
    hash = "sha256-hS0O+YWhrslcicaL6cGgn3wNH4fxMFmEwEQdOgmLKAg=";
  };
}
