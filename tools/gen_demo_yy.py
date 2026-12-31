"""Writes the demo's .yy files and GMJolt.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, re, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMJolt_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_jt_app')
write(os.path.join(d, 'obj_jt_app.yy'), object_yy('obj_jt_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
dummy = os.path.join(G, 'objects', 'obj_jt_dummy')
os.makedirs(dummy, exist_ok=True)
write(os.path.join(dummy, 'obj_jt_dummy.yy'), object_yy('obj_jt_dummy', [], None))
SCRIPTS = ["scr_jt_show", "scr_jt_kit", "scr_jt_toys", "scr_jt_demo", "scr_jt_tests", "scr_jt_bench"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'shaders', 'shd_jolt', 'shd_jolt.yy'), shader_yy('shd_jolt', 'GMJolt'))
write(os.path.join(G, 'rooms', 'rm_jt_demo', 'rm_jt_demo.yy'), room_yy('rm_jt_demo', ['obj_jt_app']))

# The workshop's look with fewer samples, made from the full one: quick to play with, simple for a slow graphics card
LESS = {'live': {'SEARCHES': 6, 'SHADOWS': 8, 'CORNERS': 6, 'MIRRORS': 4, 'CIRCLE': 32}, 'simple': {'SEARCHES': 2, 'SHADOWS': 4, 'CORNERS': 3, 'MIRRORS': 1}}
for look, less in LESS.items():
    for s in ('shd_jt_toy', 'shd_jt_lens') if 'CIRCLE' in less else ('shd_jt_toy',):
        for end in ('vsh', 'fsh'):
            t = open(f"{G}/shaders/{s}/{s}.{end}", encoding='utf-8').read()
            for name, n in less.items():
                t = re.sub(rf"(#define {name} )\d+", rf"\g<1>{n}", t)
            os.makedirs(f"{G}/shaders/{s}_{look}", exist_ok=True)
            with open(f"{G}/shaders/{s}_{look}/{s}_{look}.{end}", 'w', encoding='utf-8', newline='\n') as f:
                f.write(('// Made by tools/gen_demo_yy.py from ' + s + ': change that one\n' if end == 'fsh' else '') + t)
LOOKS = ['shd_jt_show', 'shd_jt_toy', 'shd_jt_lens', 'shd_jt_toy_live', 'shd_jt_lens_live', 'shd_jt_toy_simple']
for s in LOOKS:
    write(os.path.join(G, 'shaders', s, s + '.yy'), shader_yy(s, 'Demo/Scripts'))
res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMJolt", "extensions/GMJolt/GMJolt.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMJolt_API", "GMJolt_Tools"] + SCRIPTS]
res += [("shd_jolt", "shaders/shd_jolt/shd_jolt.yy"), *[(s, f"shaders/{s}/{s}.yy") for s in LOOKS]]
res += [("obj_jt_dummy", "objects/obj_jt_dummy/obj_jt_dummy.yy"), ("obj_jt_app", "objects/obj_jt_app/obj_jt_app.yy"), ("rm_jt_demo", "rooms/rm_jt_demo/rm_jt_demo.yy")]
write(os.path.join(G, 'GMJolt.yyp'), project_yy('GMJolt', res, ['rm_jt_demo']))
print('ok', len(res), 'resources')
