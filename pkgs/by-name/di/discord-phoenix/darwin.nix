{
  stdenvNoCC,
  brotli,
  makeBinaryWrapper,
  python3,
  runCommand,
  common,
  payloadAttrs,
  desktopName,
  wrapperArgs,
}:

stdenvNoCC.mkDerivation (
  finalAttrs:
  let
    attrs = payloadAttrs finalAttrs;
    appName = finalAttrs.meta.mainDarwinApp;
    # Preserve the signatures on the application and its bundled frameworks
    payload = runCommand attrs.name (attrs // { nativeBuildInputs = [ brotli ]; }) ''
      app="$out/Applications/${appName}"
      mkdir -p "$app"
      brotli -dc "$src" | tar -xf - -C "$app" --strip-components=2 --wildcards 'files/*.app/*'
    '';
  in
  common
  // {
    meta = common.meta // {
      mainDarwinApp = "${desktopName}.app";
    };
    passthru = common.passthru // {
      inherit payload;
    };
    strictDeps = true;
    nativeBuildInputs = [
      makeBinaryWrapper
      python3
    ];
    dontUnpack = true;
    dontFixup = true;

    installPhase = ''
      runHook preInstall

      app="${payload}/Applications/${appName}"
      mkdir -p "$out/Applications" "$out/bin"
      ln -s "$app" "$out/Applications/"

      # Direct launches need the executable and environment used by Launch Services
      executable=$(python3 - "$app/Contents/Info.plist" <<'PY'
      import plistlib
      import sys

      with open(sys.argv[1], "rb") as f:
          info = plistlib.load(f)
      print(info["CFBundleExecutable"])
      with open("wrapper-args", "wb") as f:
          for key, value in info.get("LSEnvironment", {}).items():
              f.write(b"--set-default\0" + key.encode() + b"\0" + value.encode() + b"\0")
      PY
      )
      test -x "$app/Contents/MacOS/$executable"
      mapfile -d "" -t args < wrapper-args
      makeBinaryWrapper "$app/Contents/MacOS/$executable" "$out/bin/${finalAttrs.pname}" \
        "''${args[@]}" ${wrapperArgs}

      runHook postInstall
    '';
  }
)
