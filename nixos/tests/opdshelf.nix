{ lib, ... }:

{
  name = "opdshelf";
  meta.maintainers = with lib.maintainers; [ skilletfun ];

  nodes.machine.services.opdshelf.enable = true;

  testScript = ''
    from xml.etree import ElementTree as ET

    machine.wait_for_unit("opdshelf.service")
    machine.wait_for_open_port(3000)

    response = machine.succeed("curl --fail http://localhost:3000/").strip()
    root = ET.fromstring(response)
    title_el = root.find("{http://www.w3.org/2005/Atom}title")
    assert title_el is not None, "Title element not found"
    title = title_el.text
    assert title == "OPDShelf", f"Title is '{title}', but expected 'OPDShelf'"
  '';
}
