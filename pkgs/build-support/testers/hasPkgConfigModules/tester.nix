# Static arguments
{
  lib,
  runCommand,
  pkg-config,
}:

# Tester arguments
{
  package,
  moduleNames ? package.meta.pkgConfigModules or null,
  moduleVersions ? null,
  testName ? "check-pkg-config-${package.pname or package.name}",
  version ? package.version or null,
  versionCheck ? false,
}:

# Versions in moduleVersions can override the default version
# If we don't specify list of names of modules explicitly (either via package.meta.pkgConfigModules or as an argument
# passed to this function), use the names of the attributes of moduleVersions.
# If we do specify a list of names of modules explicitly, we cannot define additional modules in moduleVersions, but
# we don't have to specify a new version for all of them.
assert moduleVersions != null || moduleNames != null;
assert
  moduleVersions != null && moduleNames != null
  -> lib.subtractLists moduleNames (lib.attrNames moduleVersions) == [ ];
let
  moduleNames' = if moduleNames != null then moduleNames else lib.attrNames moduleVersions;
in
runCommand testName
  {
    nativeBuildInputs = [ pkg-config ];
    buildInputs = [ package ];
    inherit moduleVersions version versionCheck;
    moduleNames = moduleNames';
    strictDeps = true;
    __structuredAttrs = true;
    meta = {
      description = "Test whether ${package.name} exposes pkg-config modules ${lib.concatStringsSep ", " moduleNames'}";
    }
    # Make sure licensing info etc is preserved, as this is a concern for e.g. cache.nixos.org,
    # as hydra can't check this meta info in dependencies.
    # The test itself is just Nixpkgs, with MIT license.
    // builtins.intersectAttrs {
      available = throw "unused";
      broken = throw "unused";
      insecure = throw "unused";
      license = throw "unused";
      nonTeamMaintainers = throw "unused";
      teams = throw "unused";
      platforms = throw "unused";
      unfree = throw "unused";
      unsupported = throw "unused";
    } package.meta;
  }
  ''
    touch "$out"
    notFound=0
    versionMismatch=0
    for moduleName in "''${moduleNames[@]}"; do
      echo "checking pkg-config module $moduleName in $buildInputs"
      set +e
      moduleVersion="$($PKG_CONFIG --modversion $moduleName)"
      r=$?
      set -e
      if [ -n "''${moduleVersions["$moduleName"]}" ]; then
        expectedVersion="''${moduleVersions[$moduleName]}"
      else
        expectedVersion=$version
      fi
      if [[ $r = 0 ]]; then
        if [[ "$moduleVersion" == "$expectedVersion" ]]; then
          echo "✅ pkg-config module $moduleName exists and has version $moduleVersion"
        else
          echo "${
            if versionCheck then "❌" else "ℹ️"
          } pkg-config module $moduleName exists at version $moduleVersion != $expectedVersion (drv version)"
          ((versionMismatch+=1))
        fi
        printf '%s\t%s\n' "$moduleName" "$expectedVersion" >> "$out"
      else
        echo "❌ pkg-config module $moduleName was not found"
        ((notFound+=1))
      fi
    done

    if [[ $notFound -eq 0 ]] && ([[ $versionMismatch -eq 0 ]] || [[ -z "$versionCheck" ]]); then
      exit 0
    fi
    if [[ $notFound -ne 0 ]]; then
      echo "$notFound modules not found"
      echo "These modules were available in the input propagation closure:"
      $PKG_CONFIG --list-all
    fi
    if [[ $versionMismatch -ne 0 ]]; then
      echo "$versionMismatch version mismatches"
    fi
    exit 1
  ''
