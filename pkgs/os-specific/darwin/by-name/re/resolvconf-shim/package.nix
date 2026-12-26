{
  stdenv,
  lib,
}:
stdenv.mkDerivation {
  pname = "resolvconf-shim";
  version = "0";

  src = ./resolvconf-shim.c;
  dontUnpack = true;

  buildPhase = ''
    runHook preBuild
    clang -dynamiclib -o resolvconf-shim.dylib $src \
      -framework CoreFoundation \
      -framework SystemConfiguration
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/
    mv resolvconf-shim.dylib $out/lib/
    runHook postInstall
  '';

  meta = {
    platforms = lib.platforms.darwin;
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ DimitarNestorov ];
    description = "DYLD_INSERT_LIBRARIES library to intercept `com.apple.SystemConfiguration.configd` lookups";
    longDescription = ''
      Sandboxed macOS builds cannot mach-lookup `com.apple.SystemConfiguration.configd` (SCDynamicStore calls fail). Serve DNS server addresses from `/etc/resolv.conf` instead.
    '';
  };
}
