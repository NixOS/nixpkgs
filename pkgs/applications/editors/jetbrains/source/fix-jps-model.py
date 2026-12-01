import sys
import xml.etree.ElementTree as ET
from pathlib import Path

root = Path(sys.argv[1])
rpc_jar, expects_jar = sys.argv[2], sys.argv[3]

plugins = [
    (rpc_jar, {"fleet.rpc"}, "@community//fleet/compiler-plugins/rpc:rpc-plugin"),
    (
        expects_jar,
        {"fleet.util.multiplatform", "intellij.platform.multiplatformSupport"},
        "@community//fleet/compiler-plugins/expects:expects-plugin",
    ),
]

modules_xml = ET.parse(root / ".idea" / "modules.xml")
imls = {}
for module in modules_xml.getroot().iter("module"):
    path = Path(module.get("filepath").replace("$PROJECT_DIR$", str(root)))
    if path.exists():
        imls[path.stem] = path

deps = {}
exported = {}
for name, path in imls.items():
    tree = ET.parse(path)
    deps[name] = set()
    exported[name] = set()
    for entry in tree.getroot().iter("orderEntry"):
        if entry.get("type") != "module":
            continue
        dep = entry.get("module-name")
        deps[name].add(dep)
        if entry.get("exported") is not None:
            exported[name].add(dep)

kotlinc = ET.parse(root / ".idea" / "kotlinc.xml").getroot()


def project_option(component, option):
    for c in kotlinc.iter("component"):
        if c.get("name") == component:
            for o in c.iter("option"):
                if o.get("name") == option:
                    return o.get("value")
    return None


jvm_target = project_option("Kotlin2JvmCompilerArguments", "jvmTarget")
api_version = project_option("KotlinCommonCompilerArguments", "apiVersion")
language_version = project_option("KotlinCommonCompilerArguments", "languageVersion")
additional_arguments = project_option("KotlinCompilerSettings", "additionalArguments")


def child(parent, tag, **attrs):
    for c in parent.findall(tag):
        if all(c.get(k) == v for k, v in attrs.items()):
            return c
    return ET.SubElement(parent, tag, attrs)


def kotlin_configuration(module_root):
    manager = None
    for c in module_root.findall("component"):
        if c.get("name") == "FacetManager":
            manager = c
    if manager is None:
        manager = ET.Element("component", {"name": "FacetManager"})
        module_root.insert(0, manager)
    facet = None
    for f in manager.findall("facet"):
        if f.get("type") == "kotlin-language":
            facet = f
    if facet is None:
        facet = ET.SubElement(manager, "facet", {"type": "kotlin-language", "name": "Kotlin"})
        configuration = ET.SubElement(
            facet,
            "configuration",
            {
                "version": "5",
                "platform": f"JVM {jvm_target}",
                "allPlatforms": f"JVM [{jvm_target}]",
                "useProjectSettings": "false",
            },
        )
        settings = ET.SubElement(configuration, "compilerSettings")
        ET.SubElement(settings, "option", {"name": "additionalArguments", "value": additional_arguments})
        arguments = ET.SubElement(configuration, "compilerArguments")
        strings = ET.SubElement(arguments, "stringArguments")
        ET.SubElement(strings, "stringArg", {"name": "jvmTarget", "arg": jvm_target})
        ET.SubElement(strings, "stringArg", {"name": "apiVersion", "arg": api_version})
        ET.SubElement(strings, "stringArg", {"name": "languageVersion", "arg": language_version})
    return child(facet, "configuration")


targets = {name: [] for name in imls}
for jar, roots, label in plugins:
    exporters = set(roots)
    changed = True
    while changed:
        changed = False
        for name in imls:
            if name not in exporters and exported[name] & exporters:
                exporters.add(name)
                changed = True
    for name, path in imls.items():
        build = path.parent / "BUILD.bazel"
        explicit = build.exists() and label in build.read_text()
        if deps[name] & exporters or name in roots or explicit:
            targets[name].append(jar)

for name, path in imls.items():
    original = path.read_text()
    text = original.replace("$KOTLIN_COMPOSE_COMPILER_PLUGIN$", "$KOTLIN_BUNDLED$/lib/compose-compiler-plugin.jar")
    text = text.replace(" -Werror", "").replace("-Werror ", "")
    tree = ET.ElementTree(ET.fromstring(text))
    for entry in tree.getroot().iter("orderEntry"):
        if entry.get("type") in ("module", "library") and entry.get("scope") != "TEST":
            entry.set("exported", "")
    if not targets[name]:
        tree.write(path, encoding="UTF-8", xml_declaration=True)
        continue
    configuration = kotlin_configuration(tree.getroot())
    configuration.set("useProjectSettings", "false")
    arguments = child(configuration, "compilerArguments")
    arrays = child(arguments, "arrayArguments")
    classpaths = child(arrays, "arrayArg", name="pluginClasspaths")
    args = child(classpaths, "args")
    if args.text and args.text.strip():
        ET.SubElement(args, "arg").text = args.text.strip()
        args.text = None
    for jar in targets[name]:
        ET.SubElement(args, "arg").text = jar
    tree.write(path, encoding="UTF-8", xml_declaration=True)
    print(f"{name}: {', '.join(Path(j).name for j in targets[name])}")
