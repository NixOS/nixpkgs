{
  stdenv_32bit,
  lib,
  pkgs,
  pkgsi686Linux,
  pkgsCross,
  callPackage,
  replaceVars,
  src,
  pnameSuffix ? "",
  useStaging ? false,
  # Staging native build deps
  autoconf,
  hexdump,
  perl,
  python3,
  gitMinimal,
  ...
}@args:

let
  inherit (src)
    version
    patches
    gecko32
    gecko64
    mono
    ;

  # Building for ARM64EC using MinGW is only supported in Wine 11.15 and newer.
  # See: https://gitlab.winehq.org/wine/wine/-/releases/wine-11.15`
  arm64ecArch = lib.optionalString (lib.versionAtLeast version "11.15") "arm64ec,";

  llvm-mingw = callPackage ./llvm-mingw.nix { };

  # Args to pass through to base.nix (support flags, etc.)
  baseArgs = removeAttrs args [
    "stdenv_32bit"
    "lib"
    "pkgs"
    "pkgsi686Linux"
    "pkgsCross"
    "callPackage"
    "replaceVars"
  ];
in
{
  wine32 = pkgsi686Linux.callPackage ./base.nix (
    baseArgs
    // {
      pname = "wine";
      inherit version patches;
      # Forcing these `nativeBuildInputs` used in the `staging` to come
      # from ambient `pkgs`, rather than being provided by
      # `pkgsi686Linux.callPackage` for that platform.
      inherit
        autoconf
        hexdump
        perl
        python3
        gitMinimal
        ;
      pkgArches = [ pkgsi686Linux ];
      geckos = [ gecko32 ];
      inherit llvm-mingw;
      mingwGccs = with pkgsCross; [ mingw-msvcrt-i686.buildPackages.gcc ];
      monos = [ mono ];
      platforms = [
        "i686-linux"
        "x86_64-linux"
      ];
    }
  );
  wine64 = callPackage ./base.nix (
    baseArgs
    // {
      pname = "wine64";
      inherit version patches;
      pkgArches = [ pkgs ];
      geckos = [ gecko64 ];
      inherit llvm-mingw;
      mingwGccs = with pkgsCross; [ mingw-msvcrt-x86_64.buildPackages.gcc ];
      monos = [ mono ];
      configureFlags =
        if pkgs.stdenv.hostPlatform.isAarch64 then
          [ "--enable-archs=${arm64ecArch}aarch64" ]
        else
          [ "--enable-win64" ];
      platforms = [
        "aarch64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];
      mainProgram = "wine";
    }
  );
  wineWow = callPackage ./base.nix (
    baseArgs
    // {
      pname = "wine-wow";
      inherit version patches;
      stdenv = stdenv_32bit;
      pkgArches = [
        pkgs
        pkgsi686Linux
      ];
      geckos = [
        gecko32
        gecko64
      ];
      inherit llvm-mingw;
      mingwGccs = with pkgsCross; [
        mingw-msvcrt-i686.buildPackages.gcc
        mingw-msvcrt-x86_64.buildPackages.gcc
      ];
      monos = [ mono ];
      buildScript = replaceVars ./builder-wow.sh {
        # pkgconfig has trouble picking the right architecture
        pkgconfig64remove = lib.makeSearchPathOutput "dev" "lib/pkgconfig" [
          pkgs.glib
          pkgs.gst_all_1.gstreamer
        ];
      };
      platforms = [ "x86_64-linux" ];
      mainProgram = "wine";
    }
  );
  wineWow64 = callPackage ./base.nix (
    baseArgs
    // {
      pname = "wine-wow64";
      inherit version patches;
      mingwSupport = true; # Required because we request "--enable-archs=x86_64"
      pkgArches = [ pkgs ];
      geckos = [ gecko64 ];
      inherit llvm-mingw;
      mingwGccs = with pkgsCross; [
        mingw-msvcrt-i686.buildPackages.gcc
        mingw-msvcrt-x86_64.buildPackages.gcc
      ];
      monos = [ mono ];
      configureFlags =
        if pkgs.stdenv.hostPlatform.isAarch64 then
          [ "--enable-archs=${arm64ecArch}aarch64,x86_64,i386" ]
        else
          [ "--enable-archs=x86_64,i386" ];
      platforms = [
        "aarch64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];
      mainProgram = "wine";
    }
  );
}
