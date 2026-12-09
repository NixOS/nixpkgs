{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  mill,
  jdk,
  bashNonInteractive,
  makeWrapper,
  jq,
  coreutils,
  gnugrep,
  gnused,
  findutils,
  antigravity-cli,
  claude-code,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  nix-update-script,
  enableAgy ? false,
  enableClaudeCode ? false,
  javaOpts ? [ ],
}:

let
  millWithJdk = mill.override { jre = jdk; };
  javaOptsStr = if builtins.isList javaOpts then lib.concatStringsSep " " javaOpts else javaOpts;

  runtimePath = [
    coreutils
    gnugrep
    gnused
    findutils
  ]
  ++ lib.optional enableAgy antigravity-cli
  ++ lib.optional enableClaudeCode claude-code;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "atc";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "lampepfl";
    repo = "atc";
    tag = finalAttrs.version;
    hash = "sha256-MqrbilZqt0jPDpD3e4kCsD+4gME0btVn0RrnAzsKBM0=";
  };

  depHash = "sha256-OXVbRBIyqcLihlCXNld52Ow96q/dP1iEITCZEUCEkAI=";

  __structuredAttrs = true;

  # Fixed-output derivation that runs `mill __.prepareOffline` and exports the
  # populated Coursier cache (verifying all cached files listed in
  # `out/*/prepareOffline.json`) as a content-addressed derivation.
  millCache = stdenvNoCC.mkDerivation (finalAttrsMill: {
    pname = "${finalAttrs.pname}-mill-cache";
    inherit (finalAttrs) version src;

    strictDeps = true;

    nativeBuildInputs = [
      millWithJdk
      jdk
      jq
    ];

    outputHashAlgo = "sha256";
    outputHashMode = "recursive";
    outputHash = finalAttrs.depHash;
    __structuredAttrs = true;

    dontConfigure = true;
    dontFixup = true;

    buildPhase = ''
      runHook preBuild

      export HOME="$TMPDIR/home"
      export XDG_CACHE_HOME="$TMPDIR/xdg-cache"
      export COURSIER_CACHE="$TMPDIR/coursier"
      mkdir -p "$HOME" "$XDG_CACHE_HOME" "$COURSIER_CACHE"

      # On macOS, OpenJDK reads user.home from getpwuid rather than $HOME
      # (which is /var/empty in the Nix sandbox).
      JAVA_TOOL_OPTIONS="-Duser.home=$HOME" \
        mill --no-daemon __.prepareOffline

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p "$out"

      # Copy the Coursier cache populated by `mill __.prepareOffline` (including Mill's
      # launcher daemon, meta-build, and module POMs/JARs/checksums), dropping transient
      # lock, partial, error, and freshness-check files so the FOD stays reproducible.
      cp -r "$COURSIER_CACHE/." "$out/"
      find "$out" -type f \( \
        -name '*.lock' -o \
        -name '*.part' -o \
        -name '*.ttl' -o \
        -name '*.checked' -o \
        -name '*.error' \
      \) -delete
      find "$out" -type d -empty -delete

      # Ensure every cached artifact reported by `out/*/prepareOffline.json` is captured.
      jq -r --arg cache "$COURSIER_CACHE" '
        .value[]
        | if contains("::$COURSIER/") then split("::$COURSIER/")[1]
          elif contains(":" + $cache + "/") then split(":" + $cache + "/")[1]
          else empty
          end
      ' out/*/prepareOffline.json \
        | sort -u \
        | while IFS= read -r rel; do
            if [[ ! -f "$out/$rel" && -f "$COURSIER_CACHE/$rel" ]]; then
              install -Dm644 "$COURSIER_CACHE/$rel" "$out/$rel"
            fi
          done

      runHook postInstall
    '';
  });

  strictDeps = true;

  nativeBuildInputs = [
    millWithJdk
    jdk
    makeWrapper
  ];

  buildInputs = [
    bashNonInteractive
  ];

  dontConfigure = true;

  buildPhase =
    assert lib.assertMsg (lib.versionAtLeast jdk.version "21") ''
      atc requires Java 21 or newer, but ${jdk.name} is ${jdk.version}
    '';
    ''
      runHook preBuild

      export HOME="$TMPDIR/home"
      export XDG_CACHE_HOME="$TMPDIR/xdg-cache"
      export COURSIER_CACHE="$TMPDIR/coursier"
      mkdir -p "$HOME" "$XDG_CACHE_HOME"
      cp -r "${finalAttrs.millCache}" "$COURSIER_CACHE"
      chmod -R u+w "$COURSIER_CACHE"

      # On macOS, OpenJDK reads user.home from getpwuid rather than $HOME
      # (which is /var/empty in the Nix sandbox). Scope to mill so it does not
      # leak into `atc rebuild-cache` in installPhase.
      JAVA_TOOL_OPTIONS="-Duser.home=$HOME" \
        mill --no-daemon --offline dist

      runHook postBuild
    '';

  installPhase = ''
    runHook preInstall

    cacheDir="$out/share/atc/jars"
    install -Dm644 out/dist.dest/atc.jar "$cacheDir/atc.jar"
    install -Dm644 out/dist.dest/atc-lib.jar "$cacheDir/atc-lib.jar"
    printf 'nix|v%s\n' "${finalAttrs.version}" > "$cacheDir/release.txt"

    install -Dm755 atc "$out/libexec/atc"
    patchShebangs "$out/libexec/atc"

    # Match Nix's canonical store mtime (1970-01-01 00:00:01 UTC) before training
    # the AOT/CDS startup cache so the JVM does not reject the cache for a changed
    # jar timestamp after Nix finalizes the store path.
    TZ=UTC touch -t 197001010000.01 "$cacheDir/atc.jar" "$cacheDir/atc-lib.jar"

    # Pre-build the JVM startup cache matching this Nix JDK, release, and javaOpts
    # before placing the distro.txt marker.
    HOME="$TMPDIR/home" \
    PATH="${
      lib.makeBinPath [
        jdk
        coreutils
        gnugrep
        gnused
        findutils
      ]
    }:$PATH" \
    ATC_CACHE_DIR="$cacheDir" \
    ATC_JAVA_OPTS=${lib.escapeShellArg javaOptsStr} \
      "$out/libexec/atc" rebuild-cache
    chmod 644 "$cacheDir/startup/key.txt"

    printf 'Nix\n' > "$cacheDir/distro.txt"

    # Use makeWrapper (not wrapProgram) so $0 matches BASH_SOURCE[0] in the script.
    makeWrapper "$out/libexec/atc" "$out/bin/atc" \
      --prefix PATH : "${lib.makeBinPath [ jdk ]}" \
      --suffix PATH : "${lib.makeBinPath runtimePath}" \
      --set ATC_CACHE_DIR "$cacheDir" \
      ${lib.optionalString (
        javaOptsStr != ""
      ) "--set-default ATC_JAVA_OPTS ${lib.escapeShellArg javaOptsStr}"}

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    writableTmpDirAsHomeHook
    versionCheckHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];
  versionCheckProgramArg = "--version";

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--subpackage=millCache" ];
  };

  meta = {
    description = "Agents with Tracked Capabilities";
    longDescription = ''
      ATC (Agents with Tracked Capabilities) is an interactive coding agent
      that executes LLM-generated Scala 3 snippets in a persistent,
      capability-checked REPL rather than giving models direct shell access.
      Using Scala 3 capture checking and safe mode, it statically tracks
      effects across the filesystem, processes, network, and typed classified
      data so agent code cannot forge capabilities or leak secrets.
      At runtime, a host policy enforces deny-by-default permissions with
      granular path, command, and host rules and interactive elevation prompts.
    '';
    homepage = "https://lampepfl.github.io/atc";
    changelog = "https://github.com/lampepfl/atc/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ natsukagami ];
    mainProgram = "atc";
    platforms = mill.meta.platforms;
  };
})
