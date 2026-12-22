addOpenBSDMakeFlags() {
  prependToVar makeFlags "INCSDIR=${!outputDev}/include"
  prependToVar makeFlags "MANDIR=${!outputMan}/share/man/man"
  # Variables are used to declare dependencies, but we handle them with cc-wrapper
  prependToVar makeFlags "CRTBEGIN="
  prependToVar makeFlags "CRTEND="
  prependToVar makeFlags "LIBAGENTX="
  prependToVar makeFlags "LIBEVENT="
  prependToVar makeFlags "LIBKVM="
  prependToVar makeFlags "LIBRPCSVC="
  prependToVar makeFlags "LIBTLS="
}

fixOpenBSDInstallDirs() {
  find "$BSDSRCDIR" -name Makefile -exec \
    sed -i -E \
      -e 's|/usr/include|${INCSDIR}|' \
      -e 's|/usr/bin|${BINDIR}|' \
      -e 's|/usr/lib|${LIBDIR}|' \
      {} \;
}

setBinownBingrp() {
  export BINOWN=$(id -u)
  export BINGRP=$(id -g)
}

makeOpenBSDUnversionedLinks() {
  [[ -d "$out/lib" ]] || return 0
  pushd "$out/lib"
  local l
  for l in lib*.so.*; do
    l="${l//.so.*/}"
    [[ ! -f "$l.so" ]] || continue
    ln -s "$l".so.* "$l.so"
  done
  popd
}

preConfigureHooks+=(addOpenBSDMakeFlags)
postPatchHooks+=(fixOpenBSDInstallDirs setBinownBingrp)
preFixupHooks+=(makeOpenBSDUnversionedLinks)
