# Tests that the packaged guest boots and that a run replays: records a job
# in the VM, then has `rewind replay` execute the run's inputs again and
# compare the trace with the recording. The test needs a builder with KVM.
{
  runCommand,
  pkgsStatic,
  rewindvm,
}:

let
  # A root filesystem of static busybox for the job to run in.
  root = runCommand "rewindvm-test-root" { } ''
    mkdir -p $out/bin
    cp ${pkgsStatic.busybox}/bin/busybox $out/bin/
    for tool in sh echo cat head od seq; do
      ln -s busybox $out/bin/$tool
    done
  '';

  # A job that reads what differs between two boots of an ordinary VM: the
  # kernel's random numbers, the order concurrent processes write in, and
  # the uptime.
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

    # The epoch is pinned, since the default is the start of today and the
    # replay must boot at the same time. The clock moves with exits alone,
    # since a builder's sandbox may not reach the CPU's branch counter.
    rewind run --epoch 1790985600 --clock exits --name recorded --root ${root} -- sh -c '${job}'

    rewind replay recorded | tee replay
    grep -q '^identical' replay

    touch $out
  ''
