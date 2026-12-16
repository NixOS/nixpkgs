{
  lib,
  stdenv,
  installShellFiles,
  fetchFromTangled,
  zig_0_15,
  versionCheckHook,
}:

let
  zig = zig_0_15;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "lsr";
  version = "1.0.0-unstable-2026-05-25";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromTangled {
    did = "did:plc:7sufqp5jkgsrtsit7gd5wpo2";
    rev = "99d15e5be3301e14f35d1e88c3fd0b1b47f1d988";
    hash = "sha256-9lBum5o9DI5HmkdjmueSbWuL9zfStSNMDOj28Jn917M=";
  };

  zigDeps = zig.fetchDeps {
    inherit (finalAttrs) src pname version;
    hash = "sha256-MehrWdJJof0XhABqLZ+teOeVOu/MfzvPsoQfQ0z6rp8=";
  };

  postConfigure = ''
    ln -s ${finalAttrs.zigDeps} "$ZIG_GLOBAL_CACHE_DIR/p"
  '';

  nativeBuildInputs = [
    installShellFiles
    zig
  ];

  # re-enable when back on a versioned release
  doInstallCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    homepage = "https://tangled.sh/@rockorager.dev/lsr";
    description = "ls but with io_uring";
    changelog = "https://tangled.sh/@rockorager.dev/lsr/tags";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ddogfoodd ];
    platforms = lib.platforms.linux;
    mainProgram = "lsr";
  };
})
