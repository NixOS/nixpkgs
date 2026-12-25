{
  lib,
  pkgsStatic,
  openshell,
  versionCheckHook,
}:

# the drivers mount this binary into arbitrary container images
pkgsStatic.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "openshell-sandbox";
  # the gateway and the sandbox must come from the same release
  inherit (openshell) version src cargoHash;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkgsStatic.buildPackages.pkg-config
    pkgsStatic.rustPlatform.bindgenHook
  ];

  buildInputs = [ pkgsStatic.aws-lc ];

  postPatch = ''
    substituteInPlace Cargo.toml \
      --replace-fail 'version = "0.0.0"' 'version = "${finalAttrs.version}"'
  '';

  cargoBuildFlags = [
    "--package"
    "openshell-sandbox"
  ];

  # the unit tests build libc::msghdr by literal, which does not compile on musl
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    inherit (openshell.meta)
      changelog
      homepage
      license
      maintainers
      ;
    description = "Static sandbox runtime that OpenShell compute drivers mount into workloads";
    mainProgram = "openshell-sandbox";
    platforms = lib.platforms.linux;
  };
})
