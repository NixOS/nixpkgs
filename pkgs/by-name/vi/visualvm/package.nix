{
  stdenv,
  fetchzip,
  lib,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  bashNonInteractive,
  jdk,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "2.2.1";
  pname = "visualvm";

  src = fetchzip {
    url = "https://github.com/visualvm/visualvm.src/releases/download/${finalAttrs.version}/visualvm_${
      builtins.replaceStrings [ "." ] [ "" ] finalAttrs.version
    }.zip";
    sha256 = "sha256-4Ub14FKOp2toMMuIaWJZ2pvE34UJ4m++Psoh8KdCe2M=";
  };

  desktopItems = [
    (makeDesktopItem {
      name = "visualvm";
      exec = "visualvm";
      comment = "Java Troubleshooting Tool";
      desktopName = "VisualVM";
      genericName = "Java Troubleshooting Tool";
      categories = [ "Development" ];
    })
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
  ];

  # Shebangs of bin/visualvm and platform/lib/nbexec
  buildInputs = [ bashNonInteractive ];

  installPhase = ''
    runHook preInstall

    find . -type f -name "*.dll" -o -name "*.exe"  -delete;

    substituteInPlace etc/visualvm.conf \
      --replace "#visualvm_jdkhome=" "visualvm_jdkhome=" \
      --replace "/path/to/jdk" "${jdk.home}" \

    cp -r . $out

    runHook postInstall
  '';

  meta = {
    description = "Visual interface for viewing information about Java applications";
    mainProgram = "visualvm";
    longDescription = ''
      VisualVM is a visual tool integrating several commandline JDK
      tools and lightweight profiling capabilities. Designed for both
      production and development time use, it further enhances the
      capability of monitoring and performance analysis for the Java
      SE platform.
    '';
    homepage = "https://visualvm.github.io";
    license = with lib.licenses; [
      gpl2Plus
      classpathException20
    ];
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      michalrus
      moaxcp
    ];
  };
})
