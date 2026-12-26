{
  lib,
  stdenv,
  python3,
  fetchPypi,
  fetchFromGitHub,
  wget,
  git,
  ripgrep,
  postlight-parser,
  readability-extractor,
  chromium,
  yt-dlp,
  nodejs,
  pnpm,
  uv,
  ffmpeg-headless,
  poppler-utils,
  gallery-dl,
  unzip,
  runtimeShell,
  versionCheckHook,
  nix-update-script,
  # Extra Python packages to add to the archivebox environment (e.g., abx-compatible plugins)
  extraPackages ? (_ps: [ ]),
}:

let
  python = python3.override {
    self = python;
    packageOverrides = _: super: {
      # ArchiveBox 0.9.x requires Django >= 6.0
      django = super.django_6;
      # Daphne's startup-timeout tests can leave a live server for multiprocessing shutdown to join.
      daphne = super.daphne.overridePythonAttrs (oldAttrs: {
        patches = (oldAttrs.patches or [ ]) ++ [ ./daphne-startup-cleanup.patch ];
      });
      # abx-dl excludes psutil 7.2.2; align every ArchiveBox dependency path.
      psutil = super.psutil.overridePythonAttrs (oldAttrs: rec {
        version = "7.2.1";
        src = fetchPypi {
          pname = oldAttrs.pname;
          inherit version;
          hash = "sha256-91g67FkEhbQ8pgHdnOoNzWW9e7IdMO9N2/Tqa17RvdM=";
        };
        meta = oldAttrs.meta // {
          changelog = "https://github.com/giampaolo/psutil/blob/release-${version}/HISTORY.rst";
        };
      });
    };
  };
  pythonDependencies =
    with python.pkgs;
    [
      ### Django libraries
      setuptools
      django
      daphne
      django-ninja
      django-extensions
      django-signal-webhooks
      django-admin-data-views
      django-object-actions
      django-taggit
      bleach

      ### CLI / Logging
      click
      rich
      rich-click
      ipython

      ### Host OS / System
      supervisor
      platformdirs
      py-machineid
      atomicwrites
      browser-cookie3
      psycopg
      toml

      ### Base types
      pydantic
      pydantic-settings
      base32-crockford
      uuid7

      ### Static typing
      django-stubs

      ### API clients
      requests
      sonic-client

      ### Parsers
      dateparser
      croniter
      tzdata
      w3lib

      ### Binary / Package management
      abxbus
      abxpkg
      abx-plugins
      abx-dl
    ]
    ++ lib.flatten (lib.attrValues python.pkgs.abx-plugins.optional-dependencies)
    ++ (extraPackages python.pkgs);
in

