{
  lib,
  rustPlatform,
  fetchCrate,
  fetchpatch2,
  systemd,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "droid-juicer";
  version = "0.4.3";

  __structuredAttrs = true;

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-SDP5698VqkMTkFMYnyawmpxQtFh//+k4pNIvABep5gE=";
  };

  patches = [
    # https://gitlab.com/mobian1/droid-juicer/-/merge_requests/36
    (fetchpatch2 {
      name = "update-firmware-paths-to-mainline-conventions.patch";
      url = "https://gitlab.com/mobian1/droid-juicer/-/commit/b1cca4b6ecc9452ca991d7715936886bf20549dc.patch";
      hash = "sha256-ZuMPzdr709szsuuRljzAuWxDXOyewcfviJDhKheJEmQ=";
    })
    # https://gitlab.com/mobian1/droid-juicer/-/merge_requests/48
    (fetchpatch2 {
      name = "allow-specifying-paths-from-env.patch";
      url = "https://gitlab.com/phodina/droid-juicer/-/commit/08e29ed3f0700897c044007a112b0a698dc70aa8.patch";
      hash = "sha256-Y2E+2yPqsWSoHSQ2DV5mWPYex1J0Ocp+W+kK2aF6tKo=";
    })
    (fetchpatch2 {
      name = "allow-overriding-default-config-dir-at-build-time.patch";
      url = "https://gitlab.com/phodina/droid-juicer/-/commit/eacb7bfc6ce91dfbac6567583344ccbd62d266fb.patch";
      hash = "sha256-vE6+AmuzY/yk6W03foaNWR6Ji6c/qdGhT8j4/s4Ex2Y=";
    })
  ];

  cargoHash = "sha256-zoFMKac44DndVVEH1u0n57de5HPFdmB6SBhxCU3n5ao=";

  env.DROID_JUICER_DEFAULT_CONFIG_DIR = "${placeholder "out"}/share/droid-juicer/configs";

  nativeBuildInputs = [ rustPlatform.bindgenHook ];

  checkFlags = [
    # reads /sys/module/firmware_class/parameters/path
    "--skip=tests::default_main_config"
  ];

  postInstall = ''
    install -Dm644 configs/*.toml -t $out/share/droid-juicer/configs
    install -Dm644 droid-juicer.service -t $out/lib/systemd/system

    substituteInPlace $out/lib/systemd/system/droid-juicer.service \
      --replace-fail "/usr/bin/droid-juicer" "$out/bin/droid-juicer" \
      --replace-fail "/usr/sbin/reboot" "${lib.getExe' systemd "systemctl"} reboot" \
      --replace-fail 'ExecStartPre=-/usr/bin/plymouth display-message --text="Extracting binary firmware..."' ""
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Extract firmware from Android vendor partitions";
    homepage = "https://gitlab.com/mobian1/droid-juicer";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ phodina ];
    platforms = lib.platforms.linux;
    mainProgram = "droid-juicer";
  };
})
