{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  bashNonInteractive,
  cmake,
  versionCheckHook,
  nixosTests,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "miniupnpc";
  version = "2.3.5";

  src = fetchFromGitHub {
    owner = "miniupnp";
    repo = "miniupnp";
    tag = "miniupnpc_${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-GbxRlYguf79AE1unfgPLGAXOgRbjL9h9h7rghyoBKc8=";
  };

  sourceRoot = "${finalAttrs.src.name}/miniupnpc";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ cmake ];

  # Shebang of external-ip
  buildInputs = [ bashNonInteractive ];

  cmakeFlags = [
    (lib.cmakeBool "UPNPC_BUILD_SHARED" (!stdenv.hostPlatform.isStatic))
    (lib.cmakeBool "UPNPC_BUILD_STATIC" stdenv.hostPlatform.isStatic)
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgram = "${placeholder "out"}/bin/upnpc";
  doInstallCheck = true;

  doCheck = !stdenv.hostPlatform.isFreeBSD;

  postInstall = ''
    mv $out/bin/upnpc-* $out/bin/upnpc
    mv $out/bin/upnp-listdevices-* $out/bin/upnp-listdevices
    mv $out/bin/external-ip.sh $out/bin/external-ip
    chmod +x $out/bin/external-ip
    patchShebangs $out/bin/external-ip
    substituteInPlace $out/bin/external-ip \
      --replace-fail "upnpc" $out/bin/upnpc
  '';

  __darwinAllowLocalNetworking = true;

  passthru.tests = {
    inherit (nixosTests) upnp;
  };

  meta = {
    homepage = "https://miniupnp.tuxfamily.org/";
    description = "Client that implements the UPnP Internet Gateway Device (IGD) specification";
    platforms = with lib.platforms; linux ++ freebsd ++ darwin;
    license = lib.licenses.bsd3;
    mainProgram = "upnpc";
  };
})
