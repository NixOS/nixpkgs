{
  lib,
  stdenv,
  fetchurl,

  autoPatchelfHook,
  makeBinaryWrapper,
  unzip,
  sdl3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "terraria-server";
  version = "1.4.6.1";
  urlVersion = lib.replaceStrings [ "." ] [ "" ] finalAttrs.version;

  src = fetchurl {
    url = "https://terraria.org/api/download/pc-dedicated-server/terraria-server-${finalAttrs.urlVersion}.zip";
    hash = "sha256-D7WG378rzuRIYSyQdoZI2JUy7tarNFqtu7CCn51EdHY=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeBinaryWrapper
    unzip
  ];

  buildInputs = [
    stdenv.cc.cc.libgcc
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r Linux $out/
    chmod +x "$out/Linux/TerrariaServer.bin.x86_64"

    makeWrapper "$out/Linux/TerrariaServer.bin.x86_64" "$out/bin/TerrariaServer" \
      --prefix LD_LIBRARY_PATH : "$out/Linux/lib64" # for some reason the search path is not working by default

    # use our own SDL3 library
    rm $out/Linux/lib64/libSDL3.so.0
    ln -s ${lib.getLib sdl3}/lib/libSDL3.so.0 $out/Linux/lib64/libSDL3.so.0

    runHook postInstall
  '';

  meta = {
    homepage = "https://terraria.org";
    description = "Dedicated server for Terraria, a 2D action-adventure sandbox";
    platforms = [ "x86_64-linux" ];
    license = lib.licenses.unfree;
    mainProgram = "TerrariaServer";
    maintainers = with lib.maintainers; [
      tomasajt
    ];
  };
})
