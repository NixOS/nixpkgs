# Guest user space: a static rewind-init and the initramfs.
#
# The initramfs is laid out like the Nix build sandbox. A run's id hashes
# the initramfs, so the archive has to be reproducible.
{
  lib,
  runCommand,
  writeText,
  cpio,
  busybox-sandbox-shell,
  pkgsStatic,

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

  # rewind-init is a separate Cargo workspace with its own version.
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

  # For `rewind shell`.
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
          license = with lib.licenses; [
            mit
            gpl2Only
          ];
        };
      }
      ''
        mkdir -p root/{dev,proc,sys,tmp,build,etc,bin,nix,rewind}
        cp ${lib.getExe init} root/init

        mkdir -p root/rewind/tools/bin
        cp ${tools}/bin/busybox root/rewind/tools/busybox
        for applet in $(${tools}/bin/busybox --list); do
          ln -s ../busybox root/rewind/tools/bin/$applet
        done

        # The /bin/sh of the Nix build sandbox.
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
