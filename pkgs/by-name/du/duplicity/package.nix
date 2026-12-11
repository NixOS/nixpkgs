{
  lib,
  stdenv,
  fetchFromGitLab,
  python3,
  librsync,
  glib,
  ncftp,
  gnupg,
  gnutar,
  par2cmdline,
  util-linux,
  rsync,
  makeWrapper,
  wrapGAppsNoGuiHook,
  gettext,
  getconf,
  testers,
  nix-update-script,
  nixosTests,
}:

let
  self = python3.pkgs.buildPythonApplication rec {
    pname = "duplicity";
<<<<<<< HEAD
<<<<<<< HEAD
    version = "3.0.7";
=======
<<<<<<< HEAD
    version = "3.0.7";
=======
    version = "3.2.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    version = "3.2.2";
=======
    version = "3.0.7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    format = "setuptools";

    src = fetchFromGitLab {
      owner = "duplicity";
      repo = "duplicity";
      rev = "rel.${version}";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-t2YFp/AuQ9xKZSPmNA/IuQYNOcnPO0l8xhXyLBKSuqA=";
=======
<<<<<<< HEAD
      hash = "sha256-t2YFp/AuQ9xKZSPmNA/IuQYNOcnPO0l8xhXyLBKSuqA=";
=======
      hash = "sha256-1kQj2M9iUPozqGjwuEw95hNa5RGun/vj7i8Y5od+cVE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-1kQj2M9iUPozqGjwuEw95hNa5RGun/vj7i8Y5od+cVE=";
=======
      hash = "sha256-t2YFp/AuQ9xKZSPmNA/IuQYNOcnPO0l8xhXyLBKSuqA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    patches = [
      ./keep-pythonpath-in-testing.patch
    ];

    postPatch = ''
      patchShebangs duplicity/__main__.py

      # don't try to use gtar on darwin/bsd
      substituteInPlace testing/functional/test_restart.py \
        --replace-fail 'tarcmd = "gtar"' 'tarcmd = "tar"'
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # tests try to access these files in the sandbox, but can't deal with EPERM
      substituteInPlace testing/unit/test_globmatch.py \
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
        --replace-fail /usr/local/bin /dev \
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        --replace-fail /usr/local/bin /dev \
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        --replace-fail /var/log /test/log
      substituteInPlace testing/unit/test_selection.py \
        --replace-fail /usr/bin /dev
    '';

    disabledTests = [
      # fails on some unsupported backends, e.g.
      # ************* Module duplicity.backends.swiftbackend
      # duplicity/backends/swiftbackend.py:176: [E0401(import-error), SwiftBackend._put] Unable to import 'swiftclient.service'
      "test_pylint"
      "test_black"
    ];

    nativeBuildInputs = [
      makeWrapper
      gettext
      python3.pkgs.wrapPython
      wrapGAppsNoGuiHook
      python3.pkgs.setuptools-scm
      python3.pkgs.pycodestyle
      python3.pkgs.pylint
    ];

    buildInputs = [
      librsync
      # For Gio typelib
      glib
    ];

    pythonPath = with python3.pkgs; [
      b2sdk
      boto3
      idna
      pygobject3
      fasteners
      paramiko
      pexpect
      # Currently marked as broken.
      # pydrive2
    ];

    nativeCheckInputs = [
      gnupg # Add 'gpg' to PATH.
      gnutar # Add 'tar' to PATH.
      librsync # Add 'rdiff' to PATH.
      par2cmdline # Add 'par2' to PATH.
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      util-linux # Add 'setsid' to PATH.
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      getconf
    ]
    ++ (with python3.pkgs; [
      lockfile
      mock
      pexpect
      pytestCheckHook
      fasteners
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      pytest-xdist
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      pytest-xdist
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    ]);

    # Prevent double wrapping, let the Python wrapper use the args in preFixup.
    dontWrapGApps = true;

    preFixup =
      let
        binPath = lib.makeBinPath (
          [
            gnupg
            ncftp
            rsync
          ]
          ++ lib.optionals stdenv.hostPlatform.isDarwin [
            getconf
          ]
        );
      in
      ''
        makeWrapperArgsBak=("''${makeWrapperArgs[@]}")
        makeWrapperArgs+=(
          "''${gappsWrapperArgs[@]}"
          --prefix PATH : "${binPath}"
        )
      '';

    postFixup = ''
      # Restore previous value for tests wrapping in preInstallCheck
      makeWrapperArgs=("''${makeWrapperArgsBak[@]}")
    '';

    preCheck = ''
      # tests need writable $HOME
      HOME=$PWD/.home

      wrapPythonProgramsIn "$PWD/testing/overrides/bin" "''${pythonPath[*]}"
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # librsync is loaded with ctypes
      export DYLD_LIBRARY_PATH="${lib.getLib librsync}/lib''${DYLD_LIBRARY_PATH:+:''${DYLD_LIBRARY_PATH}}"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    '';

    doCheck = true;

    passthru = {
      updateScript = nix-update-script {
        extraArgs = [
          "--version-regex"
          "rel\\.(.*)"
        ];
      };

      tests.version = testers.testVersion {
        package = self;
      };

      tests.nixos = nixosTests.duplicity;
    };

    meta = {
      changelog = "https://gitlab.com/duplicity/duplicity/-/blob/${src.rev}/CHANGELOG.md";
      description = "Encrypted bandwidth-efficient backup using the rsync algorithm";
      homepage = "https://duplicity.gitlab.io/duplicity-web/";
      license = lib.licenses.gpl2Plus;
      mainProgram = "duplicity";
      maintainers = with lib.maintainers; [ corngood ];
    };
  };

in
self
