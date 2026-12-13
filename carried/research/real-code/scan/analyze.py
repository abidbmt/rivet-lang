# Part of research/real-code (2026-12-13). Paths are where that scan put things: /tmp/dl/wally-index for a clone of
# UpliftGames/wally-index, /tmp/repos for one clone per line of repos.txt, /tmp/scan for the outputs.
# Run as: python3 analyze.py <folder of clones> <output.json> [--published]; the Discord second pass used /tmp/repos2 and discord-repos.txt.
# "other" counts the non-blank lines of each other language, so a repository written mostly in Rust or TypeScript shows.
# "tsfiles" and "tsfcounts" (added for npm, 2026-12-13) run the same patterns over TypeScript files that are not .d.ts,
# so a roblox-ts project's remotes, DataStores and steps show; the Luau counts are unchanged.
import os, re, subprocess, json, sys
root=sys.argv[1]
SKIP={'.git','node_modules','_Index','vendor','.pesde','roblox_packages','luau_packages','lune_packages','dist','out','build','include'}
# --published counts an npm tarball, whose code is the Luau roblox-ts wrote into out/ (or dist/, build/).
if '--published' in sys.argv: SKIP-={'dist','out','build'}
PAT={
 'strict':r'^--!strict', 'native':r'--!native|@native', 'types':r'^\s*(export\s+)?type\s+\w+', 'generic':r'\bfunction\s*\w*[.:]?\w*<\w|type\s+\w+<',
 'metatable':r'setmetatable', 'coroutine':r'coroutine\.', 'task':r'task\.(spawn|defer|delay|wait)', 'buffer':r'\bbuffer\.', 'bit32':r'bit32\.',
 'remotes':r'RemoteEvent|RemoteFunction|FireServer|FireClient|FireAllClients|OnServerEvent|OnClientEvent|UnreliableRemoteEvent',
 'datastore':r'DataStoreService|GetDataStore|UpdateAsync|SetAsync', 'step':r'Heartbeat|RenderStepped|PreSimulation|PostSimulation|Stepped|BindToRenderStep',
 'parallel':r'ConnectParallel|task\.synchronize|task\.desynchronize|SharedTable|\bActor\b', 'pcall':r'\b(x?pcall)\(', 'collection':r'CollectionService',
 'vector':r'\bvector\.|Vector3\.new|CFrame\.', 'instance':r'Instance\.new|FindFirstChild|WaitForChild', 'stringreq':r'require\("[@./]', 'oop':r':\w+\(',
 'players':r'Players|PlayerAdded', 'ui':r'ScreenGui|TextLabel|Frame\b|UDim2', 'physics':r'Raycast|AssemblyLinearVelocity|BodyVelocity|LinearVelocity|Humanoid',
}
CP={k:re.compile(v, re.M) for k,v in PAT.items()}
def git(d,*a):
    return subprocess.run(['git','-C',d,*a],capture_output=True,text=True).stdout.strip()
res={}
for d in sorted(os.listdir(root)):
    p=os.path.join(root,d)
    files=[];loc=0;tests=0;counts={k:0 for k in PAT};fcounts={k:0 for k in PAT}; tsloc=0; other={}; tsfiles=0; tstests=0; tsfcounts={k:0 for k in PAT}
    for dp,dn,fn in os.walk(p):
        dn[:]=[x for x in dn if x not in SKIP]
        for f in fn:
            fp=os.path.join(dp,f)
            ext=os.path.splitext(f)[1]
            if ext in ('.rs','.go','.ts','.tsx','.js','.py','.c','.cpp','.h','.hpp','.cs','.zig','.java','.kt'):
                try: other[ext]=other.get(ext,0)+sum(1 for l in open(fp,errors='replace') if l.strip())
                except: pass
            if f.endswith(('.ts','.tsx')) and not f.endswith('.d.ts'):
                try: ts=open(fp,errors='replace').read()
                except: ts=''
                n=sum(1 for l in ts.splitlines() if l.strip())
                tsloc+=n; tsfiles+=1
                if re.search(r'(spec|test|bench)',os.path.relpath(fp,p).lower()): tstests+=n
                for k,c in CP.items():
                    if c.search(ts): tsfcounts[k]+=1
            if not f.endswith(('.lua','.luau')): continue
            try: s=open(fp,errors='replace').read()
            except: continue
            n=sum(1 for l in s.splitlines() if l.strip() and not l.strip().startswith('--'))
            rel=os.path.relpath(fp,p).lower()
            if re.search(r'(spec|test|bench)',rel): tests+=n
            loc+=n; files.append(rel)
            for k,c in CP.items():
                m=len(c.findall(s)); counts[k]+=m; fcounts[k]+= (1 if m else 0)
    first=git(p,'log','--reverse','--format=%as','--max-parents=0'); 
    first=first.splitlines()[0] if first else ''
    last=git(p,'log','-1','--format=%as'); ncommits=git(p,'rev-list','--count','HEAD')
    authors=len(set(git(p,'log','--format=%ae').splitlines()))
    lic=''
    for f in os.listdir(p):
        if f.lower().startswith(('license','licence','copying')) and os.path.isfile(os.path.join(p,f)):
            t=open(os.path.join(p,f),errors='replace').read(3000)
            for name,rx in [('MIT','MIT License|Permission is hereby granted, free of charge'),('Apache-2.0','Apache License'),('MPL-2.0','Mozilla Public License'),('BSD','Redistribution and use in source'),('zlib','zlib License|not be misrepresented'),('ISC','ISC License|Permission to use, copy, modify, and/or distribute'),('GPL','GNU GENERAL'),('Unlicense','unlicense'),('CC','Creative Commons|Attribution')]:
                if re.search(rx,t,re.I): lic=name;break
            if not lic: lic='other:'+t[:60].replace('\n',' ')
            break
    res[d]=dict(files=len(files),loc=loc,testloc=tests,tsloc=tsloc,first=first,last=last,commits=ncommits,authors=authors,license=lic,other=other,counts=counts,fcounts=fcounts,tsfiles=tsfiles,tstestloc=tstests,tsfcounts=tsfcounts)
json.dump(res,open(sys.argv[2],'w'),indent=1)
for d,r in res.items():
    c=r['fcounts']
    print(f"{d[:34]:34} {r['license'][:12]:12} {r['first']} {r['last']} c{r['commits']:>5} a{r['authors']:>3} f{r['files']:>5} loc{r['loc']:>7} t{r['testloc']:>6} ts{r['tsloc']:>5} strict{c['strict']} native{c['native']} buf{c['buffer']} rem{c['remotes']} ds{c['datastore']} step{c['step']} par{c['parallel']} meta{c['metatable']} gen{c['generic']}")
