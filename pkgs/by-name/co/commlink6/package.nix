{
  lib,
  fetchFromBitbucket,
  maven,
  jdk25,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  wrapGAppsHook3,
  glib,
  perl,
  rpgframework,
  jre,
  testers,
  writers,
}:

let
  jre' = jre.override { enableJavaFX = true; };

  attachDesktopDep = artifactId: ''
    <dependency>
       <groupId>com.gluonhq.attach</groupId>
       <artifactId>${artifactId}</artifactId>
       <version>''${attach.version}</version>
       <classifier>desktop</classifier>
    </dependency>
  '';

  attachDesktopDeps = lib.concatMapStrings attachDesktopDep [
    "browser"
    "device"
    "display"
    "storage"
  ];

  removePomBlocks =
    tag: artifactId: mode:
    let
      shouldRemove =
        if mode == "all" then
          "1"
        else if mode == "duplicates" then
          "$n > 1"
        else
          throw "removePomBlocks: unknown mode ${mode}";
    in
    ''
      perl -0pi -e '
        my $n = 0;
        s/[ \t]*<${tag}>.*?<\/${tag}>\n?/
          my $b = $&;
          if ($b =~ m{<artifactId>\Q${artifactId}\E<\/artifactId>}) {
            $n++;
            (${shouldRemove}) ? "" : $b;
          } else {
            $b;
          }
        /gse;
      ' Commlink6/pom.xml
    '';
