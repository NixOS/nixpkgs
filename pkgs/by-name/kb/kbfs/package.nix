{
  lib,
  stdenv,
  buildGoModule,
  fuse3,
  keybase,
  makeBinaryWrapper,
  nixosTests,
}:

buildGoModule {
  pname = "kbfs";

  inherit (keybase) src version vendorHash;

  modRoot = "go";
  subPackages = [
    "kbfs/kbfsfuse"
    "kbfs/redirector"
    "kbfs/kbfsgit/git-remote-keybase"
  ];

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    makeBinaryWrapper
  ];

  postConfigure = lib.optionalString stdenv.hostPlatform.isLinux ''
    substituteInPlace kbfs/libfuse/mounter.go \
      --replace-fail '"fusermount"' '"fusermount3"'
    substituteInPlace vendor/bazil.org/fuse/mount_linux.go \
      --replace-fail '"fusermount"' '"fusermount3"' \
      --replace-fail 'fusermount: failed to open' 'fusermount3: failed to open' \
      --replace-fail 'fusermount: failed to access mountpoint ' 'fusermount3: failed to access mountpoint '
    substituteInPlace vendor/bazil.org/fuse/unmount_linux.go \
      --replace-fail '"fusermount"' '"fusermount3"'
  '';

  # Use --suffix so /run/wrappers/bin/fusermount3 takes precedence on NixOS.
  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/kbfsfuse \
      --suffix PATH : "${lib.makeBinPath [ fuse3 ]}"
  '';

  tags = [ "production" ];
  ldflags = [
    "-s"
    "-w"
  ];

  passthru.tests = lib.optionalAttrs stdenv.hostPlatform.isLinux {
    inherit (nixosTests) kbfs;
  };

  meta = {
    homepage = "https://keybase.io/docs/kbfs";
    description = "Keybase filesystem";
    maintainers = with lib.maintainers; [
      avaq
      rvolosatovs
      bennofs
      np
      shofius
    ];
    license = lib.licenses.bsd3;
  };
}
