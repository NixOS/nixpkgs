{
  lib,
  stdenv,
  fetchurl,
  lvm2,
  json_c,
  asciidoctor,
  openssl,
  libuuid,
  pkg-config,
  popt,
  nixosTests,
  libargon2,
  testers,
  systemd,
  withSystemdTokens ? !stdenv.hostPlatform.isStatic,
  withInternalArgon2 ? false,

  # Programs enabled by default upstream are implicitly enabled unless
  # manually set to false.
  programs ? { },
  # The release tarballs contain precomputed manpage files, so we don't need
  # to run asciidoctor on the man sources. By avoiding asciidoctor, we make
  # the bare NixOS build hash independent of changes to the ruby ecosystem,
  # saving mass-rebuilds.
  rebuildMan ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cryptsetup";
  version = "2.8.9";

  outputs = [
    "bin"
    "out"
    "dev"
    "man"
  ];
  separateDebugInfo = true;

  src = fetchurl {
    url =
      "mirror://kernel/linux/utils/cryptsetup/v${lib.versions.majorMinor finalAttrs.version}/"
      + "cryptsetup-${finalAttrs.version}.tar.xz";
    hash = "sha256-hmcIWk9ZF0kolItQG0oqaPfxzOHP5GFwuPQPplNHQrM=";
  };

  patches = [
    # Allow reading tokens from a relative path, see #167994
    ./relative-token-path.patch
  ];

  postPatch = ''
    patchShebangs tests

    # O_DIRECT is filesystem dependent and fails in a sandbox (on tmpfs)
    # and on several filesystem types (btrfs, zfs) without sandboxing.
    # Remove it, see discussion in #46151
    substituteInPlace tests/unit-utils-io.c --replace-fail "| O_DIRECT" ""
  '';

  env = lib.optionalAttrs (stdenv.cc.isGNU && !stdenv.hostPlatform.isStatic) {
    NIX_LDFLAGS = "-lgcc_s";
  };

  configureFlags = [
    "--with-crypto_backend=openssl"
    "--disable-ssh-token"
    "--with-tmpfilesdir=${placeholder "out"}/lib/tmpfiles.d"
  ]
  ++ lib.optionals (!rebuildMan) [
    "--disable-asciidoc"
  ]
  ++ lib.optionals (!withInternalArgon2) [
    "--enable-libargon2"
  ]
  ++ lib.optionals stdenv.hostPlatform.isStatic [
    "--disable-external-tokens"
    # We have to override this even though we're removing token
    # support, because the path still gets included in the binary even
    # though it isn't used.
    "--with-luks2-external-tokens-path=/"
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isStatic && withSystemdTokens) [
    "--with-luks2-external-tokens-path=${systemd}/lib/cryptsetup"
  ]
  ++ (lib.mapAttrsToList (lib.flip lib.enableFeature)) programs;

  nativeBuildInputs = [ pkg-config ] ++ lib.optionals rebuildMan [ asciidoctor ];
  propagatedBuildInputs = [
    lvm2
    json_c
    openssl
    libuuid
    popt
  ]
  ++ lib.optional (!withInternalArgon2) libargon2;

  strictDeps = true;

  enableParallelBuilding = true;

  postFixup = lib.optionalString withSystemdTokens ''
    patchelf --add-rpath ${systemd}/lib/cryptsetup $out/lib/libcryptsetup.so
  '';

  # The test [7] header backup in compat-test fails with a mysterious
  # "out of memory" error, even though tons of memory is available.
  # Issue filed upstream: https://gitlab.com/cryptsetup/cryptsetup/-/issues/763
  doCheck = !stdenv.hostPlatform.isMusl;

  passthru = {
    tests = {
      nixos = lib.optionalAttrs stdenv.hostPlatform.isLinux (
        lib.recurseIntoAttrs (
          lib.filterAttrs (name: _value: lib.hasPrefix "luks" name) nixosTests.installer
        )
      );
      pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    };
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://gitlab.com/cryptsetup/cryptsetup/";
    description = "LUKS for dm-crypt";
    changelog = "https://gitlab.com/cryptsetup/cryptsetup/-/raw/v${finalAttrs.version}/docs/v${finalAttrs.version}-ReleaseNotes";
    license = lib.licenses.gpl2Plus;
    mainProgram = "cryptsetup";
    maintainers = with lib.maintainers; [
      numinit
    ];
    platforms = with lib.platforms; linux;
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "cryptsetup_project" finalAttrs.version;
    pkgConfigModules = [ "libcryptsetup" ];
  };
})
