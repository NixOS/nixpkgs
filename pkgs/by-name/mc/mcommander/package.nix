{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  glib,
  gpm,
  file,
  e2fsprogs,
  perl,
  slang,
  libssh2,
  curl,
  samba,
  libarchive,
  mongoc,
  sqlite,
  lua5_4,
  coreutils,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mcommander";
  version = "6.1.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "blue-panels";
    repo = "mcommander";
    tag = "v${finalAttrs.version}";
    hash = "sha256-k6QrquMhgfQnKHtO3UE7RuvUhNcON3ZieYA9H4vtVdY=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    file
    glib
    libssh2
    slang
    gpm
    e2fsprogs
    curl
    samba
    libarchive
    mongoc
    sqlite
    lua5_4
  ];

  configureFlags = [
    "--with-screen=slang"
    "--with-panel-plugins-dir=${placeholder "out"}/lib/mcommander/panel-plugins"
    "--with-editor-plugins-dir=${placeholder "out"}/lib/mcommander/editor-plugins"
    # perl used by the extfs helpers at run time:
    "PERL=${perl}/bin/perl"
    "--enable-mcterm=yes"
    "--enable-lua-plugin=yes"
    "--enable-mctree-magic=yes"
    "--enable-panel-plugin-samba=yes"
    "--enable-panel-plugin-ftp=yes"
    "--enable-panel-plugin-arcmc=yes"
    "--enable-panel-plugin-s3=yes"
    "--enable-panel-plugin-mongo=yes"
    "--enable-panel-plugin-sqlite=yes"
    "--enable-panel-plugin-shell-link=yes"
    "--enable-shell-ssh2=yes"
    "--enable-vfs-sftp=yes"
    # configure arguments have a bunch of build-only dependencies.
    # Avoid their retention in the final closure.
    "--disable-configure-args"
  ];

  outputs = [
    "out"
    "man"
  ];

  postPatch = ''
    substituteInPlace src/filemanager/ext.c \
      --replace-fail /bin/rm ${coreutils}/bin/rm

    # version.sh derives the version from git, which is not available in the
    # source checkout; it keeps the one found in an existing mc-version.h.
    cat > mc-version.h <<EOF
    #ifndef MC_CURRENT_VERSION
    #define MC_CURRENT_VERSION "v${finalAttrs.version}"
    #endif
    EOF
  '';

  # autogen.sh also generates po/POTFILES.in, which gettext needs; skip its
  # own autoreconf call and let autoreconfHook do that part.
  preAutoreconf = ''
    AUTORECONF=true ./autogen.sh
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "M-Commander: Midnight Commander fork with panel plugins, mcstruct and an embedded terminal";
    homepage = "https://github.com/blue-panels/mcommander";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ lapo ];
    mainProgram = "mcommander";
    platforms = lib.platforms.linux;
  };
})
