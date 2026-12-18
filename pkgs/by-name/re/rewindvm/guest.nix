# The user space of the Rewind VM guest: rewind-init, built static against
# musl so the initramfs needs nothing else, and the initramfs itself.
#
# The initramfs is laid out like the Nix build sandbox: /bin/sh is the
# sandbox shell, /etc/passwd and /etc/group name nixbld and nobody, and
# /build is the builder's home. The monitor appends one more archive at run
# time with the job to run. The archive is uncompressed, since the guest
# would only spend exits decompressing the archive. The hash of the
# initramfs is part of the id of every run, so the archive is reproducible:
# every file is owned by root with the same timestamp, in sorted order.
{
  lib,
  runCommand,
  writeText,
  cpio,
  busybox-sandbox-shell,
  pkgsStatic,

  # The rewindvm source, for crates/rewind-init.
  rewindvmSrc,
}:

let
  meta = {
    homepage = "https://rewindvm.dev/";
    maintainers = with lib.maintainers; [
      fzakaria
      kiara
    ];
    platforms = [ "x86_64-linux" ];
  };

  # rewind-init is a Cargo workspace of its own, with its own Cargo.lock
  # and a version that does not follow the rewindvm releases.
  init = pkgsStatic.rustPlatform.buildRustPackage (finalAttrs: {
    pname = "rewind-init";
    version = "0.1.0";

    src = rewindvmSrc;
    sourceRoot = "${finalAttrs.src.name}/crates/rewind-init";

    cargoHash = "sha256-3RcM+tvj71y8+fwUKk00zRcTISBMgD6hu9aXzix10W0=";

    meta = meta // {
      description = "Init of the Rewind VM guest";
      license = lib.licenses.mit;
      mainProgram = "rewind-init";
    };
  });

  # For `rewind shell`: a static busybox whose ash has line editing,
  # history and completion, and whose applets stand in for the tools a
  # job's PATH lacks.
  tools = pkgsStatic.busybox;

  passwd = writeText "passwd" ''
    root:x:0:0:Nix build user:/build:/noshell
    nixbld:x:1000:100:Nix build user:/build:/noshell
    nobody:x:65534:65534:Nobody:/:/noshell
  '';
  group = writeText "group" ''
    root:x:0:
    nixbld:!:100:
    nogroup:x:65534:
  '';
  hosts = writeText "hosts" ''
    127.0.0.1 localhost
    ::1 localhost
  '';

  initrd =
    runCommand "rewindvm-guest-initrd"
      {
        nativeBuildInputs = [ cpio ];

        meta = meta // {
          description = "Initramfs of the Rewind VM guest";
          # rewind-init is MIT and the two busybox binaries are GPL-2.0-only.
          license = with lib.licenses; [
            mit
            gpl2Only
          ];
        };
      }
      ''
        mkdir -p root/{dev,proc,sys,tmp,build,etc,bin,nix,rewind}
        cp ${lib.getExe init} root/init

        # The busybox for `rewind shell` and a link for each applet.
        mkdir -p root/rewind/tools/bin
        cp ${tools}/bin/busybox root/rewind/tools/busybox
        for applet in $(${tools}/bin/busybox --list); do
          ln -s ../busybox root/rewind/tools/bin/$applet
        done

        # The shell Nix bind-mounts at /bin/sh in the build sandbox, so
        # builders see the same shell in the guest. The static binary is
        # copied in rather than linked to the store path, so a run needs
        # nothing from the store beyond the job's own inputs.
        cp ${busybox-sandbox-shell}/bin/busybox root/bin/sh

        cp ${passwd} root/etc/passwd
        cp ${group} root/etc/group
        cp ${hosts} root/etc/hosts
        chmod 1777 root/tmp
        chmod -R u+w root
        find root -exec touch -h -d @1 {} +

        mkdir -p $out
        (cd root && find . | LC_ALL=C sort | cpio -o -H newc --reproducible -R 0:0 --quiet) > $out/initrd
      '';
in
{
  inherit init initrd;
}
