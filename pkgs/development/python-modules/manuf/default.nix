{
  lib,
  buildPackages,
  buildPythonPackage,
  fetchFromGitHub,
  runCommand,
  wireshark-cli,
  pytestCheckHook,
  manuf, # remove when buildPythonPackage supports finalAttrs
}:

buildPythonPackage rec {
  pname = "manuf";
  version = "1.1.5";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "coolbho3k";
    repo = "manuf";
    rev = "${version}";
    hash = "sha256-3CFs3aqwE8rZPwU1QBqAGxNHT5jg7ymG12yBD56gTNI=";
  };

  nativeBuildInputs = [ wireshark-cli ];

  patches = [
    # Do update while building package from wireshark-cli
    ./internal_db_update_nix.patch
    # Fix MANUF_URL for external db update functionality (https://github.com/coolbho3k/manuf/issues/34)
    ./fix_manuf_url.patch
  ];

  postPatch = ''
    tshark -G manuf > manuf/manuf
    # wka is platform-independent data. Taking it from buildPackages avoids
    # cross-building wireshark-cli for it.
    cat ${buildPackages.wireshark-cli}/share/wireshark/wka >> manuf/manuf
  '';

  nativeCheckInputs = [ pytestCheckHook ];

  disabledTests = [ "test_update_update" ];

  pythonImportsCheck = [ "manuf" ];

  passthru.tests = {
    testMacAddress = runCommand "${pname}-test" { } ''
      ${lib.getExe manuf} BC:EE:7B:00:00:00 > $out
      [ "$(cat $out | tr -d '\n')" = "Vendor(manuf='ASUSTekC', manuf_long='ASUSTek COMPUTER INC.', comment=None)" ]
    '';
  };

  meta = {
    homepage = "https://github.com/coolbho3k/manuf";
    description = "Parser library for Wireshark's OUI database";
    mainProgram = "manuf";
    platforms = lib.platforms.linux;
    license = with lib.licenses; [
      lgpl3Plus
      asl20
    ];
    maintainers = with lib.maintainers; [ dsuetin ];
  };
}
