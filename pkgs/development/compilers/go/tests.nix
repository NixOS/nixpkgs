{
  lib,
  stdenv,
  go,
  buildGoModule,
  pkgsStatic,
  pkgsCross,
  file,
  # A package that relies on CGO
  skopeo,
  testers,
  runCommand,
  bintools,
  # A package with CGO_ENABLED=0
  uplosi,
  hello-go,
}:
let
  skopeo' = skopeo.override { buildGoModule = buildGoModule; };
  uplosi' = uplosi.override { buildGoModule = buildGoModule; };
  hello' = hello-go.override { inherit buildGoModule; };
  # For the packages which are cross, we can't override because the buildGoModule is configured for our native platform
  treefmt' = pkgsStatic.treefmt;
  helloCross =
    pkgsCross.${if stdenv.hostPlatform.isx86_64 then "aarch64-multiplatform" else "gnu64"}.hello-go;
  expectedCgoEnabledType = "DYN";
  expectedCgoDisabledType = "EXE";
in
{
  skopeo = testers.testVersion { package = skopeo'; };
  version = testers.testVersion {
    package = go;
    command = "go version";
    version = "go${go.version}";
  };
  uplosi = testers.testVersion { package = uplosi'; };

  static-treefmt = testers.testVersion {
    package = treefmt';
    version = "v${treefmt'.version}";
  };

  cross-hello-interp = runCommand "cross-hello-interp" { nativeBuildInputs = [ file ]; } ''
    bin="${lib.getExe helloCross}"

    if file $bin | grep -Eq "interpreter /lib(64)?/ld"; then
      echo "ERROR: $bin has a generic interpreter, instead of the expected /nix/store interpreter"
      exit 1
    fi

    touch $out
  '';

  native-hello-interp = runCommand "native-hello-interp" { nativeBuildInputs = [ file ]; } ''
    bin="${lib.getExe hello'}"

    if file $bin | grep -Eq "interpreter /lib(64)?/ld"; then
      echo "ERROR: $bin has a generic interpreter, instead of the expected /nix/store interpreter"
      exit 1
    fi

    touch $out
  '';
}
# bin type tests assume ELF file + linux-specific exe types
// lib.optionalAttrs stdenv.hostPlatform.isLinux {
  skopeo-bin-type = runCommand "skopeo-bin-type" { meta.broken = stdenv.hostPlatform.isStatic; } ''
    bin="${lib.getExe' skopeo' ".skopeo-wrapped"}"
    if ! ${lib.getExe' bintools "readelf"} -p .comment $bin | grep -Fq "GCC: (GNU)"; then
      echo "${lib.getExe skopeo} should have been externally linked, but no GNU .comment section found"
      exit 1
    fi
    if ${lib.getExe' bintools "readelf"} -h $bin | grep -q "Type:.*${expectedCgoEnabledType}"; then
      touch $out
    else
      echo "ERROR: $bin is NOT ${expectedCgoEnabledType}"
      exit 1
    fi
  '';
  uplosi-bin-type = runCommand "uplosi-bin-type" { meta.broken = stdenv.hostPlatform.isStatic; } ''
    bin="${lib.getExe uplosi'}"
    ${lib.optionalString (stdenv.buildPlatform == stdenv.targetPlatform) ''
      # For CGO_ENABLED=0 the internal linker should be used, except
      # for cross where we rely on external linking by default
      if ${lib.getExe' bintools "readelf"} -p .comment ${lib.getExe uplosi'} | grep -Fq "GCC: (GNU)"; then
        echo "${lib.getExe uplosi'} has a GCC .comment, but it should have used the internal go linker"
        exit 1
      fi
    ''}
    if ${lib.getExe' bintools "readelf"} -h "$bin" | grep -q "Type:.*${expectedCgoDisabledType}"; then
      touch $out
    else
      echo "ERROR: $bin is NOT ${expectedCgoDisabledType}"
      exit 1
    fi
  '';
}
