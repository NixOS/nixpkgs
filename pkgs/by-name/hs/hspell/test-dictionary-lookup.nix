{
  runCommand,
  enchant,
  hspell,
}:

# enchant must offer Hebrew only when hspell's dict output is in the XDG data
# dirs, and the wrapped hspell command must find its own dictionary.
runCommand "hspell-test-dictionary-lookup"
  {
    nativeBuildInputs = [ enchant ];
  }
  ''
    export HOME=$TMPDIR/home XDG_DATA_HOME=$TMPDIR/data
    mkdir -p $TMPDIR/empty

    echo "without dict:"
    XDG_DATA_DIRS=$TMPDIR/empty enchant-lsmod-2 -list-dicts | tee without
    if grep -q '^he' without; then
      echo "FAIL: Hebrew offered without hspell.dict"
      exit 1
    fi

    echo "with dict:"
    export XDG_DATA_DIRS=$TMPDIR/empty:${hspell.dict}/share
    enchant-lsmod-2 -list-dicts | tee with
    grep -q '^he (hspell)' with
    grep -q '^he_IL (hspell)' with

    # "shalom" is a word, "zzzzt" is not (UTF-8 Hebrew).
    printf '\327\251\327\234\327\225\327\235\n' | enchant-2 -d he -l > shalom
    [ ! -s shalom ]
    printf '\327\226\327\226\327\226\327\226\327\230\n' | enchant-2 -d he -l > zzzzt
    [ -s zzzzt ]

    echo "hspell command, no XDG_DATA_DIRS:"
    printf '\371\354\345\355\n' | env -u XDG_DATA_DIRS ${hspell}/bin/hspell -l

    touch $out
  ''
