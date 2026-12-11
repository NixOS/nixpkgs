{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "free5gc-n3iwf";
  version = "1.3.6";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "free5gc";
    repo = "n3iwf";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Kl/dvC/gagkc1kWQW+/cxBRzAG+GNAINFNTrro0tfIA=";
  };

  vendorHash = "sha256-2u3Hhnqr0tztD11ZNLpvYzx9A5nuCqFEQ4tw9R/jcyQ=";

  ldflags = [
    "-X github.com/free5gc/util/version.VERSION=v${finalAttrs.version}"
  ];

  postInstall = ''
    mv -v $out/bin/cmd $out/bin/free5gc-n3iwf
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "irrelevant"; # has no version flag, empty string didn't work

  checkFlags = [
<<<<<<< HEAD
<<<<<<< HEAD
    "-skip TestCheckIKEMessage"
=======
<<<<<<< HEAD
    "-skip TestCheckIKEMessage"
=======
    "-skip=TestCheckIKEMessage"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    "-skip=TestCheckIKEMessage"
=======
    "-skip TestCheckIKEMessage"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # --- FAIL: TestCheckIKEMessage (0.00s)
    #     Error Trace:    /build/source/internal/ike/server_test.go:170
    #     Error:          Received unexpected error: dial udp 10.100.100.2:500: connect: network is unreachable
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open source 5G core network based on 3GPP R15";
    homepage = "https://free5gc.org/";
    changelog = "https://github.com/free5gc/n3iwf/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ felbinger ];
    platforms = lib.platforms.linux;
    mainProgram = "free5gc-n3iwf";
  };
})
