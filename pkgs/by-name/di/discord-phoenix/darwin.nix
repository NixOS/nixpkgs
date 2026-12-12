{
  stdenvNoCC,
  brotli,
  makeBinaryWrapper,
  python3,
  pname,
  version,
  src,
  passthru,
  meta,
  desktopName,
  wrapperArgs,
}:

stdenvNoCC.mkDerivation {
  inherit
    pname
    version
    src
    passthru
    ;
  meta = meta // {
    mainDarwinApp = "${desktopName}.app";
  };
  strictDeps = true;
  nativeBuildInputs = [
    brotli
    makeBinaryWrapper
    python3
  ];
  dontUnpack = true;
  # Preserve the signatures on the application and its bundled frameworks
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    app="$out/Applications/${desktopName}.app"
    mkdir -p "$app" "$out/bin"
    brotli -dc "$src" | tar -xf - -C "$app" --strip-components=2 --wildcards 'files/*.app/*'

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
    makeBinaryWrapper "$app/Contents/MacOS/$executable" "$out/bin/${pname}" \
      "''${args[@]}" ${wrapperArgs}

    runHook postInstall
  '';
}
