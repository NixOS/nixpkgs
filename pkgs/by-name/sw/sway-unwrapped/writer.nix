{ pkgs }:
/**
  Nix-ified Sway config writer.

   Usage:
     writeSway "sway-config" [
       { set = { name = "mod"; value = "Mod4"; }; }
       { font = "pango:JetBrainsMono Nerd Font, Font Awesome 7 Free Solid 11"; }
       { output = { name = "eDP-1"; bg = { color = "#1e1e2e"; solid = true; }; }; }
       { input = { criteria = "type:touchpad"; settings = [ { dwt = "enabled"; } ]; }; }
       { bindsym = { combo = "$mod+Return"; command = "exec $term"; }; }
       { bar = { body = [ { position = "top"; } ]; }; }
       "" # blank line
       "# comment"
     ]

   Top-level entries are declarative attrsets (one key per directive) or raw strings.
   Under the hood, each directive is rendered by a dedicated *Config helper.
*/
let
  isAttrs = v: builtins.isAttrs v;
  isList = v: builtins.isList v;
  has = a: k: isAttrs a && builtins.hasAttr k a;

  boolWord = v: if v then "yes" else "no";

  renderScalar =
    v:
    if builtins.isBool v then
      boolWord v
    else if builtins.isInt v || builtins.isFloat v then
      builtins.toString v
    else
      builtins.toString v;

  # --- Helper methods: each generates the Sway config string for one directive ---

  setSym =
    { name, value }:
    let
      var = if builtins.substring 0 1 name == "$" then name else "\$${name}";
    in
    "set ${var} ${value}";

  fontConfig = font: "font ${font}";

  simpleConfig = name: value: "${name} ${renderScalar value}";

  outputSubcommand =
    name: value:
    if name == "bg" || name == "background" then
      if has value "solid" && value.solid then
        "${name} ${value.color} solid_color"
      else if has value "solid_color" then
        "${name} ${value.solid_color} solid_color"
      else if has value "image" then
        "${name} ${value.image} ${value.mode}${
          if has value "fallback_color" then " ${value.fallback_color}" else ""
        }"
      else if has value "color" then
        "${name} ${value.color}${if has value "mode" then " ${value.mode}" else ""}"
      else
        throw "writeSway.output: bg/background needs image+mode or color+solid"
    else if name == "mode" || name == "resolution" || name == "res" then
      if isAttrs value then
        let
          custom = if has value "custom" && value.custom then "--custom " else "";
          rate = if has value "rate" then "@${toString value.rate}Hz" else "";
        in
        "${name} ${custom}${toString value.width}x${toString value.height}${rate}"
      else
        "${name} ${toString value}"
    else if name == "position" || name == "pos" then
      if isAttrs value then
        "${name} ${toString value.x} ${toString value.y}"
      else
        "${name} ${toString value}"
    else if builtins.isBool value then
      "${name} ${boolWord value}"
    else
      "${name} ${toString value}";

  outputConfig =
    spec:
    if !(has spec "name") then
      throw "writeSway.output: requires 'name'"
    else
      let
        subKeys = builtins.filter (k: k != "name") (builtins.attrNames spec);
      in
      builtins.concatStringsSep "\n" (
        map (k: "output ${spec.name} ${outputSubcommand k spec.${k}}") subKeys
      );

  inputSettingsConfig =
    indent: settings:
    if isList settings then
      builtins.concatStringsSep "\n" (
        map (
          s:
          if builtins.isString s then
            s
          else
            let
              k = builtins.head (builtins.attrNames s);
              v = s.${k};
            in
            "${indent}${k} ${renderScalar v}"
        ) settings
      )
    else
      builtins.concatStringsSep "\n" (
        map (k: "${indent}${k} ${renderScalar settings.${k}}") (builtins.attrNames settings)
      );

  inputConfig =
    indent: spec:
    if !(has spec "criteria") then
      throw "writeSway.input: requires 'criteria'"
    else if !(has spec "settings") then
      throw "writeSway.input: requires 'settings'"
    else
      "input ${spec.criteria} {\n${inputSettingsConfig "    ${indent}" spec.settings}\n${indent}}";

  bindsymConfig =
    key: spec:
    if builtins.isString spec then
      "${key} ${spec}"
    else
      let
        flags = if has spec "flags" then (builtins.concatStringsSep " " spec.flags) + " " else "";
      in
      "${key} ${flags}${spec.combo} ${spec.command}";

  execConfig =
    key: spec: if builtins.isString spec then "${key} ${spec}" else "${key} ${spec.command}";

  floatingModifierConfig =
    spec:
    if builtins.isString spec then
      "floating_modifier ${spec}"
    else
      "floating_modifier ${spec.modifier or spec.mod} ${spec.mode or "normal"}";

  forWindowConfig =
    spec:
    if builtins.isString spec then
      "for_window ${spec}"
    else
      "for_window ${spec.criteria} ${spec.command}";

  modeConfig =
    indent: spec:
    let
      pango = if has spec "pango_markup" && spec.pango_markup then "--pango_markup " else "";
      inner = renderEntries "    ${indent}" spec.body;
    in
    ''mode ${pango}"${spec.name}" {'' + "\n${inner}\n${indent}}";

  barConfig =
    indent: spec:
    let
      idPart = if has spec "id" then " ${spec.id}" else "";
      inner = renderEntries "    ${indent}" (spec.body or spec.settings);
    in
    "bar${idPart} {\n${inner}\n${indent}}";

  colorsConfig = indent: entries: "colors {\n${renderEntries "    ${indent}" entries}\n${indent}}";

  clientConfig =
    key: spec:
    if builtins.isString spec then
      "${key} ${spec}"
    else
      "${key} ${spec.border} ${spec.background} ${spec.text} ${spec.indicator} ${spec.child_border}";

  workspaceColorConfig = key: spec: "${key} ${spec.border} ${spec.background} ${spec.text}";

  # --- Renderer/dispatcher: turns a Nix-ified entry into a Sway config string ---

  renderEntry =
    indent: entry:
    if builtins.isString entry then
      entry
    else if isAttrs entry then
      let
        keys = builtins.attrNames entry;
      in
      if builtins.length keys != 1 then
        throw "writeSway: each directive attrset must have exactly one key, got: ${builtins.toJSON keys}"
      else
        let
          key = builtins.head keys;
          value = entry.${key};
        in
        if key == "set" then
          "${indent}${setSym value}"
        else if key == "font" then
          "${indent}${fontConfig value}"
        else if key == "output" then
          # outputConfig may return multiple lines (one per subcommand)
          let
            rendered = outputConfig value;
          in
          if indent == "" then
            rendered
          else
            builtins.concatStringsSep "\n" (
              map (l: "${indent}${l}") (builtins.filter builtins.isString (builtins.split "\n" rendered))
            )
        else if key == "input" then
          "${indent}${inputConfig indent value}"
        else if key == "bindsym" || key == "bindcode" then
          "${indent}${bindsymConfig key value}"
        else if key == "exec" || key == "exec_always" then
          "${indent}${execConfig key value}"
        else if key == "floating_modifier" then
          "${indent}${floatingModifierConfig value}"
        else if key == "for_window" then
          "${indent}${forWindowConfig value}"
        else if key == "mode" then
          "${indent}${modeConfig indent value}"
        else if key == "bar" then
          if isList value then
            "${indent}bar {\n${renderEntries "    ${indent}" value}\n${indent}}"
          else
            "${indent}${barConfig indent value}"
        else if key == "colors" && isList value then
          "${indent}${colorsConfig indent value}"
        else if builtins.match "client\\..*" key != null then
          "${indent}${clientConfig key value}"
        else if
          isAttrs value
          && (has value "border" && has value "background" && has value "text")
          && !(has value "indicator")
        then
          "${indent}${workspaceColorConfig key value}"
        else if isAttrs value && (has value "border" && has value "background" && has value "text") then
          "${indent}${clientConfig key value}"
        else if isList value then
          "${indent}${key} {\n${renderEntries "    ${indent}" value}\n${indent}}"
        else if isAttrs value && has value "body" then
          let
            header =
              if has value "name" then
                ''${key} "${value.name}"''
              else if has value "criteria" then
                "${key} ${value.criteria}"
              else
                key;
          in
          "${indent}${header} {\n${renderEntries "    ${indent}" value.body}\n${indent}}"
        else if isAttrs value then
          throw "writeSway: unsupported structured value for '${key}' with keys: ${builtins.toJSON (builtins.attrNames value)}"
        else
          "${indent}${simpleConfig key value}"
    else
      throw "writeSway: entry must be a string or attrset, got: ${builtins.typeOf entry}";

  renderEntries = indent: entries: builtins.concatStringsSep "\n" (map (renderEntry indent) entries);

  render = entries: renderEntries "" entries + "\n";

  # Nix-writer style entry point.
  writeSway = name: entries: pkgs.writeText name (render entries);
in
{
  inherit
    writeSway
    ;
}
