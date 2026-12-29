# Qt installs the CMake package of a module's build tools (qmlcachegen, qsb,
# lupdate, ...) next to that module, and looks for all of them below a single
# QT_HOST_PATH.  Nixpkgs installs every module into a prefix of its own, so a
# build has to be pointed at each module's Qt6*Tools package individually.
# Rather than repeat those flags in every dependent, each module announces here
# where its runnable tools are:
#
#   - in nativeBuildInputs (hostOffset below zero) the module is a build
#     platform build itself, so its own prefix is the one to use;
#   - as something a build compiles against (hostOffset zero) only a cross
#     compiled module has to point elsewhere, namely at qtToolsPrefix, its build
#     platform counterpart.  Natively the tools next to the module are the ones
#     CMake finds anyway, and qtToolsPrefix is then empty.
#
# A module propagated to the target platform (hostOffset above zero) is of no
# concern to this build at all.
if (( hostOffset < 0 )) && [ -z "@qtToolsPrefix@" ]; then
    _qtToolsPrefix=@out@
elif (( hostOffset == 0 )); then
    _qtToolsPrefix=@qtToolsPrefix@
else
    _qtToolsPrefix=
fi

if [ -n "$_qtToolsPrefix" ]; then
    for _qtToolsPackage in @qtToolsPackages@; do
        appendToVar cmakeFlags \
            "-D${_qtToolsPackage}_DIR=$_qtToolsPrefix/lib/cmake/${_qtToolsPackage}"
    done
    unset -v _qtToolsPackage
fi
unset -v _qtToolsPrefix
