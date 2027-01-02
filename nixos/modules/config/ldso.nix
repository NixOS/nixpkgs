{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    concatLines
    mkOption
    types
    optionals
    ;

  libDir = pkgs.stdenv.hostPlatform.libDir;

  ldsoRules =
    path: target:
    if isNull target then
      [ "r ${path} - - - - -" ]
    else
      [
        "d ${dirOf path} 0755 root root - -"
        "L+ ${path} - - - - ${target}"
      ];

  # bintools-wrapper's dynamicLinker can be a shell glob (musl, and glibc on arm, power64, riscv and loongarch).
  ldsoTmpfiles =
    pkgs.runCommand "ldso-tmpfiles"
      {
        __structuredAttrs = true;
        rules = concatLines (ldsoRules "/${libDir}/@ldso@" config.environment.ldso);
      }
      ''
        ldso=$(basename "$(< ${pkgs.stdenv.cc.bintools}/nix-support/dynamic-linker)")
        mkdir -p $out/lib/tmpfiles.d
        printf '%s' "$rules" > $out/lib/tmpfiles.d/ldso.conf
        substituteInPlace $out/lib/tmpfiles.d/ldso.conf --subst-var ldso
      '';

  # Hard-code to avoid creating another instance of nixpkgs. Also avoids eval errors in some cases.
  libDir32 = "lib"; # pkgs.pkgsi686Linux.stdenv.hostPlatform.libDir
  ldsoBasename32 = if pkgs.stdenv.hostPlatform.isMusl then "ld-musl-i386.so.1" else "ld-linux.so.2"; # baseNameOf (lib.trim (builtins.readFile "${pkgs.pkgsi686Linux.stdenv.cc.bintools}/nix-support/dynamic-linker"))
in
{
  options = {
    environment.ldso = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = ''
        The executable to link into the normal FHS location of the ELF loader.
      '';
    };

    environment.ldso32 = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = ''
        The executable to link into the normal FHS location of the 32-bit ELF loader.

        This currently only works on x86_64 architectures.
      '';
    };
  };

  config = {
    assertions = [
      {
        assertion = isNull config.environment.ldso32 || pkgs.stdenv.hostPlatform.isx86_64;
        message = "Option environment.ldso32 currently only works on x86_64.";
      }
    ];

    systemd.tmpfiles.packages = [ ldsoTmpfiles ];

    systemd.tmpfiles.rules = optionals pkgs.stdenv.hostPlatform.isx86_64 (
      ldsoRules "/${libDir32}/${ldsoBasename32}" config.environment.ldso32
    );
  };

  meta.maintainers = with lib.maintainers; [ tejing ];
}
