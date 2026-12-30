{
  lib,
  linkFarm,
  clr,
  #ollama,
  #python3Packages,
  rocmPackages,
  #magma-hip,
  emptyDirectory,
  stdenv,
}:

# This package exists purely to have a bunch of passthru.tests attrs
let
  # Flatten top-level rocmPackages and nested rocmPackages.llvm (as "llvm-<name>")
  rocmCandidates =
    lib.mapAttrsToList (name: value: { inherit name value; }) (removeAttrs rocmPackages [ "llvm" ])
    ++ lib.mapAttrsToList (name: value: {
      name = "llvm-${name}";
      inherit value;
    }) rocmPackages.llvm;

  availableRocmDrvs = lib.pipe rocmCandidates [
    (builtins.filter (x: x.name != "rocm-tests"))
    (map (x: {
      inherit (x) name;
      evaluated = builtins.tryEval x.value;
    }))
    (builtins.filter (x: x.evaluated.success))
    (map (x: {
      inherit (x) name;
      value = x.evaluated.value;
    }))
    (builtins.filter (x: lib.isDerivation x.value && (x.value.meta.available or true)))
  ];

  uniqueRocmDrvs = builtins.attrValues (
    lib.foldl' (
      acc: x:
      let
        key = x.value.name;
      in
      if builtins.hasAttr key acc then acc else acc // { ${key} = x; }
    ) { } availableRocmDrvs
  );

  # Collect passthru.tests, prefixing each test with its package name.
  packageTests =
    let
      filter =
        x:
        !lib.elem x.name [
          # multi hour build
          "composable_kernel"
          "rocwmma"
        ];
    in
    lib.foldl' (
      acc: x:
      acc
      // lib.mapAttrs' (name: test: {
        name = "${x.name}--${name}";
        value = test;
      }) (x.value.passthru.tests or { })
    ) { } (lib.filter filter uniqueRocmDrvs);
in
stdenv.mkDerivation {
  name = "rocm-tests";
  nativeBuildInputs = [
    clr
  ];
  src = emptyDirectory;
  postInstall = "mkdir -p $out";
  passthru.availableRocmDrvs = availableRocmDrvs;
  passthru.tests = packageTests // {
    #ollama = ollama.override {
    #  inherit rocmPackages;
    #  acceleration = "rocm";
    #};
    rocmPackagesDerivations = linkFarm "rocmPackagesDerivations" (
      map (x: {
        name = x.name;
        path = x.value;
      }) uniqueRocmDrvs
    );
    #torch = python3Packages.torch.override {
    #  inherit rocmPackages;
    #  rocmSupport = true;
    #  cudaSupport = false;
    #  magma-hip = magma-hip.override {
    #    inherit rocmPackages;
    #  };
    #};
  };
}
