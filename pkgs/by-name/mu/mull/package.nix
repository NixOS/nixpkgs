{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  libgcc,
  llvmPackages,
  runCommand,
  versionCheckHook,
}:

let
  sources = lib.importJSON ./sources.json;
  platform = sources.platforms.${stdenvNoCC.hostPlatform.system};
  llvmVersion = llvmPackages.llvm.version;
  major = lib.versions.major llvmVersion;
  debs = platform.llvm.${llvmVersion} or (throw "mull: no upstream build for LLVM ${llvmVersion}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "mull";
  inherit (sources) version;

  srcs = map fetchurl [
    platform.base
    debs.frontend
    debs.extras
  ];

  __structuredAttrs = true;
  strictDeps = true;
  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
  ];
  buildInputs = [
    libgcc
    llvmPackages.llvm.lib
    llvmPackages.libclang.lib
  ];

  dontUnpack = true;
  installPhase = ''
    runHook preInstall
    for deb in "''${srcs[@]}"; do
      dpkg-deb -x "$deb" .
    done
    mv usr "$out"
    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    inherit llvmPackages;
    plugin = "lib/mull-ir-frontend-${major}";
    tests.mutation =
      runCommand "mull-mutation-test"
        {
          nativeBuildInputs = [
            finalAttrs.finalPackage
            llvmPackages.clang
          ];
        }
        ''
          cat > main.c <<'EOF'
          int add(int a, int b) { return a + b; }
          int main(void) { return add(2, 3) == 5 ? 0 : 1; }
          EOF
          clang -fpass-plugin=${finalAttrs.finalPackage}/${finalAttrs.passthru.plugin} \
            -g -grecord-command-line main.c -o main
          mull-runner ./main | grep -F 'Mutation score: 100%' > "$out"

          clang -O0 -g -grecord-command-line -emit-llvm -c main.c -o main.bc
          mull-instrument-${major} main.bc -o mutated.bc
          clang mutated.bc -o mutated
          mull-runner --reporters SQLite --report-name report ./mutated
          mull-reporter --reporters IDE report.sqlite | grep -F 'Mutation score: 100%'
          echo '-std=c11' > compile_flags.txt
          mull-rewriter-${major} --report report.sqlite --root "$PWD" --output-dir rewritten -p "$PWD" main.c
          clang rewritten/main.c -o rewritten-main
          ./rewritten-main
        '';
  };

  meta = {
    description = "Practical mutation testing for C and C++ (LLVM ${major})";
    homepage = "https://github.com/mull-project/mull";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "mull-runner";
    maintainers = with lib.maintainers; [ M4jor-Tom ];
    platforms = builtins.attrNames sources.platforms;
  };
})
