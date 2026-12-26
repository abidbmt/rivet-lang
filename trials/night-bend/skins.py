"""skins.py: the pictures as SurfaceAppearances in one folder, by their ids in assets.lock."""
import re, os
D = os.path.dirname(os.path.abspath(__file__)); L = open(D+'/assets.lock').read() if os.path.exists(D+'/assets.lock') else ''; ID = dict(re.findall(r'file = "art/([\w-]+)\.png"\nhash = "\w+"\nid = (\d+)', L))
S = [('Body', 'body', None, 'body-rough', 'body-metal', 'body-glow', 3), ('Road', 'road', 'road-normal', 'road-rough', 'metal', None, 0), ('People', 'people', None, None, None, 'white', .75), ('Signs', 'signs', None, None, None, 'white', .8)]
o = ['<roblox version="4">\n<Item class="Folder" referent="R0"><Properties><string name="Name">Skins</string></Properties>']
for i, (n, c, m, r, t, e, k) in enumerate(S):
    maps = ''.join(f'<Content name="{a}Content"><uri>rbxassetid://{ID.get(b, 0)}</uri></Content>' for a, b in (('ColorMap', c), ('NormalMap', m), ('RoughnessMap', r), ('MetalnessMap', t), ('EmissiveMask', e)) if b)
    o.append(f'<Item class="SurfaceAppearance" referent="R{i+1}"><Properties><string name="Name">{n}</string><token name="AlphaMode">0</token>{maps}<float name="EmissiveStrength">{k}</float></Properties></Item>')
os.makedirs(D+'/place/ReplicatedStorage', exist_ok=True); open(D+'/place/ReplicatedStorage/Skins.rbxmx', 'w').write('\n'.join(o)+'\n</Item>\n</roblox>\n')
