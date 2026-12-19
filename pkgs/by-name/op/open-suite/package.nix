{
  lib,
  stdenv,
  fetchFromGitHub,
  jdk25,
  makeWrapper,
  nix-update-script,
  chromium,
  chromedriver,
  zap,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "open-suite";
  version = "20261204-123625";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "scottsturrock";
    repo = "open-suite";
    tag = finalAttrs.version;
    hash = "sha256-642KI2eDadht19vPD42Bh0Roz3U+jTLPdPss0s18M+c=";
  };

  nativeBuildInputs = [
    jdk25
    makeWrapper
  ];

  buildPhase = ''
    runHook preBuild

    mkdir -p build dist

    mapfile -t SRCS < <(find src -name '*.java')
    javac -d build -cp "lib/*:build" "''${SRCS[@]}"

    mkdir -p build/opensuite/ui/icons
    cp src/opensuite/ui/icons/*.png build/opensuite/ui/icons/ 2>/dev/null || true

    # Unpack bundled JARs (BouncyCastle, Brotli decoder) into the fat jar
    pushd build
    for j in ../lib/*.jar; do jar xf "$j"; done
    rm -rf META-INF/*.SF META-INF/*.DSA META-INF/*.RSA
    popd

    printf 'Main-Class: opensuite.ui.Main\n' > MANIFEST
    jar cfm dist/opensuite.jar MANIFEST -C build .

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/open-suite $out/bin $out/share/icons/hicolor
    cp dist/opensuite.jar $out/share/open-suite/

    for size in 16 32 64 128 256; do
      mkdir -p $out/share/icons/hicolor/''${size}x''${size}/apps
      cp src/opensuite/ui/icons/opensuite_''${size}.png \
        $out/share/icons/hicolor/''${size}x''${size}/apps/open-suite.png
    done

    install -Dm644 icon/opensuite.desktop $out/share/applications/open-suite.desktop

    mkdir -p "$out/share/open-suite/browser/chrome-linux"
    printf '#!/bin/sh\nexec %s/bin/chromium "$@"\n' "${chromium}" \
      > "$out/share/open-suite/browser/chrome-linux/chrome"
    chmod +x "$out/share/open-suite/browser/chrome-linux/chrome"
    ln -s ${chromedriver}/bin/chromedriver "$out/share/open-suite/browser/chrome-linux/"

    # Build the engine/ directory next to opensuite.jar. ZapEngine finds
    # ZAP by scanning {jar-parent}/engine/ for zap-*.jar. See upstream's fetch-zap.sh.
    mkdir -p "$out/share/open-suite/engine/xml"
    cp ${zap}/share/zap/zap-${zap.version}.jar "$out/share/open-suite/engine/"
    ln -s ${zap}/share/zap/lib "$out/share/open-suite/engine/lib"
    ln -s ${zap}/share/zap/plugin "$out/share/open-suite/engine/plugin"
    ln -s ${zap}/share/zap/lang "$out/share/open-suite/engine/lang"
    ln -s ${zap}/share/zap/db "$out/share/open-suite/engine/db"
    ln -s ${zap}/share/zap/xml/drivers.dtd "$out/share/open-suite/engine/xml/"
    ln -s ${zap}/share/zap/xml/reportCompare.xsl "$out/share/open-suite/engine/xml/"

    makeWrapper ${jdk25}/bin/java $out/bin/open-suite \
      --run "[ \"\$(readlink \"\$HOME/.opensuite/engine\" 2>/dev/null)\" = '$out/share/open-suite/engine' ] || { rm -rf \"\$HOME/.opensuite/engine\" 2>/dev/null; mkdir -p \"\$HOME/.opensuite\"; ln -s '$out/share/open-suite/engine' \"\$HOME/.opensuite/engine\"; }" \
      --add-flags "-XX:MaxRAMPercentage=50 -XX:+UseG1GC -XX:G1PeriodicGCInterval=300000" \
      --add-flags "-jar $out/share/open-suite/opensuite.jar"

    makeWrapper ${zap}/bin/zap $out/bin/zapproxy \
      --add-flags "-daemon -nostdout -port 8080"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Intercepting proxy and web app security testing suite";
    homepage = "https://github.com/scottsturrock/open-suite";
    changelog = "https://github.com/scottsturrock/open-suite/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "open-suite";
    platforms = lib.platforms.all;
  };
})
