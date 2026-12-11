let
  # shared across all versions
  generic =
    {
      version,
      hash,
      lib,
      stdenv,
      fetchurl,
      nixosTests,
      buildPackages,
      # Native buildInputs components
      bison,
      boost,
      cmake,
      fixDarwinDylibNames,
      flex,
      makeWrapper,
      pkg-config,
      # Common components
      bashNonInteractive,
      curl,
      libiconv,
      ncurses,
      openssl,
      pcre2,
      libkrb5,
      libaio,
      liburing,
      systemd,
      cctools,
      perl,
      jemalloc,
      less,
      libedit,
      # Server components
      bzip2,
      lz4,
      lzo,
      snappy,
      xz,
      zlib,
      zstd,
      cracklib,
      judy,
      libevent,
      libxml2,
      linux-pam,
      numactl,
      fmt,
      withStorageMroonga ? true,
      kytea,
      libsodium,
      msgpack-cxx,
      zeromq,
      gitMinimal,
      withStorageRocks ? true,
      withEmbedded ? false,
      withNuma ? false,
    }:

    let
      isCross = stdenv.buildPlatform != stdenv.hostPlatform;

      libExt = stdenv.hostPlatform.extensions.sharedLibrary;

      mytopEnv = buildPackages.perl.withPackages (
        p: with p; [
          DBDMariaDB
          DBI
          TermReadKey
        ]
      );

      common = finalAttrs: {
        # attributes common to both builds
        inherit version;

        src = fetchurl {
          url = "https://archive.mariadb.org/mariadb-${finalAttrs.version}/source/mariadb-${finalAttrs.version}.tar.gz";
          inherit hash;
        };

        strictDeps = true;
        __structuredAttrs = true;

        outputs = [
          "out"
          "man"
        ];

        nativeBuildInputs = [
          cmake
          pkg-config
        ]
        ++ lib.optional stdenv.hostPlatform.isDarwin fixDarwinDylibNames
        ++ lib.optional (!stdenv.hostPlatform.isDarwin) makeWrapper;

        buildInputs = [
          libiconv
          ncurses
          zlib
          pcre2
          openssl
          curl
        ]
        ++ lib.optionals stdenv.hostPlatform.isLinux (
          [
            libkrb5
            systemd
          ]
          ++ (if (lib.versionOlder finalAttrs.version "10.6") then [ libaio ] else [ liburing ])
        )
        ++ lib.optionals stdenv.hostPlatform.isDarwin [
          cctools
          perl
          libedit
        ]
        ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
          jemalloc
        ]
        ++ lib.optionals (lib.meta.availableOn stdenv.hostPlatform bashNonInteractive) [
          bashNonInteractive
        ];

        prePatch = ''
          sed -i 's,[^"]*/var/log,/var/log,g' storage/mroonga/vendor/groonga/CMakeLists.txt
        '';
        env = lib.optionalAttrs (stdenv.hostPlatform.isLinux && !stdenv.hostPlatform.isGnu) {
          # MariaDB uses non-POSIX fopen64, which musl only conditionally defines.
          NIX_CFLAGS_COMPILE = "-D_LARGEFILE64_SOURCE";
        };

        patches = [
          ./patch/cmake-includedir.patch
          # patch for musl compatibility
          ./patch/include-cstdint-full.patch
        ]
        # Fixes a build issue as documented on
        # https://jira.mariadb.org/browse/MDEV-26769?focusedCommentId=206073&page=com.atlassian.jira.plugin.system.issuetabpanels:comment-tabpanel#comment-206073
        ++ lib.optional (
          !stdenv.hostPlatform.isLinux && lib.versionAtLeast finalAttrs.version "10.6"
        ) ./patch/macos-MDEV-26769-regression-fix.patch;

        cmakeFlags = [
          "-DBUILD_CONFIG=mysql_release"
          "-DMANUFACTURER=nixos.org"
          "-DDEFAULT_CHARSET=utf8mb4"
          "-DDEFAULT_COLLATION=utf8mb4_unicode_ci"
          "-DSECURITY_HARDENED=ON"

          "-DINSTALL_UNIX_ADDRDIR=/run/mysqld/mysqld.sock"
          "-DINSTALL_BINDIR=bin"
          "-DINSTALL_DOCDIR=share/doc/mysql"
          "-DINSTALL_DOCREADMEDIR=share/doc/mysql"
          "-DINSTALL_INCLUDEDIR=include/mysql"
          "-DINSTALL_LIBDIR=lib"
          "-DINSTALL_PLUGINDIR=lib/mysql/plugin"
          "-DINSTALL_INFODIR=share/mysql/docs"
          "-DINSTALL_MANDIR=share/man"
          "-DINSTALL_MYSQLSHAREDIR=share/mysql"
          "-DINSTALL_SCRIPTDIR=bin"
          "-DINSTALL_SUPPORTFILESDIR=share/doc/mysql"
          "-DINSTALL_MYSQLTESTDIR=OFF"
          "-DINSTALL_SQLBENCHDIR=OFF"
          "-DINSTALL_PAMDIR=share/pam/lib/security"
          "-DINSTALL_PAMDATADIR=share/pam/etc/security"

          "-DWITH_ZLIB=system"
          "-DWITH_SSL=system"
          "-DWITH_PCRE=system"
          "-DWITH_SAFEMALLOC=OFF"
          "-DWITH_UNIT_TESTS=OFF"
          "-DEMBEDDED_LIBRARY=OFF"
        ]
        ++ lib.optionals stdenv.hostPlatform.isDarwin [
          # On Darwin without sandbox, CMake will find the system java and attempt to build with java support, but
          # then it will fail during the actual build. Let's just disable the flag explicitly until someone decides
          # to pass in java explicitly.
          "-DCONNECT_WITH_JDBC=OFF"
          "-DCURSES_LIBRARY=${ncurses.out}/lib/libncurses.dylib"
        ]
        ++ lib.optionals (stdenv.hostPlatform.isDarwin && lib.versionAtLeast finalAttrs.version "10.6") [
          # workaround for https://jira.mariadb.org/browse/MDEV-29925
          "-Dhave_C__Wl___as_needed="
        ]
        ++ lib.optionals isCross [
          # revisit this if nixpkgs supports any architecture whose stack grows upwards
          "-DSTACK_DIRECTION=-1"
          "-DCMAKE_CROSSCOMPILING_EMULATOR=${stdenv.hostPlatform.emulator buildPackages}"
        ];

        postInstall = lib.optionalString (!withEmbedded) ''
          # Remove Development components. Need to use libmysqlclient.
          rm "$out"/lib/mysql/plugin/daemon_example.ini
          rm "$out"/lib/{libmariadb.a,libmariadbclient.a,libmysqlclient.a,libmysqlclient_r.a,libmysqlservices.a}
          rm -f "$out"/bin/{mariadb-config,mariadb_config,mysql_config}
          rm -r $out/include
          rm -r $out/lib/pkgconfig
        '';

        # perlPackages.DBDmysql is broken on darwin
        postFixup = lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
          wrapProgram $out/bin/mytop --set PATH ${
            lib.makeBinPath [
              less
              ncurses
            ]
          }
        '';

        passthru.tests =
          let
            testVersion = "mariadb_${
              builtins.replaceStrings [ "." ] [ "" ] (lib.versions.majorMinor finalAttrs.version)
            }";
          in
          {
            mariadb-galera-rsync = nixosTests.mariadb-galera.${testVersion};
            mysql = nixosTests.mysql.${testVersion};
            mysql-autobackup = nixosTests.mysql-autobackup.${testVersion};
            mysql-backup = nixosTests.mysql-backup.${testVersion};
            mysql-replication = nixosTests.mysql-replication.${testVersion};
          };

        meta = {
          description = "Enhanced, drop-in replacement for MySQL";
          homepage = "https://mariadb.org/";
          license = lib.licenses.gpl2Plus;
          maintainers = with lib.maintainers; [
            conni2461
            das_j
            helsinki-Jo
            thoughtpolice
          ];
          platforms = lib.platforms.all;
        };
      };

      client = stdenv.mkDerivation (
        finalAttrs:
        let
          common' = common finalAttrs;
        in
        common'
        // {
          pname = "mariadb-client";

          patches = common'.patches ++ [
            ./patch/cmake-plugin-includedir.patch
          ];

          buildInputs =
            common'.buildInputs ++ lib.optionals (lib.versionAtLeast common'.version "10.11") [ fmt ];

          cmakeFlags = common'.cmakeFlags ++ [
            "-DPLUGIN_AUTH_PAM=NO"
            "-DWITHOUT_SERVER=ON"
            "-DWITH_WSREP=OFF"
            "-DINSTALL_MYSQLSHAREDIR=share/mysql-client"
          ];

          postInstall = common'.postInstall + ''
            rm "$out"/bin/{mariadb-test,mysqltest}
            libmysqlclient_path=$(readlink -f $out/lib/libmysqlclient${libExt})
            rm "$out"/lib/{libmariadb${libExt},libmysqlclient${libExt},libmysqlclient_r${libExt}}
            mv "$libmysqlclient_path" "$out"/lib/libmysqlclient${libExt}
            ln -sv libmysqlclient${libExt} "$out"/lib/libmysqlclient_r${libExt}
          '';

          meta = common'.meta // {
            mainProgram = "mariadb";
          };
        }
      );
    in

    stdenv.mkDerivation (
      finalAttrs:
      let
        common' = common finalAttrs;
      in
      common'
      // {
        pname = "mariadb-server";

        nativeBuildInputs = common'.nativeBuildInputs ++ [
          bison
          boost.dev
          flex
          gitMinimal
        ];

        buildInputs =
          common'.buildInputs
          ++ [
            bzip2
            lz4
            lzo
            snappy
            xz
            zstd
            cracklib
            judy
            libevent
            libxml2
          ]
          ++ lib.optional withNuma numactl
          ++ lib.optionals stdenv.hostPlatform.isLinux [ linux-pam ]
          ++ lib.optional (!stdenv.hostPlatform.isDarwin) mytopEnv
          ++ lib.optionals withStorageMroonga [
            kytea
            libsodium
            msgpack-cxx
            zeromq
          ]
          ++ lib.optionals (lib.versionAtLeast common'.version "10.11") [ fmt ];

        propagatedBuildInputs = lib.optional withNuma numactl;

        postPatch = ''
          # Pass the bootstrap flag through systemd's manager environment.
          sed -i '/^# INSTALL_RUNDIR/,$d; /^echo _WSREP_NEW_CLUSTER/,$d' scripts/galera_new_cluster.sh
          cat >> scripts/galera_new_cluster.sh <<'EOF'
          trap 'systemctl unset-environment _WSREP_NEW_CLUSTER' EXIT
          trap 'exit 1' HUP INT TERM

          systemctl set-environment _WSREP_NEW_CLUSTER=--wsrep-new-cluster &&
              systemctl restart "''${1:-mysql.service}"
          EOF
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======

          substituteInPlace plugin/auth_pam/testing/CMakeLists.txt \
            --replace-fail "IF(INSTALL_MYSQLTESTDIR)" "IF(TRUE)"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======

          substituteInPlace plugin/auth_pam/testing/CMakeLists.txt \
            --replace-fail "IF(INSTALL_MYSQLTESTDIR)" "IF(TRUE)"
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        '';

        cmakeFlags =
          common'.cmakeFlags
          ++ [
            "-DMYSQL_DATADIR=/var/lib/mysql"
            "-DENABLED_LOCAL_INFILE=OFF"
            "-DWITH_READLINE=ON"
            "-DWITH_EXTRA_CHARSETS=all"
            "-DWITH_EMBEDDED_SERVER=${if withEmbedded then "ON" else "OFF"}"
            "-DWITH_UNIT_TESTS=OFF"
            "-DWITH_WSREP=ON"
            "-DWITH_INNODB_DISALLOW_WRITES=ON"
            "-DWITHOUT_EXAMPLE=1"
            "-DWITHOUT_FEDERATED=1"
            "-DWITHOUT_TOKUDB=1"
          ]
          ++ lib.optionals (lib.versionOlder finalAttrs.version "11.4") [
            # Fix the build with CMake 4.
            "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"
          ]
          ++ lib.optionals withNuma [
            "-DWITH_NUMA=ON"
          ]
          ++ lib.optionals (!withStorageMroonga) [
            "-DWITHOUT_MROONGA=1"
          ]
          ++ lib.optionals (!withStorageRocks) [
            "-DWITHOUT_ROCKSDB=1"
          ]
          ++ lib.optionals (!stdenv.hostPlatform.isDarwin && withStorageRocks) [
            "-DWITH_ROCKSDB_JEMALLOC=ON"
          ]
          ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
            "-DWITH_JEMALLOC=yes"
          ]
          ++ lib.optionals stdenv.hostPlatform.isDarwin [
            "-DPLUGIN_AUTH_PAM=NO"
            "-DPLUGIN_AUTH_PAM_V1=NO"
            "-DWITHOUT_OQGRAPH=1"
            "-DWITHOUT_PLUGIN_S3=1"
          ];

        preConfigure = lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
          patchShebangs scripts/mytop.sh
        '';

        postInstall =
          common'.postInstall
          + ''
            rm -r "$out"/share/aclocal
            chmod +x "$out"/bin/wsrep_sst_common
            rm -f "$out"/bin/{mariadb-client-test,mariadb-test,mysql_client_test,mysqltest}
          ''
          + lib.optionalString withStorageMroonga ''
            mv "$out"/share/{groonga,groonga-normalizer-mysql} "$out"/share/doc/mysql
          ''
          +
            lib.optionalString
              (
                !stdenv.hostPlatform.isDarwin
                && lib.versionAtLeast common'.version "10.6"
                && lib.versionOlder common'.version "10.11"
              )
              ''
                mv "$out"/OFF/suite/plugins/pam/pam_mariadb_mtr.so "$out"/share/pam/lib/security
              ''
          +
            lib.optionalString (!stdenv.hostPlatform.isDarwin && lib.versionAtLeast common'.version "10.11")
              ''
                mv "$out"/lib/mysql/plugin/test_pam_modules/pam_mariadb_mtr.so "$out"/share/pam/lib/security
              ''
          + lib.optionalString (!stdenv.hostPlatform.isDarwin && lib.versionAtLeast common'.version "10.6") ''
            mv "$out"/OFF/suite/plugins/pam/mariadb_mtr "$out"/share/pam/etc/security
            rm -r "$out"/OFF
          '';

        env =
          lib.optionalAttrs stdenv.hostPlatform.isi686 {
            CXXFLAGS = "-fpermissive";
          }
          // (common'.env or { });

        passthru = {
          inherit client;
          server = finalAttrs.finalPackage;
        };

        meta = common'.meta // {
          mainProgram = "mariadbd";
        };
      }
    );
