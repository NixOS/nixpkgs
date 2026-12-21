{
  lib,
  stdenv,
  buildPythonPackage,
  pythonAtLeast,
  python,
  fetchPypi,
  absl-py,
  etils,
}:

let
  pyShortVersion = "cp${builtins.replaceStrings [ "." ] [ "" ] python.pythonVersion}";

  wheels = {
    x86_64-linux = {
      platform = "manylinux2014_x86_64.manylinux_2_17_x86_64";
      hashes = {
        cp311 = "sha256-9ABPzOt5YaLMAJACjmij7rkdP1s4wA1gtTP3AE0dP3s=";
        cp312 = "sha256-RY9mWN6GyTabI//mTcsxOTqRm5GuLxUUfuK+sgELEio=";
        cp313 = "sha256-E98a7Js4r+mJc79f489SP4PKkEsEI9hTGZMIdxRbjyg=";
        cp314 = "sha256-idLPX0cJvjxsKzDA02YAUiM3VjP/zmbcsT2SegvcUig=";
      };
    };
    aarch64-linux = {
      platform = "manylinux2014_aarch64.manylinux_2_17_aarch64";
      hashes = {
        cp311 = "sha256-n5FjY2YDiv6lUGHMU5YB41PQTr8yYIrocX30pO29Md8=";
        cp312 = "sha256-cYQD3Jo2RRml/EQO2eJ4QHfpZUidWkTJaXDTEBEB4c0=";
        cp313 = "sha256-rf5skpGDY3R1OcDKpXn1aPdarAea17vU689/2wLlRhs=";
        cp314 = "sha256-BrF6CpC8dKgMTrrQuZ8OA5rbAXRrZz2z16VjLYsTjd0=";
      };
    };
    aarch64-darwin = {
      platform = "macosx_11_0_arm64";
      hashes = {
        cp311 = "sha256-igyu4X0lg2ODkfufkMnBKkP5ZlV28Y7DYEuknWK9Lcw=";
        cp312 = "sha256-2towX6Dfo/1vXyY8Q+03VG+BXk8zzjCwZhdThN6tdS4=";
        cp313 = "sha256-+pT6BTwa+uzBg6HDFGP9idG3sUjMUmCVv8UKtYln5Hw=";
        cp314 = "sha256-FPrLcT/FXqYSz4U8CrvGAgMq5hnrhQN686pB3E4n7tY=";
      };
    };
  };

  system = stdenv.hostPlatform.system;
  wheel = wheels.${system} or (throw "array-record: unsupported system ${system}");
in
buildPythonPackage (finalAttrs: {
  pname = "array-record";
  version = "0.8.3";
  format = "wheel";

  disabled = pythonAtLeast "3.15";

  src = fetchPypi {
    inherit (finalAttrs) version;
    format = "wheel";
    pname = "array_record";
    dist = pyShortVersion;
    python = pyShortVersion;
    abi = pyShortVersion;
    inherit (wheel) platform;
    hash =
      wheel.hashes.${pyShortVersion}
        or (throw "${finalAttrs.pname} is missing hash for ${pyShortVersion} on ${system}");
  };

  dependencies = [
    absl-py
    etils
  ]
  ++ etils.optional-dependencies.epath;

  pythonImportsCheck = [ "array_record" ];

  meta = {
    description = "New file format derived from Riegeli, achieving a new frontier of IO efficiency";
    homepage = "https://github.com/google/array_record";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    platforms = lib.attrNames wheels;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
