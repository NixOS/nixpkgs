{
  lib,
  stdenv,
  fetchsvn,
  gtk3,
  makeWrapper,
  jre,
  libxxf86vm,
  extraJavaOpts ? "-Djosm.restart=true -Djava.net.useSystemProxies=true",
  ant,
  stripJavaArchivesHook,
  jdk,
  replaceVars,
}:
let
  pname = "josm";
  version = "19700";
  # Needed as of version 19017.
  baseJavaOpts = toString [
    "--add-exports=java.base/sun.security.action=ALL-UNNAMED"
    "--add-exports=java.desktop/com.sun.imageio.plugins.jpeg=ALL-UNNAMED"
    "--add-exports=java.desktop/com.sun.imageio.spi=ALL-UNNAMED"
  ];
  src = fetchsvn {
    url = "https://josm.openstreetmap.de/svn/trunk/";
    rev = "${version}";
    sha256 = "sha256-eJucmOsL35f6hAHclXIf8DPQ702hl2mkOMPC2H9C3VA=";
  };

  # Fetch libraries using a fixed output derivation
  rdeps = stdenv.mkDerivation {
    name = "josm-${version}-deps";
    inherit src;

    nativeBuildInputs = [
      ant
      jdk
    ];

    buildPhase = ''
      ant -Divy.default.ivy.user.dir="$NIX_BUILD_TOP/.ivy2" bootstrap-workspace
      ant -Divy.default.ivy.user.dir="$NIX_BUILD_TOP/.ivy2" resolve
    '';

    installPhase = ''
      mkdir -p $out/lib
      cp -r $NIX_BUILD_TOP/.ivy2/* $out/lib
      cp -r tools/ $out/lib
      # Remove timestamps from various files
      sed -r -i "/^#(Mon|Tue|Wed|Thu|Fri|Sat|Sun).*/d" $(find $out/lib -type f -name \*.properties)
      # These ones seem to be time within the build?
      sed -r -i "s/time=\"[0-9]*\"/time=\"2\"/" $(find $out/lib -type f -name \*.xml)
      sed -r -i "s/date=\"[0-9]*\"/date=\"19800101000000\"/" $(find $out/lib -type f -name \*.xml)
      chmod -R 755 $out/lib
    '';

    outputHashMode = "recursive";
    outputHashAlgo = "sha256";
    outputHash =
      if stdenv.hostPlatform.isLinux then
        "sha256-A0MVkTiilm44m2WgefpHOV5xbd0grtk+RnPP6p8y4Mw="
      else
        "sha256-NYrTfx2Fd8q9upi9ksqX6SCqbCrWkUyGB+FoNhgUGO8=";

    meta.sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
  };

in
stdenv.mkDerivation {
  inherit pname version src;

  patches = [
    ./fix-ivy.diff # Prevent ant from fetching ivy when in isolated network
    (replaceVars ./fix-build-details.diff {
      # Gets build details from here instead of git/svn
      inherit version;
    })
  ];

  postPatch = ''
    mkdir -p $NIX_BUILD_TOP/.ivy2/cache ./tools/
    cp -r ${rdeps}/lib/cache/* $NIX_BUILD_TOP/.ivy2/cache
    cp -r ${rdeps}/lib/tools/* ./tools/
    chmod -R 755 $NIX_BUILD_TOP/.ivy2/cache/
  '';

  nativeBuildInputs = [
    makeWrapper
    ant
    jdk
    stripJavaArchivesHook
  ];
  buildInputs = lib.optionals (!stdenv.hostPlatform.isDarwin) [ jre ];

  buildPhase = ''
    runHook preBuild
    ant dist -Doffline=true -Divy.default.ivy.user.dir="$NIX_BUILD_TOP/.ivy2"
    runHook postBuild
  '';

  installPhase = ''
    ${lib.optionalString stdenv.hostPlatform.isLinux "cp -r native/linux/tested/usr/share $out"}
    install -Dm644 ./dist/josm-custom.jar $out/share/josm/josm.jar

    # Add libXxf86vm to path because it is needed by at least Kendzi3D plugin
    # The GTK file chooser needs the gtk3 gsettings schemas
    makeWrapper ${jre}/bin/java $out/bin/josm ${lib.optionalString stdenv.hostPlatform.isLinux ''--prefix LD_LIBRARY_PATH ":" "${libxxf86vm}/lib"''} \
      --add-flags "${baseJavaOpts} ${extraJavaOpts} -jar $out/share/josm/josm.jar" \
      --prefix XDG_DATA_DIRS : "${gtk3}/share/gsettings-schemas/${gtk3.name}" \
      --prefix _JAVA_AWT_WM_NONREPARENTING : 1 \
      --prefix _JAVA_OPTIONS " " "-Dawt.useSystemAAFontSettings=gasp"
  '';

  passthru = {
    inherit rdeps;
    updateScript = ./update.sh;
  };

  meta = {
    description = "Extensible editor for OpenStreetMap";
    homepage = "https://josm.openstreetmap.de/";
    changelog = "https://josm.openstreetmap.de/wiki/Changelog";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      rycee
      sikmir
      starsep
    ];
    platforms = lib.platforms.all;
    mainProgram = "josm";
  };
}