in
self: {
  # see https://mariadb.org/about/#maintenance-policy for EOLs
  mariadb_1011 = self.callPackage generic {
    # Supported until 2028-02-16
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    version = "10.11.19";
    hash = "sha256-uOVD7mnTgPsc/VYyJvSeD+luTWfnt6kEXuUUoWjtIGY=";
  };
  mariadb_114 = self.callPackage generic {
    # Supported until 2029-05-29
    version = "11.4.13";
    hash = "sha256-G7JUsQbQp8qHHPoY+m4Y1LgKdDD57J0VcexCcaE975Y=";
  };
  mariadb_118 = self.callPackage generic {
    # Supported until 2028-06-04
    version = "11.8.9";
    hash = "sha256-LgFbfpEAQULtqLOiDTzrh1zyrlXnJgPnIizUl9Tlb8Y=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    version = "10.11.20";
    hash = "sha256-rFwAP3JZUKTL+YKb2bGRtz+KsPJjDW28YpL8UkTTx8s=";
  };
  mariadb_114 = self.callPackage generic {
    # Supported until 2029-05-29
    version = "11.4.14";
    hash = "sha256-UpUCWDXaRJhxUYYG9QwRNAR9+XjkOTnkVTc33QeOEmE=";
  };
  mariadb_118 = self.callPackage generic {
    # Supported until 2028-06-04
    version = "11.8.10";
    hash = "sha256-d9Yqhkd9W4NtqWD1Io604TRYaSq3dfKtldVf1KTTsRc=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    version = "10.11.19";
    hash = "sha256-uOVD7mnTgPsc/VYyJvSeD+luTWfnt6kEXuUUoWjtIGY=";
  };
  mariadb_114 = self.callPackage generic {
    # Supported until 2029-05-29
    version = "11.4.13";
    hash = "sha256-G7JUsQbQp8qHHPoY+m4Y1LgKdDD57J0VcexCcaE975Y=";
  };
  mariadb_118 = self.callPackage generic {
    # Supported until 2028-06-04
    version = "11.8.9";
    hash = "sha256-LgFbfpEAQULtqLOiDTzrh1zyrlXnJgPnIizUl9Tlb8Y=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
}
