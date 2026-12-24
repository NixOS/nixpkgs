{
  lib,
  fetchFromGitHub,
  unixtools,
  php,
  python3,
  makeWrapper,
  nixosTests,
  # run-time dependencies
  graphviz,
  ipmitool,
  libvirt,
  monitoring-plugins,
  net-snmp,
  nfdump,
  rrdtool,
  system-sendmail,
  dataDir ? "/var/lib/librenms",
  logDir ? "/var/log/librenms",
}:

let
  phpPackage = php.withExtensions ({ enabled, all }: enabled ++ [ all.memcached ]);
in
phpPackage.buildComposerProject2 rec {
  pname = "librenms";
  version = "26.12.1";

  src = fetchFromGitHub {
    owner = "librenms";
    repo = "librenms";
    tag = version;
    hash = "sha256-OTkJEHrvRmbhOtpXQLMqhBYyumw50qkK2DkuyaylkKU=";
  };

  vendorHash = "sha256-q4/pncXSDsWC6IF0XbBIGg7GNmuLoJ/cLltuloQ6Tws=";

  php = phpPackage;

  buildInputs = [
    graphviz
    ipmitool
    libvirt
    monitoring-plugins
    net-snmp
    nfdump
    rrdtool
    system-sendmail
    unixtools.whereis
    (python3.withPackages (
      ps: with ps; [
        pymysql
        python-dotenv
        python-memcached
        redis
        setuptools
        psutil
        command-runner
      ]
    ))
  ];

  nativeBuildInputs = [ makeWrapper ];

  postInstall = ''
    chmod -R u+w $out/share
    mv $out/share/php/librenms/* $out
    rm -r $out/share

    substituteInPlace $out/config/librenms.php \
      --replace-fail "env('FPING_PATH')" '"/run/wrappers/bin/fping"' \
      --replace-fail "env('IPMITOOL_PATH')" '"${ipmitool}/bin/ipmitool"' \
      --replace-fail "env('NFDUMP_PATH')" '"${nfdump}/bin/nfdump"' \
      --replace-fail "env('RRDTOOL_PATH')" '"${rrdtool}/bin/rrdtool"' \
      --replace-fail "env('SENDMAIL_PATH')" '"${system-sendmail}/bin/sendmail"' \
      --replace-fail "env('SNMPBULKWALK_PATH')" '"${net-snmp}/bin/snmpbulkwalk"' \
      --replace-fail "env('SNMPGET_PATH')" '"${net-snmp}/bin/snmpget"' \
      --replace-fail "env('SNMPGETNEXT_PATH')" '"${net-snmp}/bin/snmpgetnext"' \
      --replace-fail "env('SNMPTRANSLATE_PATH')" '"${net-snmp}/bin/snmptranslate"' \
      --replace-fail "env('SNMPTRAP_PATH')" '"${net-snmp}/bin/snmptrap"' \
      --replace-fail "env('SNMPWALK_PATH')" '"${net-snmp}/bin/snmpwalk"' \
      --replace-fail "env('TRACEROUTE_PATH')" '"/run/wrappers/bin/traceroute"' \
      --replace-fail "env('VIRSH_PATH')" '"${libvirt}/bin/virsh"'

    if grep -q /usr/bin $out/resources/definitions/config_definitions.json; then
      echo "Please patch the extra /usr/bin paths found above!"
      exit 1
    fi

    substituteInPlace $out/LibreNMS/wrapper.py --replace-fail '/usr/bin/env php' '${phpPackage}/bin/php'
    substituteInPlace $out/LibreNMS/__init__.py --replace-fail '"/usr/bin/env", "php"' '"${phpPackage}/bin/php"'
    substituteInPlace $out/snmp-scan.py --replace-fail '"/usr/bin/env", "php"' '"${phpPackage}/bin/php"'

    substituteInPlace $out/app/Listeners/CommandStartingListener.php \
      --replace-fail "! function_exists('posix_getpwuid') || ! function_exists('posix_geteuid')" "true"

    wrapProgram $out/daily.sh --prefix PATH : ${phpPackage}/bin

    rm -rf $out/logs $out/rrd $out/bootstrap/cache $out/storage $out/.env
    ln -s ${logDir} $out/logs
    ln -s ${dataDir}/config.php $out/config.php
    ln -s ${dataDir}/.env $out/.env
    ln -s ${dataDir}/rrd $out/rrd
    ln -s ${dataDir}/storage $out/storage
    ln -s ${dataDir}/cache $out/bootstrap/cache
  '';

  passthru = {
    phpPackage = phpPackage;
    tests.librenms = nixosTests.librenms;
  };

  meta = {
    description = "Auto-discovering PHP/MySQL/SNMP based network monitoring";
    homepage = "https://www.librenms.org/";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      netali
      johannwagner
    ];
    platforms = lib.platforms.linux;
  };
}
