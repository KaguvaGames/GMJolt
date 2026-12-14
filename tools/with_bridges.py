# A COPY of the demo with GMglTF, GMVoxel, GMTerrain and the scripts of bridges/, so that the self-test covers them too.
#     python tools/with_bridges.py <folder that holds the repos GMJolt, GMglTF, GMVoxel, GMTerrain> <new folder>
import pathlib, re, shutil, sys
root, out = map(pathlib.Path, sys.argv[1:3])
me = root / "GMJolt"
shutil.rmtree(out, ignore_errors=True)
shutil.copytree(me / "source/GMJolt_gml", out, ignore=shutil.ignore_patterns("source", "output"))
entry = lambda kind, name: '    {"id":{"name":"%s","path":"%s/%s/%s.yy",},},\n' % (name, kind, name, name)
new = ""
script = (out / "scripts/GMJolt_Tools/GMJolt_Tools.yy").read_text(encoding="utf8")
for ext in ("GMglTF", "GMVoxel", "GMTerrain"):
    proj = root / ext / "source" / (ext + "_gml")
    shutil.copytree(proj / "extensions" / ext, out / "extensions" / ext, ignore=shutil.ignore_patterns("source"))
    new += entry("extensions", ext)
    for s in sorted(p.name for p in (proj / "scripts").glob(ext + "_*")):
        shutil.copytree(proj / "scripts" / s, out / "scripts" / s)
        new += entry("scripts", s)
for gml in sorted((me / "bridges").glob("*.gml")):
    d = out / "scripts" / gml.stem
    d.mkdir()
    shutil.copy(gml, d)
    (d / (gml.stem + ".yy")).write_text(script.replace("GMJolt_Tools", gml.stem), encoding="utf8", newline="\n")
    new += entry("scripts", gml.stem)
for yy in list(out.glob("extensions/*/*.yy")) + list(out.glob("scripts/*/*.yy")):
    t = yy.read_text(encoding="utf8")
    if not yy.name.startswith("ExtensionCore"):
        t = re.sub(r'"parent":\s*\{[^}]*\}', '"parent":{"name":"GMJolt","path":"folders/GMJolt.yy",}', t)
    yy.write_text(t, encoding="utf8", newline="\n")
yyp = out / "GMJolt.yyp"
t = yyp.read_text(encoding="utf8")
at = t.index('    {"id":{"name":"GMJolt",')
t = t[:at] + new + t[at:]
at = t.index('"IncludedFiles":[') + len('"IncludedFiles":[')
(out / "datafiles/models").mkdir(parents=True, exist_ok=True)
shutil.copy(root / "GMglTF/source/GMglTF_gml/datafiles/models/fox.glb", out / "datafiles/models")
t = t[:at] + '\n    {"$GMIncludedFile":"","%Name":"fox.glb","CopyToMask":-1,"filePath":"datafiles/models","name":"fox.glb","resourceType":"GMIncludedFile","resourceVersion":"2.0",},' + t[at:]
yyp.write_text(t, encoding="utf8", newline="\n")
tests = out / "scripts/scr_jt_tests/scr_jt_tests.gml"
t = tests.read_text(encoding="utf8")
t = t.replace('["shutdown", jt_shutdown]', '["bridges", jt_bridges], ["shutdown", jt_shutdown]')
tests.write_text(t, encoding="utf8", newline="\n")
print("ready:", out)
