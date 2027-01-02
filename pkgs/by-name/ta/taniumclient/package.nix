{
  lib,
  stdenv,
  requireFile,
  dpkg,
  patchelf,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "taniumclient";
  version = "7.9.4.6298";

  src = requireFile rec {
    name = "taniumclient_${finalAttrs.version}-debian13_amd64.deb";
    hash = "sha256-b81AoUh6K6ay62b2b7BiVmrrUjrleiu+ldn5iH/sIMw=";
    message = ''
      In Tanium Client Management, select Download Installers > Download Linux Package.
      Extract ${name} from the bundle and import it with:
        nix-store --add-fixed sha256 ${name}
    '';
  };

  nativeBuildInputs = [
    dpkg
    patchelf
  ];

  dontUnpack = true;
  # The vendor signs the bundled libraries, including the FIPS provider.
  # Leave them byte-identical and preserve the executables' $ORIGIN runpath.
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    dpkg-deb -x "$src" payload
    mkdir -p "$out/libexec"
    mv payload/opt/Tanium/TaniumClient "$out/libexec/"
    for exe in TaniumClient TaniumSpawnHelper; do
      patchelf --set-interpreter ${stdenv.cc.bintools.dynamicLinker} "$out/libexec/TaniumClient/$exe"
    done

    runHook postInstall
  '';

  meta = {
    description = "Endpoint management client for the Tanium platform";
    homepage = "https://www.tanium.com/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    maintainers = [ lib.maintainers.cookiemonster ];
    platforms = [ "x86_64-linux" ];
  };
})
