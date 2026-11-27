"""Copies the CIA / CDC player models (and their arms) with their materials and images out of an OAT dump of
zm_nuked.ff into the mod source's chars folder, and writes the zone lines for them (chars.zone.txt)."""
import json, struct, glob, os, shutil, sys

dump, dst = sys.argv[1], sys.argv[2]
os.chdir(dump)
models = ['c_zom_player_cia_fb', 'c_zom_player_cdc_fb', 'c_zom_suit_viewhands', 'c_zom_hazmat_viewhands_light']
mats = set()
files = []
for m in models:
    files.append('xmodel/%s.json' % m)
    for f in sorted(glob.glob('model_export/%s_lod*.glb' % m)):
        files.append(f.replace(os.sep, '/'))
        b = open(f, 'rb').read()
        n = struct.unpack('<I', b[12:16])[0]
        j = json.loads(b[20:20 + n])
        mats.update(x['name'] for x in j.get('materials', []))
imgs, refimgs, techs = set(), set(), set()
for mt in sorted(mats):
    files.append('materials/%s.json' % mt)
    d = json.load(open('materials/%s.json' % mt))
    techs.add(d['techniqueSet'])
    for t in d.get('textures', []):
        i = t['image']
        (imgs if os.path.exists('images/%s.iwi' % i) else refimgs).add(i)
for i in sorted(imgs):
    files.append('images/%s.iwi' % i)
if os.path.exists(dst):
    shutil.rmtree(dst)
for f in files:
    os.makedirs(os.path.join(dst, os.path.dirname(f)), exist_ok=True)
    shutil.copy(f, os.path.join(dst, f))
# Mob has no mc_lit_sm_b0c0s0_q94f27qw: the visor uses the variant every map has (its blending is the
# material's own state bits either way).
p = os.path.join(dst, 'materials/mc/mtl_c_zom_player_cdc_visor.json')
open(p, 'w').write(open(p).read().replace('mc_lit_sm_b0c0s0_q94f27qw', 'mc_lit_sm_b0c0s0_805w75j2'))
techs.discard('mc_lit_sm_b0c0s0_q94f27qw')
techs.add('mc_lit_sm_b0c0s0_805w75j2')
lines = ['', "// CIA and CDC (the suit and the hazmat suit, and their arms) for every map: Graphics > Character",
         "// (BFR_church.gsc ch_char_*, v1.17). Out of zm_nuked.ff (chars folder). The shader sets are the maps'",
         "// own (each map has them), so they're only named."]
lines += ['techniqueset,,%s' % t for t in sorted(techs)]
lines += ['image,,%s' % i for i in sorted(refimgs)]
lines += ['image,%s' % i for i in sorted(imgs)]
lines += ['material,%s' % m for m in sorted(mats)]
lines += ['xmodel,%s' % m for m in models]
open(os.path.join(dst, 'chars.zone.txt'), 'w').write('\n'.join(lines) + '\n')
print(len(files), 'files; referenced images', sorted(refimgs), '; techsets', sorted(techs))