python.pkgs.buildPythonApplication (finalAttrs: {
  pname = "archivebox";
  version = "0.9.73";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ArchiveBox";
    repo = "ArchiveBox";
    rev = "6f5d2f60a01a7ca1171d3b3ddac3310d13c47fab";
    hash = "sha256-gzg7CTUT0tD0LwRYT1MIFPPGR5Z70mwpSYenW8QMbGk=";
  };

  build-system = with python.pkgs; [
    pdm-backend
  ];

  # Dependencies are ordered the same way that upstream does in their pyproject.toml
  # so that it is easier to tell if dependencies are added/removed on upgrade
  dependencies = pythonDependencies;

  optional-dependencies = {
    ldap = with python.pkgs; [
      python-ldap
      django-auth-ldap
    ];
    debug = with python.pkgs; [
      django-debug-toolbar
      djdt-flamegraph
      ipdb
      requests-tracker
      django-autotyping
    ];
  };

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  # The mercury hook needs a postlight-parser executable that reports its
  # version (for abxpkg) and has the parser's dist/ next to it (it loads
  # dist/mercury.js directly). Upstream's CLI prints no version, so wrap it.
  postInstall = ''
    mercury=$out/libexec/archivebox/postlight-parser
    mkdir -p $mercury
    ln -s ${postlight-parser}/lib/node_modules/@postlight/parser/dist $mercury/dist
    cat > $mercury/postlight-parser <<EOF
    #!${runtimeShell}
    case "\$1" in
      --version | -v | -V) echo "postlight-parser ${postlight-parser.version}"; exit 0 ;;
    esac
    exec ${lib.getExe nodejs} ${postlight-parser}/lib/node_modules/@postlight/parser/cli.js "\$@"
    EOF
    chmod +x $mercury/postlight-parser
  '';

  makeWrapperArgs = [
    # ArchiveBox resolves supervisord through PATH before starting its workers.
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [
      python.pkgs.supervisor
      # Chrome Web Store extensions (singlefile, ublock, ...) are unpacked with unzip.
      unzip
      # Several JavaScript hooks look up `node` on PATH.
      nodejs
    ]}"
    # PEP 723 hooks launched through abxpkg run in an isolated interpreter.
    # Expose ArchiveBox's declared Python dependencies to those hook processes.
    "--prefix"
    "PYTHONPATH"
    ":"
    "${python.pkgs.makePythonPath pythonDependencies}:${placeholder "out"}/${python.sitePackages}"
    # abx-plugins resolves each tool through `<NAME>_BINARY` and installs
    # anything missing at runtime. Binaries downloaded that way (Node.js,
    # Chrome, ...) cannot run on NixOS, so point every plugin that is enabled
    # by default at a Nix-provided binary. `--set-default` keeps them
    # overridable from the environment / services.archivebox.settings.
    "--set-default"
    "NODE_BINARY"
    "${lib.getExe nodejs}"
    "--set-default"
    "NPM_BINARY"
    "${lib.getExe' nodejs "npm"}"
    # Pure JavaScript helpers (puppeteer, defuddle, liteparse, ...) are still
    # installed into the data directory at runtime with pnpm, and Python
    # helpers (forum-dl, papers-dl, trafilatura, ...) with uv.
    "--set-default"
    "PNPM_BINARY"
    "${lib.getExe pnpm}"
    "--set-default"
    "UV_BINARY"
    "${lib.getExe uv}"
    "--set-default"
    "UV_PYTHON_DOWNLOADS"
    "never"
    "--set-default"
    "UNZIP_BINARY"
    "${lib.getExe unzip}"
    "--set-default"
    "RIPGREP_BINARY"
    "${lib.getExe ripgrep}"
    "--set-default"
    "WGET_BINARY"
    "${lib.getExe wget}"
    "--set-default"
    "GIT_BINARY"
    "${lib.getExe git}"
    "--set-default"
    "YTDLP_BINARY"
    "${lib.getExe yt-dlp}"
    "--set-default"
    "FFMPEG_BINARY"
    "${lib.getExe ffmpeg-headless}"
    "--set-default"
    "GALLERYDL_BINARY"
    "${lib.getExe gallery-dl}"
    "--set-default"
    "PDFTOPPM_BINARY"
    "${lib.getExe' poppler-utils "pdftoppm"}"
    "--set-default"
    "READABILITY_BINARY"
    "${lib.getExe readability-extractor}"
    "--set-default"
    "MERCURY_BINARY"
    "${placeholder "out"}/libexec/archivebox/postlight-parser/postlight-parser"
    # No Sonic server is shipped; ripgrep is the default search backend.
    "--set-default"
    "SEARCH_BACKEND_SONIC_ENABLED"
    "False"
    # LiteParse always requires tesseract and imagemagick (even with OCR off);
    # leave it opt-in to keep the closure small.
    "--set-default"
    "LITEPARSE_ENABLED"
    "False"
  ]
  ++ (
    if (lib.meta.availableOn stdenv.hostPlatform chromium) then
      [
        "--set-default"
        "CHROME_BINARY"
        "${lib.getExe chromium}"
      ]
    else
      [
        "--set-default"
        "CHROME_ENABLED"
        "False"
      ]
  );

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Open source self-hosted web archiving";
    longDescription = ''
      ArchiveBox is a powerful, self-hosted internet archiving solution to collect, save,
      and view websites offline. It supports multiple output formats (WARC, HTML, PDF,
      screenshot, and more) and can be extended with plugins via the abx-plugins ecosystem.
    '';
    homepage = "https://archivebox.io";
    changelog = "https://github.com/ArchiveBox/ArchiveBox/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ philocalyst ];
    platforms = lib.platforms.unix;
    mainProgram = "archivebox";
  };
})
