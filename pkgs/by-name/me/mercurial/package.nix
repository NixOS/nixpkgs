{
  lib,
  stdenv,
  fetchurl,
  python3Packages,
  makeWrapper,
  gettext,
  installShellFiles,
  re2Support ? true,
  rustSupport ? stdenv.hostPlatform.isLinux,
  cargo,
  rustPlatform,
  rustc,
  pkg-config,
  fullBuild ? false,
  gitSupport ? fullBuild,
  guiSupport ? fullBuild,
  tk,
  highlightSupport ? fullBuild,
  # test dependencies
  runCommand,
  unzip,
  which,
  sqlite,
  git,
  cacert,
  gnupg,
  zstd,
}:

let
  inherit (python3Packages)
    docutils
    python
    google-re2
    pygit2
    pygments
    setuptools
    setuptools-scm
    ;

in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mercurial${lib.optionalString fullBuild "-full"}";
  version = "7.2.6";

  src = fetchurl {
    url = "https://mercurial-scm.org/release/mercurial-${finalAttrs.version}.tar.gz";
    hash = "sha256-klyuDdoal0Bu+ZnlPJKh0Y7zda3ULi01QVv0gRWjF5k=";
  };

  pyproject = true;

  cargoDeps =
    if rustSupport then
      rustPlatform.fetchCargoVendor {
        inherit (finalAttrs) src;
        name = "mercurial-${finalAttrs.version}";
        hash = "sha256-DOorUsdqr8vO2z5oucgiygpeeS1pxlir5cH6lqw0PHw=";
        sourceRoot = "mercurial-${finalAttrs.version}/rust";
      }
    else
      null;
  cargoRoot = if rustSupport then "rust" else null;

  # enable building with Python 3.14
  # FIXME remove once PyO3 is updated in Cargo.lock
  env.PYO3_USE_ABI3_FORWARD_COMPATIBILITY = 1;

  propagatedBuildInputs =
    lib.optional re2Support google-re2
    ++ lib.optional gitSupport pygit2
    ++ lib.optional highlightSupport pygments;
  nativeBuildInputs = [
    makeWrapper
    gettext
    installShellFiles
    setuptools
    setuptools-scm
  ]
  ++ lib.optionals rustSupport [
    rustPlatform.cargoSetupHook
    cargo
    rustc
    pkg-config
  ];
  buildInputs = [
    docutils
  ]
  ++ lib.optionals rustSupport [
    zstd
  ];

  pypaBuildFlags = lib.optional rustSupport "--config-setting=--global-option=--rust";

  postInstall =
    (lib.optionalString guiSupport ''
      mkdir -p $out/etc/mercurial
      cp contrib/hgk $out/bin
      cat >> $out/etc/mercurial/hgrc << EOF
      [extensions]
      hgk=$out/${python.sitePackages}/hgext/hgk.py
      EOF
      # setting HG so that hgk can be run itself as well (not only hg view)
      WRAP_TK=" --set TK_LIBRARY ${tk}/lib/${tk.libPrefix}
                --set HG $out/bin/hg
                --prefix PATH : ${tk}/bin "
    '')
    + ''
      for i in $(cd $out/bin && ls); do
        wrapProgram $out/bin/$i \
          $WRAP_TK
      done

      # copy hgweb.cgi to allow use in apache
      mkdir -p $out/share/cgi-bin
      cp -v hgweb.cgi contrib/hgweb.wsgi $out/share/cgi-bin
      chmod u+x $out/share/cgi-bin/hgweb.cgi

      installShellCompletion --cmd hg \
        --bash contrib/bash_completion \
        --zsh contrib/zsh_completion
    '';

  # the pname suffix causes no package metadata to be found
  dontCheckPythonMetadata = if fullBuild then true else null;

  passthru = {
    inherit python; # pass it so that the same version can be used in hg2git
    # withExtensions takes a function which takes the python packages set and
    # returns a list of extensions to install.
    #
    # for instance: mercurial.withExtension (pm: [ pm.hg-evolve ])
    withExtensions =
      f:
      let
        python = finalAttrs.passthru.python;
        mercurialHighPrio =
          ps:
          (ps.toPythonModule finalAttrs.finalPackage).overrideAttrs (oldAttrs: {
            meta = oldAttrs.meta // {
              priority = 50;
            };
          });
        plugins = (f python.pkgs) ++ [ (mercurialHighPrio python.pkgs) ];
        env = python.withPackages (ps: plugins);
      in
      stdenv.mkDerivation {
        pname = "${finalAttrs.pname}-with-extensions";

        inherit (finalAttrs) src version meta;

        dontUnpack = true;
        dontPatch = true;
        dontConfigure = true;
        dontBuild = true;
        doCheck = false;

        installPhase = ''
          runHook preInstall

          mkdir -p $out/bin

          for bindir in ${lib.concatStringsSep " " (map (d: "${lib.getBin d}/bin") plugins)}; do
            for bin in $bindir/*; do
              ln -s ${env}/bin/$(basename $bin) $out/bin/
            done
          done

          ln -s ${finalAttrs.finalPackage}/share $out/share

          runHook postInstall
        '';

        installCheckPhase = ''
          runHook preInstallCheck

          $out/bin/hg help >/dev/null || exit 1

          runHook postInstallCheck
        '';
      };
    tests =
      let
        makeTests =
          {
            mercurial ? finalAttrs.finalPackage,
            nameSuffix ? "",
            flags ? "",
          }:
          runCommand "${mercurial.pname}${nameSuffix}-tests"
            {
              inherit (mercurial) src;

              SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt"; # needed for git
              MERCURIAL_BASE = mercurial;
              nativeBuildInputs = [
                python
                unzip
                which
                sqlite
                git
                gnupg
              ];

              # https://bz.mercurial-scm.org/show_bug.cgi?id=6887
              propagatedBuildInputs = [ setuptools ];

              postPatch = ''
                patchShebangs .

                for f in **/*.{py,c,t}; do
                  # not only used in shebangs
                  substituteAllInPlace "$f" '/bin/sh' '${stdenv.shell}'
                done

                for f in **/*.t; do
                  substituteInPlace 2>/dev/null "$f" \
                  --replace '*/hg:' '*/*hg*:' \${
                    # paths emitted by our wrapped hg look like ..hg-wrapped-wrapped
                    ""
                  }
                  --replace '"$PYTHON" "$BINDIR"/hg' '"$BINDIR"/hg' ${
                    # 'hg' is a wrapper; don't run using python directly
                    ""
                  }
                done
              '';

              # This runs Mercurial _a lot_ of times.
              requiredSystemFeatures = [ "big-parallel" ];

              # Don't run tests if not-Linux or if cross-compiling.
              meta.broken = !stdenv.hostPlatform.isLinux || stdenv.buildPlatform != stdenv.hostPlatform;
            }
            ''
              addToSearchPathWithCustomDelimiter : PYTHONPATH "${mercurial}/${python.sitePackages}"

              unpackPhase
              cd "$sourceRoot"
              patchPhase

              cat << EOF > tests/blacklists/nix
              # tests enforcing "/usr/bin/env" shebangs, which are patched for nix
              test-run-tests.t
              test-check-shbang.t

              # unstable experimental/unsupported features
              # https://bz.mercurial-scm.org/show_bug.cgi?id=6633#c1
              test-git-interop.t

              # doesn't like the extra setlocale warnings emitted by our bash wrappers
              test-locale.t

              # Python 3.10-3.12 deprecation warning: asyncore
              # https://bz.mercurial-scm.org/show_bug.cgi?id=6727
              test-patchbomb-tls.t

              # Python 3.12 _lsprof module change, breaking profile test
              # https://bz.mercurial-scm.org/show_bug.cgi?id=6846
              test-profile.t

              # Python 3.12 deprecation warning: multi-threaded fork in worker.py
              # https://bz.mercurial-scm.org/show_bug.cgi?id=6892
              test-clone-stream.t
              test-clonebundles.t
              test-fix-topology.t
              test-fix.t
              test-persistent-nodemap.t
              test-profile.t
              test-simple-update.t

              # inverted "suidbit" check runs a section setting the setgid bit,
              # which the Nix sandbox denies, then crashes in the warning path
              test-remotefilelog-permissions.t

              # mmap is disabled on unknown filesystems such as ZFS before 7.3
              # https://www.mercurial-scm.org/repo/hg/rev/475535523012
              test-revlog-mmapindex.t

              EOF

              export HGTEST_REAL_HG="${mercurial}/bin/hg"
              # include tests for native components
              export HGMODULEPOLICY="rust+c"
              # extended timeout necessary for tests to pass on the busy CI workers
              export HGTESTFLAGS="--blacklist blacklists/nix --timeout 1800 -j$NIX_BUILD_CORES ${flags}"
              make check
              touch $out
            '';
      in
      {
        mercurial-tests = makeTests { flags = "--with-hg=$MERCURIAL_BASE/bin/hg"; };
        withExtensions = finalAttrs.passthru.withExtensions (pm: [ pm.hg-evolve ]);

        # consumer packages hg tests, left out of their own builds to avoid cascading mass rebuilds
        pdm-backend = python3Packages.pdm-backend.overridePythonAttrs (old: {
          nativeCheckInputs = old.nativeCheckInputs ++ [ finalAttrs.finalPackage ];
        });
      };
  };

  meta = {
    description = "Fast, lightweight SCM system for very large distributed projects";
    homepage = "https://www.mercurial-scm.org";
    downloadPage = "https://www.mercurial-scm.org/release/";
    changelog = "https://wiki.mercurial-scm.org/Release${lib.versions.majorMinor finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      lukegb
      euxane
      techknowlogick
    ];
    platforms = lib.platforms.unix;
    mainProgram = "hg";
  };
})
