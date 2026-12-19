{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  boost,
  build2,
  ftxui,
  libblake3,
  libodb,
  libodb-sqlite,
  makeBinaryWrapper,
  miniz,
  nix-update-script,
  openssl,
  quill-log,
  steam,
  versionCheckHook,
  writeShellScript,
}:

let
  # The pregenerated database code only works with ODB 2.6, bpkg and bdep still need 2.5
  libodb_2_6 = libodb.overrideAttrs (
    finalAttrs: _: {
      version = "2.6.0";
      src = fetchurl {
        url = "https://pkg.cppget.org/1/stable/odb/libodb-${finalAttrs.version}.tar.gz";
        hash = "sha256-2+v3LVCzvCO22vt7JEIlLZ939Lq1Tic91JIgeASOfBo=";
      };
    }
  );
  libodb-sqlite_2_6 = (libodb-sqlite.override { libodb = libodb_2_6; }).overrideAttrs (
    finalAttrs: _: {
      version = "2.6.0";
      src = fetchurl {
        url = "https://pkg.cppget.org/1/stable/odb/libodb-sqlite-${finalAttrs.version}.tar.gz";
        hash = "sha256-0VPZ8KTXhqktH/gLQ3OHqmhvSpnqo+eZoYfnK600CF4=";
      };
    }
  );

  # Proton and the Companion helper from the game files need a FHS environment
  fhsEnv = steam.buildRuntimeEnv {
    name = "iw4x-launcher-env";
    runScript = writeShellScript "iw4x-launcher-env" ''
      exec "$@"
    '';
    # Used by Wine, Proton does not run in the Steam Linux Runtime here
    extraLibraries = pkgs: [
      pkgs.SDL2
      pkgs.libgcrypt
      pkgs.libxcomposite
      pkgs.libxxf86vm
    ];
    # The launcher exits after starting the game
    dieWithParent = false;
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "iw4x-launcher";
  version = "1.1.8";

  src = fetchFromGitHub {
    owner = "iw4x";
    repo = "launcher";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uXYiS0+ZquVxlF53EGDvVQl8EK92q+DHKnQ9X1fAtNw=";
  };

  sourceRoot = "${finalAttrs.src.name}/launcher";

  postPatch = ''
    # Header-only libraries have nothing to link against.
    sed -i -E '/^import .*%lib\{(boost_asio|boost_beast|quill)\}/d' launcher/buildfile
    substituteInPlace launcher/buildfile \
      --replace-fail "libboost-system%lib{boost_system}" "libboost-filesystem%lib{boost_filesystem}"

    # Do not bind to old glibc symbol versions.
    substituteInPlace launcher/buildfile \
      --replace-fail "glibc = (\$tsys == 'linux-gnu' && \$tcpu == 'x86_64')" "glibc = false"

    # Patch to make the launcher build with quill 14.1.0. Can be removed after https://github.com/iw4x/launcher/pull/84 is merged.
    substituteInPlace launcher/launcher-log.cxx \
      --replace-fail "quill::ClockSourceType::System" "quill::ClockSource::system ()"

    # Patch to make the launcher build with quill 14.1.0. Can be removed after https://github.com/iw4x/launcher/pull/84 is merged.
    substituteInPlace launcher/launcher-log.hxx \
      --replace-fail "quill::log (q, \"\", L, f, l, static_cast<A&&> (a)...);" "quill::log<quill::Logger, A...> (q, L, f, static_cast<A&&> (a)..., l);"

    # The game is in the working directory, not next to the launcher. Can be removed after https://github.com/iw4x/launcher/issues/83 is resolved.
    substituteInPlace launcher/launcher.cxx \
      --replace-fail "  reanchor_cwd ();" "" \
      --replace-fail "launcher must be in Modern Warfare 2 directory, " "launcher must be run from the Modern Warfare 2 directory, " \
      --replace-fail "next to iw4mp.exe" "which contains iw4mp.exe"
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    build2
    makeBinaryWrapper
  ];

  buildInputs = [
    boost
    ftxui
    libblake3
    libodb_2_6
    libodb-sqlite_2_6
    miniz
    openssl
    quill-log
  ];

  shareDocName = "iw4x-launcher";

  build2ConfigureFlags = [
    "config.cc.libs+=-lsqlite3"
  ];

  postInstall = ''
    mkdir -p $out/libexec
    mv $out/bin/iw4x-launcher $out/libexec/iw4x-launcher
    makeWrapper ${lib.getExe fhsEnv} $out/bin/iw4x-launcher \
      --add-flags "$out/libexec/iw4x-launcher --no-self-update --no-shortcuts"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  # The wrapper cannot run in the sandbox
  versionCheckProgram = "${placeholder "out"}/libexec/iw4x-launcher";

  passthru.updateScript = nix-update-script {
    # Skip the alpha and beta releases, they are not marked as prereleases
    extraArgs = [
      "--use-github-releases"
      "--version-regex=^v([0-9.]+)$"
    ];
  };

  meta = {
    description = "Official launcher for the IW4x mod";
    homepage = "https://iw4x.io";
    downloadPage = "https://github.com/iw4x/launcher";
    changelog = "https://github.com/iw4x/launcher/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ andrewfield ];
    mainProgram = "iw4x-launcher";
    broken = !(stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isx86_64);
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
