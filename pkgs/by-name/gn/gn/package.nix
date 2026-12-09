{
  stdenv,
  lib,
  fetchgit,
  cctools,
  ninja,
  python3,

  # Note: Please use the recommended version for Chromium stable, i.e. from
  # <nixpkgs>/pkgs/applications/networking/browsers/chromium/info.json
  version ?
    # This is a workaround for update-source-version to be able to update this
    let
      _version = "0-unstable-2026-08-14";
    in
    _version,
  rev ? "e8a8e0932a5e42a99e5896aa58e3b8290f4e5b8c",
  hash ? "sha256-qvQ13Ws2tb4i2Hdu34kBHivYPAn8w06zjLdQgK4BIJg=",
}:

stdenv.mkDerivation {
  pname = "gn";
  inherit version;

  src = fetchgit {
    url = "https://gn.googlesource.com/gn";
    inherit rev hash;
    leaveDotGit = false;
    deepClone = true;
    postCheckout = ''
      pushd "$out"
      mkdir .nix-files
      git rev-parse --short=12 HEAD > .nix-files/REV_SHORT
      # Resemble the upstream-provided `git describe` command:
      #   git describe --match initial-commit | cut -d- -f3
      # by counting revisions to avoid the non-reproducible `fetchTags = true`.
      # Subtract by one to exclude initial-commit.
      # See the function `GenerateLastCommitPosition()` in the source file `build/gen.py`.
      revCount=$(git rev-list --count HEAD)
      echo "$((revCount-1))" > .nix-files/REV_NUM
      cat .nix-files/REV_NUM
      popd
    '';
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    ninja
    python3
  ];
  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    cctools
  ];

  env.NIX_CFLAGS_COMPILE = "-Wno-error";
  # Relax hardening as otherwise gn unstable 2024-06-06 and later fail with:
  # cc1plus: error: '-Wformat-security' ignored without '-Wformat' [-Werror=format-security]
  hardeningDisable = [ "format" ];

  # build/gen.py picks wrong linker from $LD (binutils wrapper)
  # instead of $CXX (gcc) since https://gn-review.googlesource.com/c/gn/+/27780:
  # /nix/store/[...]-binutils-2.46/bin/ld.bfd: unrecognized option '-Wl,--gc-sections'
  postPatch = lib.optionalDrvAttr (lib.versionAtLeast version "0-unstable-2026-11-05") ''
    substituteInPlace build/gen.py \
      --replace-fail "ld = os.environ.get('LD', cxx)" "ld = cxx"
  '';

  configurePhase = ''
    runHook preConfigure

    python build/gen.py --no-last-commit-position
    cat > out/last_commit_position.h << EOF
    #ifndef OUT_LAST_COMMIT_POSITION_H_
    #define OUT_LAST_COMMIT_POSITION_H_

    #define LAST_COMMIT_POSITION_NUM $(<.nix-files/REV_NUM)
    #define LAST_COMMIT_POSITION "$(<.nix-files/REV_NUM) ($(<.nix-files/REV_SHORT))"

    #endif  // OUT_LAST_COMMIT_POSITION_H_
    EOF

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    ninja -v -j $NIX_BUILD_CORES -C out gn

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -vD out/gn "$out/bin/gn"

    runHook postInstall
  '';

  setupHook = ./setup-hook.sh;

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Meta-build system that generates build files for Ninja";
    mainProgram = "gn";
    homepage = "https://gn.googlesource.com/gn";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      marcin-serwin
      emilylange
    ];
  };
}
