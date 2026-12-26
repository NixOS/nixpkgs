{
  mkKdeDerivation,
  lib,
  boost,
  qtscxml,
}:
mkKdeDerivation {
  pname = "rocs";

  extraBuildInputs = [
    boost
    qtscxml
  ];

  meta = {
    maintainers = with lib.maintainers; [
      yjymosheng
    ];
  };
}
