{
  lib,
  canExecute,
  isDarwin,
  tic,
  bundle,
}:
''
  mkdir rex-data
  (
    cd rex-data
    db="$terminfo/share/terminfo"
    tar -xzf ${bundle} rex/50-rex.conf ${if canExecute then "" else "rex/xterm-rex.bin"}
    install -Dm644 rex/50-rex.conf "$sshConfig/share/rex/ssh_config.d/50-rex.conf"

    ${
      if canExecute then
        ''
          set -o pipefail
          mkdir -p "$db"
          "$out/bin/rex" terminfo show | ${tic} -x -o "$db" -
        ''
      else
        ''
          # Cross builds cannot run the target CLI; use its pinned release entry
          install -Dm644 rex/xterm-rex.bin "$db/x/xterm-rex"
          mkdir "$db/r"
          ln -s ../x/xterm-rex "$db/r/rex"
        ''
    }
    ${lib.optionalString isDarwin ''
      # Apple's ncurses only reads hex paths; tic can emit letter paths
      if [ -d "$db/x" ]; then
        mkdir "$db/78" "$db/72"
        ln -s ../x/xterm-rex "$db/78/xterm-rex"
        ln -s ../r/rex "$db/72/rex"
      fi
    ''}
  )
''
