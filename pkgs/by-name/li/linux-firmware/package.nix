{
  stdenvNoCC,
  fetchFromGitLab,
  fetchpatch,
  fetchurl,
  lib,
  python3,
  rdfind,
  which,
  writeShellScriptBin,
}:
let
  # check-whence.py attempts to call `git ls-files`, but we don't have a .git,
  # because we've just downloaded a snapshot. We do, however, know that we're
  # in a perfectly pristine tree, so we can fake just enough of git to run it.
  gitStub = writeShellScriptBin "git" ''
    if [ "$1" == "ls-files" ]; then
      find -type f -printf "%P\n"
    else
      echo "Git stub called with unexpected arguments $@" >&2
      exit 1
    fi
  '';

  # amss.bin for WCN6855 version 3.6510.45 has a regression
  # which prevents the chip initialization.
  # once the regression is solved this fix can be removed.
  # upstream revert: https://gitlab.com/kernel-firmware/linux-firmware/-/merge_requests/1485
  wcn6855Amss = fetchurl {
    url = "https://gitlab.com/kernel-firmware/linux-firmware/-/raw/20261124/ath11k/WCN6855/hw2.0/amss.bin";
    hash = "sha256-4Ssj3cS40tKhCmUaXW/c0A9g/K6ITSz12tF2JyEfzf0=";
  };
in
stdenvNoCC.mkDerivation rec {
  pname = "linux-firmware";
  version = "20261224";

  src = fetchFromGitLab {
    owner = "kernel-firmware";
    repo = "linux-firmware";
    tag = version;
    hash = "sha256-9gM0yfAMj8i7BuGeY2GWcy0i/WOvCu6ZMxX2Od1E0v8=";
  };

  postUnpack = ''
    patchShebangs .
  '';

  postPatch = ''
    cp ${wcn6855Amss} ath11k/WCN6855/hw2.0/amss.bin
    substituteInPlace WHENCE --replace-fail "SILICONZ_LITE-3.6510.45" "SILICONZ_LITE-3.6510.41"
  '';

  nativeBuildInputs = [
    gitStub
    python3
    rdfind
    which
  ];

  installTargets = [
    "install"
    "dedup"
  ];
  makeFlags = [ "DESTDIR=$(out)" ];

  # Firmware blobs do not need fixing and should not be modified
  dontFixup = true;

  meta = {
    description = "Binary firmware collection packaged by kernel.org";
    homepage = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git";
    license = lib.licenses.unfreeRedistributableFirmware;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ fpletz ];
    priority = 6; # give precedence to kernel firmware
    sourceProvenance = with lib.sourceTypes; [ binaryFirmware ];
  };
}
