{
  evalSystem,
  runCommand,
  dtc,
  fastrpc,
}:
let
  boardPackage = runCommand "fastrpc-test-board" { } ''
    mkdir -p "$out/lib/dsp/cdsp"
    echo board > "$out/lib/dsp/cdsp/shell"
  '';
  application = runCommand "fastrpc-test-application" { } ''
    mkdir -p "$out/lib/dsp/"{adsp,cdsp}
    touch "$out/lib/dsp/adsp/unselected"
    echo application > "$out/lib/dsp/cdsp/library"
  '';
  model = ''Test board: "ARM"'';
  configure =
    module:
    (evalSystem {
      imports = [ module ];
      system.stateVersion = "26.11";
      documentation.enable = false;
      services.fastrpc = {
        enable = true;
        inherit boardPackage;
      };
    }).config;
  defaults = configure { services.fastrpc.machineName = model; };
  computeOnly = configure {
    services.fastrpc = {
      machineName = model;
      dspArch.cdsp = "v81";
    };
  };
  selected = configure {
    hardware.deviceTree = {
      enable = true;
      name = "board.dtb";
      dtbSource = runCommand "fastrpc-test-dtb" { nativeBuildInputs = [ dtc ]; } ''
        mkdir -p "$out"
        dtc -I dts -O dtb -o "$out/board.dtb" <<'EOF'
        /dts-v1/;
        / { model = ${builtins.toJSON model}; };
        EOF
      '';
    };
    services.fastrpc = {
      dspArch = {
        adsp = "v68";
        cdsp = "v81";
        mdsp = "v60";
        sdsp = "v6a";
      };
      extraDspPackages.cdsp = [ application ];
      rootDaemons = [ "cdsp" ];
      audioPd.enable = true;
      sensorsPd.enable = true;
    };
  };
  yaml = config: config.environment.etc."qcom/conf.d/fastrpc.yaml";
  etc = selected.environment.etc;
in
assert defaults.users.groups ? fastrpc;
assert (yaml selected).mode == "0444";
runCommand "fastrpc-nixos-test"
  {
    meta = { inherit (fastrpc.meta) maintainers platforms; };
  }
  ''
    test -f ${defaults.environment.etc."qcom/fastrpc/dsp".source}/cdsp/shell
    cat > expected.yaml <<'EOF'
    machines:
      ${builtins.toJSON model}:
        DSP_LIBRARY_PATH: fastrpc/dsp
    EOF
    cmp expected.yaml ${(yaml defaults).source}
    { cat expected.yaml; echo '    CDSP_ARCH: v81'; } | cmp - ${(yaml computeOnly).source}
    cat >> expected.yaml <<'EOF'
        ADSP_ARCH: v68
        CDSP_ARCH: v81
        MDSP_ARCH: v60
        SDSP_ARCH: v6a
    EOF
    cmp expected.yaml ${(yaml selected).source}

    dsp=${etc."qcom/fastrpc/dsp".source}
    test "$(cat "$dsp/cdsp/shell")" = board
    test "$(cat "$dsp/cdsp/library")" = application
    test ! -e "$dsp/adsp/unselected"

    rules=${etc."udev/rules.d".source}/60-fastrpc.rules
    grep -qF 'GROUP="fastrpc", MODE="0640", TAG+="systemd"' "$rules"
    grep -F 'setfacl -m g:fastrpc:rw' "$rules"
    if grep -E 'SYSTEMD_WANTS|PROGRAM==' "$rules"; then
      exit 1
    fi

    units=${etc."systemd/system".source}
    defaultUnits=${defaults.environment.etc."systemd/system".source}
    test -z "$(find "$defaultUnits" -path '*device.wants/*rpcd*.service')"
    for suffix in "" '\x2dsecure'; do
      cdsp="$units/dev-fastrpc\x2dcdsp$suffix.device.wants"
      adsp="$units/dev-fastrpc\x2dadsp$suffix.device.wants"
      grep -F 'ExecStart=${fastrpc}/bin/cdsprpcd' "$cdsp/cdsprpcd.service"
      grep -F 'ExecStart=${fastrpc}/bin/adsprpcd audiopd' "$adsp/adsprpcd_audiopd.service"
      grep -F 'ExecStart=${fastrpc}/bin/adsprpcd sensorspd adsp' "$adsp/adsprpcd_sensorspd.service"
      test ! -e "$adsp/adsprpcd.service"
    done
    touch "$out"
  ''
