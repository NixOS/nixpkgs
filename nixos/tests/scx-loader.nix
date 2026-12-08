{ pkgs, lib, ... }:

{
  name = "scx-loader";
  meta.maintainers = with lib.maintainers; [ ccicnce113424 ] ++ pkgs.scx.full.meta.maintainers;

  nodes.machine = {
    boot.kernelPackages = pkgs.linuxPackages_latest;
    services.scx-loader = {
      enable = true;
      config.default_sched = lib.mkDefault "scx_bpfland";
    };

    specialisation = {
      beerland.configuration.services.scx-loader.config.default_sched = "scx_beerland";
      bpfland.configuration.services.scx-loader.config.default_sched = "scx_bpfland";
      cake.configuration.services.scx-loader.config.default_sched = "scx_cake";
      cosmos.configuration.services.scx-loader.config.default_sched = "scx_cosmos";
      eevdf.configuration.services.scx-loader.config.default_sched = "scx_eevdf";
      flash.configuration.services.scx-loader.config.default_sched = "scx_flash";
      flow.configuration.services.scx-loader.config.default_sched = "scx_flow";
      forge.configuration.services.scx-loader.config.default_sched = "scx_forge";
      lavd.configuration.services.scx-loader.config.default_sched = "scx_lavd";
      mlfq.configuration.services.scx-loader.config.default_sched = "scx_mlfq";
      p2dq.configuration.services.scx-loader.config.default_sched = "scx_p2dq";
      pandemonium.configuration.services.scx-loader.config.default_sched = "scx_pandemonium";
      rburst.configuration.services.scx-loader.config.default_sched = "scx_rburst";
      reevdf.configuration.services.scx-loader.config.default_sched = "scx_reevdf";
      rlocal.configuration.services.scx-loader.config.default_sched = "scx_rlocal";
      rusty.configuration.services.scx-loader.config.default_sched = "scx_rusty";
      rvtime.configuration.services.scx-loader.config.default_sched = "scx_rvtime";
      tickless.configuration.services.scx-loader.config.default_sched = "scx_tickless";
    };
  };

  testScript = ''
    specialisation = [
        "beerland",
        "bpfland",
        "cake",
        "cosmos",
        "eevdf",
        "flash",
        "flow",
        "forge",
        "lavd",
        "mlfq",
        "p2dq",
        "pandemonium",
        "rburst",
        "reevdf",
        "rlocal",
        "rusty",
        "rvtime",
        "tickless",
    ]

    def activate_specialisation(name: str):
        machine.succeed(f"/run/booted-system/specialisation/{name}/bin/switch-to-configuration test >&2")

    machine.wait_for_unit("multi-user.target")
    output = machine.succeed("scxctl get").strip()
    assert output == "running Bpfland in Auto mode", f"Unexpected scxctl output: {output!r}"

    for sched in specialisation:
        with subtest(f"{sched}"):
            activate_specialisation(sched)
            machine.succeed("systemctl restart scx_loader.service")
            machine.succeed(f"ps -U root -u root u | grep scx_{sched}")
  '';
}
