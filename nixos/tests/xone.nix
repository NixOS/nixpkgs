{ lib, ... }:
{
  name = "xone";
  meta.maintainers = with lib.maintainers; [ tomfitzhenry ];

  nodes = {
    machine = {
      hardware.xone.enable = true;
      # Avoid unfree xone-dongle-firmware, which fails evaluation in Hydra tests.
      hardware.firmware = lib.mkForce [ ];
    };

    dongleOnly = {
      hardware.xone.enable = true;
      hardware.xone.wired.enable = false;
      hardware.firmware = lib.mkForce [ ];
    };
  };

  testScript = ''
    start_all()
    machine.wait_for_unit("multi-user.target")
    dongleOnly.wait_for_unit("multi-user.target")

    machine.fail("modinfo xpad-noone")
    machine.succeed("modprobe -b 'usb:v045Ep028Ed0000dc00dsc00dp00icFFisc5Dip01in00'")
    machine.succeed("modprobe -b 'usb:v045Ep02FEd0000dc00dsc00dp00ic00isc00ip00in00'")

    mods = machine.succeed("cut -d' ' -f1 /proc/modules").splitlines()
    # /proc/modules is reverse load order, so xone_wired must appear after xpad.
    assert mods.index("xpad") < mods.index("xone_wired"), mods
    assert "xone_dongle" in mods, mods
    assert "mt76x2u" not in mods, mods

    dongleOnly.succeed("modprobe -b 'usb:v045Ep028Ed0000dc00dsc00dp00icFFisc5Dip01in00'")
    dongleOnly.succeed("modprobe -b 'usb:v045Ep02FEd0000dc00dsc00dp00ic00isc00ip00in00'")

    mods = dongleOnly.succeed("cut -d' ' -f1 /proc/modules").splitlines()
    assert "xpad" in mods, mods
    assert "xone_dongle" in mods, mods
    assert "xone_wired" not in mods, mods
    assert "mt76x2u" not in mods, mods
  '';
}