in
maven.buildMavenPackage (finalAttrs: {
  pname = "commlink6";
  version = "1.14.0";

  # shadowrun6-export-pdf 2.0.0-SNAPSHOT is compiled with Java 25 (class file version 69),
  # so the Maven build needs a JDK that can read its module-info.
  mvnJdk = jdk25;

  src = fetchFromBitbucket {
    owner = "rpgframework-cloud";
    repo = "shadowrun-6";
    tag = finalAttrs.version;
    hash = "sha256-mm4L3NIbDVCxQ35wI6Uk9L1icW0teHS4OmiZklDDZpw=";
  };

  mvnHash = "sha256-NMXOXReTGteaPjzqoxjkvG+iAvi0wh+b2Gz0eVYHHhQ=";

  # Commlink6 is a module in the shadowrun-6 reactor.
  # SNAPSHOT/external dependencies (eden-*, shadowrun-common-*, export SNAPSHOTs,
  # update4j-plugin SNAPSHOT) may require patching, vendoring, or additional source builds.
  postPatch = ''
    # Remove duplicate dependency and SNAPSHOT-only updater plugin not needed for the Nix build.
    ${removePomBlocks "dependency" "rpgframework-rules" "duplicates"}
    ${removePomBlocks "plugin" "update4j-plugin" "all"}

    # Gluon Attach desktop implementations are required for ServiceLoader.
    substituteInPlace Commlink6/pom.xml \
      --replace-fail \
      '	</dependencies>' \
      '${attachDesktopDeps}	</dependencies>'
  '';

  mvnParameters = toString [
    "-pl"
    "Commlink6"
    "-am"
    "-Dmaven.test.skip"
    "-Dproject.build.outputTimestamp=1980-01-01T00:00:02Z"
  ];

  nativeBuildInputs = [
    copyDesktopItems
    glib
    makeWrapper
    perl
    wrapGAppsHook3
    rpgframework
  ];

  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/commlink6/lib
    jar="$(find . -path '*/Commlink6/target/*-complete.jar' ! -name 'original-*' | head -n1)"
    if [ -z "$jar" ]; then
      jar="$(find . -path '*/Commlink6/target/*.jar' ! -name 'original-*' ! -name '*-sources.jar' ! -name '*-javadoc.jar' | head -n1)"
    fi
    install -Dm644 "$jar" $out/share/commlink6/commlink6.jar

    # Copy runtime dependencies from the local Maven repository.
    # JavaFX is provided by the JavaFX-enabled JRE; exclude it to avoid conflicts.
    while IFS= read -r dep; do
      install -Dm644 "$dep" "$out/share/commlink6/lib/$(basename "$dep")"
    done < <(
      find .m2 -type f -name '*.jar' \
        ! -name '*-sources.jar' \
        ! -name '*-javadoc.jar' \
        ! -path '*/org/openjfx/*' \
        ! -path '*/de/rpgframework/shadowrun6/commlink6/*' \
        ! -name 'original-*'
    )

    # Gluon Attach desktop implementations are provided via Maven dependencies
    # patched into Commlink6/pom.xml (desktop classifiers).

    # Remove duplicate SNAPSHOT jars when a timestamped build of the same artifact exists.
    for jar in "$out"/share/commlink6/lib/*-SNAPSHOT.jar; do
      [ -e "$jar" ] || continue
      base="$(basename "$jar" -SNAPSHOT.jar)"
      for ts in "$out"/share/commlink6/lib/"$base"-[0-9]*.jar; do
        [ -e "$ts" ] || continue
        rm -f "$jar"
        break
      done
    done

    # Keep only the newest shadowrun6-foundry jar if multiple versions were copied.
    foundry_jars=( "$out"/share/commlink6/lib/shadowrun6-foundry-*.jar )
    if [ "''${#foundry_jars[@]}" -gt 1 ]; then
      printf '%s\n' "''${foundry_jars[@]}" | sort -V | head -n -1 | xargs -r rm -f
    fi

    runHook postInstall
  '';

  postFixup = ''
    classpath="$out/share/commlink6/commlink6.jar:$(ls $out/share/commlink6/lib/*.jar | tr '\n' ':' | sed 's/:$//')"
    makeWrapper ${lib.getExe jre'} $out/bin/commlink6 \
      --add-flags "--add-modules javafx.controls,javafx.graphics,javafx.swing,javafx.fxml" \
      --add-flags "-cp $classpath" \
      --add-flags "de.rpgframework.shadowrun6.comlink.ComLinkStarter" \
      "''${gappsWrapperArgs[@]}"
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "commlink6";
      exec = "commlink6";
      desktopName = "Commlink6";
      comment = finalAttrs.meta.description;
      categories = [
        "Game"
        "Utility"
      ];
    })
  ];

  passthru = {
    fetch-deps = writers.writeBash "fetch-commlink6-deps" ''
      set -euo pipefail

      repoRoot="$(git rev-parse --show-toplevel)"
      pkgAttr="commlink6"
      pkgFile="$repoRoot/pkgs/by-name/co/commlink6/package.nix"

      echo "Building fetched Maven dependencies for $pkgAttr..."
      deps="$(nix-build "$repoRoot" -A "$pkgAttr.fetchedMavenDeps" --no-out-link 2> "$pkgAttr-fetch-deps.stderr.log" || true)"

      if [ -z "$deps" ]; then
        newHash="$(grep 'got:' "$pkgAttr-fetch-deps.stderr.log" | awk '{print $2}' | tail -n1 || true)"
        if [ -n "$newHash" ]; then
          echo "Suggested mvnHash: $newHash"
          sed -i "0,/mvnHash *= *\"[^\"]*\"/{s#mvnHash = \"[^\"]*\"#mvnHash = \"$newHash\"#}" "$pkgFile"
          echo "Updated mvnHash in $pkgFile, rebuilding fetched dependencies..."
          deps="$(nix-build "$repoRoot" -A "$pkgAttr.fetchedMavenDeps" --no-out-link 2> "$pkgAttr-fetch-deps.stderr.log" || true)"
        fi
      fi

      if [ -z "$deps" ]; then
        cat "$pkgAttr-fetch-deps.stderr.log" >&2
        rm -f "$pkgAttr-fetch-deps.stderr.log"
        exit 1
      fi

      rm -f "$pkgAttr-fetch-deps.stderr.log"
      echo "Fetched deps: $deps"
      echo
      echo "Maven dependency hashes (excluding nixpkgs-provided modules):"

      # List artifact files with sha256 hashes, excluding source/javadoc jars,
      # maven metadata, and modules already provided by nixpkgs packages.
      find "$deps/.m2" -type f \
        ! -name '_remote.repositories' \
        ! -name '*.lastUpdated' \
        ! -name 'resolver-status.properties' \
        ! -name 'maven-metadata*.xml' \
        ! -name '*.repositories' \
        ! -path '*/de/rpgframework/rpgframework/*' \
        | sort \
        | while IFS= read -r file; do
          rel="''${file#"$deps"/.m2/}"
          hash="$(nix hash file --sri --type sha256 "$file")"
          printf '%s  %s\n' "$hash" "$rel"
        done
    '';
    tests = lib.recurseIntoAttrs {
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "grep -ao '${finalAttrs.version}' ${finalAttrs.finalPackage}/share/commlink6/commlink6.jar | head -n1";
      };
    };
  };

  meta = {
    description = "Shadowrun 6 character management application";
    homepage = "https://rpgframework.atlassian.net/wiki/spaces/COM6/";
    downloadPage = "https://bitbucket.org/rpgframework-cloud/shadowrun-6/src/master/";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
    ];
    license = lib.licenses.unfree; # Unfree Code was used for development
    maintainers = with lib.maintainers; [ guelakais ];
    mainProgram = "commlink6";
  };
})
