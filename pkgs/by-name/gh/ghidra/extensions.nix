{
  lib,
  newScope,
  callPackage,
  ghidra,
  kuna,
}:

lib.makeScope newScope (self: {
  inherit (callPackage ./build-extension.nix { inherit ghidra; })
    buildGhidraExtension
    buildGhidraScripts
    ghidraPlatforms
    ;

  findcrypt = self.callPackage ./extensions/findcrypt { };

  ghidralib = self.callPackage ./extensions/ghidralib { };

  ghidra-delinker-extension = self.callPackage ./extensions/ghidra-delinker-extension {
    inherit ghidra;
  };

  ghidra-firmware-utils = self.callPackage ./extensions/ghidra-firmware-utils { };

  ghidra-golanganalyzerextension = self.callPackage ./extensions/ghidra-golanganalyzerextension { };

  ghidraninja-ghidra-scripts = self.callPackage ./extensions/ghidraninja-ghidra-scripts { };

  gnudisassembler = self.callPackage ./extensions/gnudisassembler { inherit ghidra; };

  kaiju = self.callPackage ./extensions/kaiju { };

  kuna = self.callPackage ./extensions/kuna { inherit kuna; };

  lightkeeper = self.callPackage ./extensions/lightkeeper { };

  machinelearning = self.callPackage ./extensions/machinelearning { inherit ghidra; };

  ret-sync = self.callPackage ./extensions/ret-sync { };

  reva = self.callPackage ./extensions/reva { };

  sleighdevtools = self.callPackage ./extensions/sleighdevtools { inherit ghidra; };

  wasm = self.callPackage ./extensions/wasm { inherit ghidra; };
})
