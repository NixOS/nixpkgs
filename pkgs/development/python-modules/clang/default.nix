{
  lib,
  buildPythonPackage,
  llvmPackages,
  hatchling,
  hatch-vcs,
  unittestCheckHook,
}:
let
  inherit (llvmPackages) libclang;
in
buildPythonPackage (finalAttrs: {
  pname = "clang";
  pyproject = true;

  inherit (libclang) version src;

  build-system = [
    hatchling
    hatch-vcs
  ];

  sourceRoot = "${finalAttrs.src.name}/clang/bindings/python";

  postPatch = ''
    substituteInPlace clang/cindex.py --replace-fail \
      'os.environ.get("LIBCLANG_LIBRARY_PATH")' \
      'os.environ.get("LIBCLANG_LIBRARY_PATH", "${lib.getLib libclang}/lib")'
  '';

  nativeCheckInputs = [ unittestCheckHook ];
  unittestFlags = [
    "-s"
    "tests"
    "-v"
  ];

  meta = libclang.meta // {
    description = "Python bindings for the C language family frontend for LLVM";
    maintainers = [ ];
  };
})
