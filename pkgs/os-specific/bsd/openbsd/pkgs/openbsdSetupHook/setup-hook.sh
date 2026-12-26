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

preConfigureHooks+=(addOpenBSDMakeFlags)
postPatchHooks+=(fixOpenBSDInstallDirs setBinownBingrp)
