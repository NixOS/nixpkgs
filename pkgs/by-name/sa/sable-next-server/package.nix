{
  sable-next-unwrapped,
  rustPlatform,
  nixosTests,
  aws-lc,
  cacert,
  gdk-pixbuf,
  glib,
  gtk3,
  openssl,
  pango,
  pkg-config,
  sqlcipher,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sable-next-server";
  inherit (sable-next-unwrapped)
    version
    src
    patches
    cargoDeps
    ;

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
    # It is sad that the server has to depend on desktop stuff, but because of Sable's dependency
    # graph this currently cannot be solved
    gdk-pixbuf
    glib
    gtk3
    openssl
    pango
    sqlcipher
    zstd
  ];

  nativeCheckInputs = [
    cacert
  ];

  cargoBuildFlags = [
    "-p"
    "sable-server"
  ];

  buildAndTestSubdir = "crates/sable-server";

  env = {
    LIBSQLITE3_SYS_USE_PKG_CONFIG = true;
    SABLE_BUILD_FLAVOR = "stable";
    VERSION = finalAttrs.version;
    ZSTD_SYS_USE_PKG_CONFIG = true;
  };

  passthru.tests = {
    inherit (nixosTests) sable;
  };

  meta = {
    inherit (sable-next-unwrapped.meta)
      description
      homepage
      changelog
      license
      maintainers
      ;

    mainProgram = "sable-server";
  };
})
