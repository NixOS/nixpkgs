{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ldc,
  llvmPackages_20,
  sqlite,
}:

let
  inherit (llvmPackages_20) llvm libclang clang;
  clangLib = "${lib.getLib libclang}/lib";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "dextool";
  # v5.3 does not compile with LDC >= 1.41 (stricter DIP1000); master does.
  version = "5.3-unstable-2026-04-20";

  src = fetchFromGitHub {
    owner = "joakim-brannstrom";
    repo = "dextool";
    rev = "32bdcad647838121160862b61c852f7a8c26f35c";
    hash = "sha256-FvzxrPqka53/agOXT8YtfamN60chwBZeDuBah7n0/JE=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  postPatch = ''
    patchShebangs tools/gen_version_from_git.sh
    substituteInPlace tools/gen_version_from_git.sh \
      --replace-fail 'git describe --tags' 'echo v${finalAttrs.version}'
    substituteInPlace \
      plugin/ctestdouble/source/dextool/plugin/ctestdouble/frontend/ctestdouble.d \
      plugin/{cpptestdouble,mutate}/source/dextool/plugin/*/frontend/frontend.d \
      --replace-fail /usr/bin/ ${clang}/bin/
  '';

  nativeBuildInputs = [
    cmake
    ldc
    llvm.dev
  ];

  buildInputs = [
    llvm
    libclang
    sqlite
  ];

  cmakeFlags = [
    (lib.cmakeFeature "D_COMPILER" "ldmd2")
    (lib.cmakeFeature "LIBLLVM_MAJOR_VERSION" (lib.versions.major llvm.version))
    # Upstream looks for libclang next to libLLVM; nixpkgs splits them.
    (lib.cmakeFeature "LIBCLANG_LDFLAGS" "-L${clangLib} -Wl,-rpath,${clangLib}")
    (lib.cmakeFeature "LIBCLANG_LIBS" "-lclang-cpp -lclang")
    (lib.cmakeFeature "SQLITE3_LIB" "-L${lib.getLib sqlite}/lib -lsqlite3")
    (lib.cmakeBool "LOW_MEM" true)
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ sqlite ];
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/dextool --version | grep -F 'v${finalAttrs.version}'
    cd "$(mktemp -d)"
    mkdir c cpp
    printf '%s\n' '#include <stddef.h>' 'size_t nb_items(void);' > items.h
    $out/bin/dextool ctestdouble --in=items.h --out=c
    grep -F 'nb_items' c/test_double.hpp
    printf '%s\n' '#include <vector>' 'class Counter { public: virtual int value(std::vector<int>) const = 0; };' > counter.hpp
    $out/bin/dextool cpptestdouble --gmock --in=counter.hpp --out=cpp
    grep -F 'value' cpp/test_double_counter_gmock.hpp

    echo 'int add(int a, int b) { return a + b; }' > add.c
    cat > compile_commands.json <<EOF
    [{"directory":"$PWD","command":"cc -c add.c","file":"add.c"}]
    EOF
    $out/bin/dextool mutate analyze --compile-db compile_commands.json
    test "$(sqlite3 dextool_mutate.sqlite3 'select count(*) from mutation')" -gt 0
    runHook postInstallCheck
  '';

  meta = {
    description = "C/C++ mutation testing and test double generation";
    homepage = "https://github.com/joakim-brannstrom/dextool";
    license = lib.licenses.mpl20;
    mainProgram = "dextool";
    maintainers = with lib.maintainers; [ M4jor-Tom ];
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
