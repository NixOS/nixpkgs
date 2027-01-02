{
  lib,
  stdenvNoCC,
  runCommand,
  rex-server,
  ncurses,
  patchelf,
  linux-pam,
  binutils,
}:
let
  inherit (stdenvNoCC) buildPlatform hostPlatform;
  bin = lib.getExe rex-server;
in
lib.optionalAttrs (buildPlatform.canExecute hostPlatform) {
  runs = runCommand "rex-runs-check" { } ''
    ${bin} --help >/dev/null
    ${lib.optionalString (!hostPlatform.isWindows) ''
      ${lib.getExe' rex-server "rex-open"} --help | grep '^  rex open ' >/dev/null
    ''}
    touch "$out"
  '';
}
// lib.optionalAttrs (!hostPlatform.isWindows) {
  terminfo = runCommand "rex-terminfo-check" { nativeBuildInputs = [ ncurses ]; } ''
    db=${rex-server}/share/terminfo
    test ! -e "${rex-server.terminfo}/share/rex/ssh_config.d/50-rex.conf"
    for name in xterm-rex rex; do
      infocmp -A "$db" "$name" >/dev/null
    done
    touch "$out"
  '';
  ssh-guard = runCommand "rex-ssh-guard-check" { } ''
    test ! -e "${rex-server}/share/rex/ssh_config.d/50-rex.conf"
    grep -q '^Match exec' ${rex-server.sshConfig}/share/rex/ssh_config.d/50-rex.conf
    touch "$out"
  '';
}
// lib.optionalAttrs hostPlatform.isLinux {
  pam-runpath = runCommand "rex-pam-runpath-check" { nativeBuildInputs = [ patchelf ]; } ''
    patchelf --print-rpath ${bin} | tr : '\n' | grep -Fx ${lib.getLib linux-pam}/lib
    touch "$out"
  '';
  load-segments = runCommand "rex-load-segments-check" { nativeBuildInputs = [ binutils ]; } ''
    set -o pipefail
    readelf -lW ${bin} | while read -r type _ vaddr _ _ memsz _; do
      if [[ $type == LOAD ]]; then echo "$((vaddr)) $((vaddr + memsz))"; fi
    done | sort -n | awk 'NR > 1 && $1 < end { exit 1 } $2 > end { end = $2 } END { if (!NR) exit 1 }'
    touch "$out"
  '';
}
// lib.optionalAttrs (hostPlatform.isLinux && buildPlatform.canExecute hostPlatform) {
  pam-load = runCommand "rex-pam-load-check" { } ''
    echo '{"version":1}' > accounts.json
    # Rex loads PAM before checking privileges or opening its private socket
    ${bin} login-server --pam --accounts "$PWD/accounts.json" --runtime-root "$PWD" >log 2>&1 &
    pid=$!
    trap 'kill "$pid" 2>/dev/null || true' EXIT
    if [ "$(id -u)" = 0 ]; then
      for i in {1..100}; do
        [ ! -S login-server.sock ] && kill -0 "$pid" || break
        sleep 0.05
      done
      test -S login-server.sock || { cat log >&2; exit 1; }
    else
      wait "$pid" && exit 1
      grep -F 'rex login-server must run as root' log
    fi
    touch "$out"
  '';
}
