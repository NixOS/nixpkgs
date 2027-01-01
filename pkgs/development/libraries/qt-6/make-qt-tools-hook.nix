{
  lib,
  stdenv,
  pkgsBuildBuild,
  replaceVarsWith,
}:

# Builds the setup hook with which a Qt module tells everything built against it
# where the CMake packages of its build tools are, see
# ./hooks/qt-cmake-tools-hook.sh.  Only packages of runnable tools belong here:
# a module's library packages, such as Qt6ShaderTools or Qt6UiTools, must keep
# coming from the module built for the host platform.
{
  # The package installing the tools, named as this package set's attribute for
  # it; its build platform build is where they can be run from when cross
  # compiling.
  pname,
  cmakeFileNames,
}:

let
  # Referencing a build platform build is only possible, and only of use, when
  # cross compiling: natively pkgsBuildBuild is this package set, so asking it
  # for the package would recurse infinitely.
  qtToolsPrefix = lib.optionalString (
    !stdenv.buildPlatform.canExecute stdenv.hostPlatform
  ) "${pkgsBuildBuild.qt6.${pname}}";
in
replaceVarsWith {
  src = ./hooks/qt-cmake-tools-hook.sh;
  replacements = {
    inherit qtToolsPrefix;
    qtToolsPackages = toString cmakeFileNames;
    # Left to the substituteAll that the fixupPhase of the module runs on this
    # file, as only its own build knows where it is installed.
    out = null;
  };
  # qtModule passes the same flags on the command line of the module's own
  # build, which the hook cannot serve, not being a dependent of itself.
  passthru = { inherit cmakeFileNames qtToolsPrefix; };
}
