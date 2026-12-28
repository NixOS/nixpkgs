# Records a job in the VM and checks that `rewind replay` reproduces the
# recording.
{
  runCommand,
  pkgsStatic,
  rewindvm,
}:

let
  root = runCommand "rewindvm-test-root" { } ''
    mkdir -p $out/bin
    cp ${pkgsStatic.busybox}/bin/busybox $out/bin/
    for tool in sh echo cat head od seq; do
      ln -s busybox $out/bin/$tool
    done
  '';

  # Reads state that differs between two boots of an ordinary VM.
  job = ''
    echo "uuid $(cat /proc/sys/kernel/random/uuid)"
    echo "random $(head -c 16 /dev/urandom | od -An -tx1)"
    for i in $(seq 8); do (echo "job $i") & done | cat
    wait
    echo "uptime $(cat /proc/uptime)"
  '';
in
runCommand "rewindvm-test-replay"
  {
    nativeBuildInputs = [ rewindvm ];
    requiredSystemFeatures = [ "kvm" ];
  }
  ''
    export REWIND_HOME=$TMPDIR/rewind

    # --epoch defaults to today. --clock exits does not need the CPU's
    # branch counter, which a build sandbox may not reach.
    rewind run --epoch 1790985600 --clock exits --name recorded --root ${root} -- sh -c '${job}'

    rewind replay recorded | tee replay
    grep -q '^identical' replay

    touch $out
  ''
