{
  pkgs,
  lib,
  extraFiles ? "",
  hexPatches ? [ ],
  # hexPatches: hex patterns to substitute in specified files immediately after
  # install. Can be used, for example, to replace the embedded SSL certificates
  # for compatibility with a self-hosted Lumina server.
  # Since IDA Pro is distributed as a binary, such patching is the only recourse
  # available to us for interoperability purposes.
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin system;
  pname = "ida-pro";
  version = "9.5.261026";

  installers = {
    x86_64-linux = {
      name = "ida-pro_95_x64linux.run";
      hash = "sha256-+LvHkEq3qxuGS7qmmDdDltUq+s08OUA9tt/y0M81UHU=";
    };
    aarch64-linux = {
      name = "ida-pro_95_armlinux.run";
      hash = "sha256-UNc9ifrwUJMT6CPJOFuo3tVjm43MjiBxNXzoc+YABwk=";
    };
    aarch64-darwin = {
      name = "ida-pro_95_armmac.app.zip";
      hash = "sha256-Z7PUAHMBs0cU5Ya8JNJk70mKpyWwlePWO1WFQ7T5UB8=";
    };
  };

  src = pkgs.requireFile (installers.${system} // { url = "https://my.hex-rays.com/"; });

  meta = {
    description = "The world's smartest and most feature-full disassembler";
    homepage = "https://hex-rays.com/ida-pro/";
    license = lib.licenses.unfree;
    mainProgram = "ida";
    maintainers = with lib.maintainers; [
      msanft
      yanmaani
    ];
    platforms = builtins.attrNames installers;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
in
if isDarwin then
  assert lib.assertMsg (
    extraFiles == "" && hexPatches == [ ]
  ) "ida-pro: extraFiles and hexPatches are only supported on Linux";
  pkgs.callPackage ./darwin.nix {
    inherit pname version src;
    meta = meta // {
      mainDarwinApp = "IDA Professional ${lib.versions.majorMinor version}.app";
    };
  }
else
  pkgs.callPackage ./linux.nix {
    inherit
      pname
      version
      src
      meta
      extraFiles
      hexPatches
      ;
  }
