{
  lib,
  stdenvNoCC,
  fetchurl,
  patchelf,
  glibc,
  writeShellScriptBin,
  ripgrep,
}:

let
  version = "0.2.39";
  sources = {
    x86_64-linux = {
      target = "linux-x64";
      hash = "sha256-838488035fc9af0fc3f032088db4334b5a1493e3476339e6c0a445d4880fa16d";
      loader = "ld-linux-x86-64.so.2";
    };
    aarch64-linux = {
      target = "linux-arm64";
      hash = "sha256-812dd8bf7d75dedea5b663e60addc8a816320be9da085e106e0a27228a8bf61c";
      loader = "ld-linux-aarch64.so.1";
    };
    x86_64-darwin = {
      target = "darwin-x64";
      hash = "sha256-46cb5d7d9938e942173a6b8baa1294d3f201a42511c5908b59d3a763738b1755";
      loader = null;
    };
    aarch64-darwin = {
      target = "darwin-arm64";
      hash = "sha256-ecbfe5a6c92635149c4b86a15ef8a1b87298af4bb9f9a3af2751dcf928f242f3";
      loader = null;
    };
  };
  source =
    sources.${stdenvNoCC.hostPlatform.system}
      or (throw "freebuff: unsupported system ${stdenvNoCC.hostPlatform.system}");

  binary = stdenvNoCC.mkDerivation {
    pname = "freebuff-binary";
    inherit version;

    src = fetchurl {
      url = "https://www.codebuff.com/api/releases/download/${version}/freebuff-${source.target}.tar.gz";
      sha256 = lib.removePrefix "sha256-" source.hash;
    };

    nativeBuildInputs = lib.optionals (source.loader != null) [ patchelf ];

    unpackPhase = ''
      runHook preUnpack
      mkdir source && tar xzf $src -C source
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out/libexec/freebuff
      cp source/freebuff source/tree-sitter.wasm $out/libexec/freebuff/
      chmod +x $out/libexec/freebuff/freebuff
      ${lib.optionalString (source.loader != null) ''
        # Only --set-interpreter: the Bun standalone payload appended
        # to the ELF breaks under broader patchelf processing
        # (autoPatchelfHook/rpath/strip degrade the binary to plain
        # bun, --version prints the Bun version). The binary only
        # links glibc, which the loader finds in its own directory.
        patchelf --set-interpreter ${glibc}/lib/${source.loader} \
          $out/libexec/freebuff/freebuff
      ''}
      runHook postInstall
    '';

    dontStrip = true;
    dontPatchELF = true;
  };
in
writeShellScriptBin "freebuff" ''
  # The store is read-only, so the embedded ripgrep cannot self-extract
  # next to the binary: point the CLI at nixpkgs ripgrep instead.
  export CODEBUFF_RG_PATH="''${CODEBUFF_RG_PATH:-${lib.getExe ripgrep}}"
  exec ${binary}/libexec/freebuff/freebuff "$@"
''
// {
  meta = {
    description = "AI coding agent CLI by Codebuff";
    homepage = "https://www.codebuff.com";
    changelog = "https://github.com/CodebuffAI/freebuff/releases";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ mbanucu ];
    mainProgram = "freebuff";
    platforms = builtins.attrNames sources;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
