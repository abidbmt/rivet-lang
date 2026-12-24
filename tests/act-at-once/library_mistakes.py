import subprocess, tempfile, os, shutil, sys, re
from concurrent.futures import ThreadPoolExecutor
T='/tmp/w'
lib=open('/home/user/rivet-lang/framework/act.rivet').read()
M=[
('never goes back','        if wrong {\n            self.must = false\n            self.go_back(tick)','        if self.must {\n            self.must = false\n            self.go_back(tick)'),
('own() not put back','            thing.own_part = copy_if(track.own)\n','            thing.own_part = thing.own_part ?? copy_if(track.own)\n'),
('presses not put back','            hold_again(thing.presses, track.held)\n            wind(thing.near, self.mine, tick)','            wind(thing.near, self.mine, tick)'),
('own() not compared','near and differs(memory.own, track.own, ROUNDED) == nil and','near and'),
('held not compared',' and differs(memory.held, track.held) == nil',''),
('steps not run again','            self.run_step(self.at.tick, true)','            self.mine.tick = self.at.tick'),
('events told again','told.loose = told.loose or not told.claimed and told.tick > tick - SAME_EVENT or told.tick > tick','told.loose = false'),
('server events never claimed','                told.claimed = true\n                return','                told.claimed = true'),
('view may go back','math.max(sample.view, viewer.view)','sample.view'),
('no cap on messages','if viewer.messages > 150 {','if viewer.messages > 1e9 {'),
('not finite let in','value == value and math.abs(value) < math.huge','true'),
('any tick taken','if heard.tick > now + RATE * 3 or heard.tick < now - RATE * 3 {','if false {'),
('length not checked','if at == size { heard } else { nil }','heard'),
('held told to all','held: if theirs { thing.track.held } else { [] }','held: thing.track.held'),
('own() told to all','let with_own = theirs and (settled or own)','let with_own = settled or own'),
('own() told to all who meet it','                let row = row_of(thing, theirs, true, theirs)','                let row = row_of(thing, theirs, true, true)'),
('reach ignored','if (there - at).Magnitude <= reach','if 0 <= reach'),
('hands kept held for ever','let REPEAT = 6','let REPEAT = 100000'),
('one hands a message','let AGAIN = 5','let AGAIN = 1'),
('gone things stay','        for id in packet.gone {','        for id in [0][1..0] {'),
('leave does nothing','        self.by_player.remove(player)\n','' ),
('newest makes things','if not makes or not row.near {','if not row.near {'),
('kept() not wound','            wind(thing.kept_part, self.clock, tick)\n\n            if own','            if own'),
('hands of one who left','            wear(thing.hands, thing.presses, self.layout, nil, at.tick)\n',''),
('age of a press ignored','math.min(sample.pressed[i], tick), tick)','tick, tick)'),
('clock never jumps','if math.abs(margin) > FAR {','if false {'),
('presses with nothing kept','                    press.count = self.last?.presses[i] ?? 0','                    let _ = i'),
('own place not again','if again and self.moving {','if false {'),
('small changes untold','let near = differs(thing.near, track.near) != nil','let near = differs(thing.near, track.near, 1e-6) != nil'),
('told too early lost','            } else if viewer.fresh {','            } else if false {'),
('no steady','if self.newest != nil and track.streak >= 4','if false and track.streak >= 4'),
('freeze: the last wins','} else if thaws > self.thaws {','} else {'),
('beat in a freeze','steps > 0 and not self.frozen() and','steps > 0 and'),
('careful does nothing','if self.rules.careful and not again {','if false {'),
('error in a step stops the rest','            spawn {\n                while next <= all.len() {\n                    next += 1\n                    self.step_one(all[next - 1])\n                }\n            }','            next += 1\n            self.step_one(all[next - 1])'),
('presses kept on add','                    press.heard = sample.presses[i]','                    press.heard = press.heard'),
('clock never slowed','by = if self.least > 4 { 4 - self.least } else { 0 }','by = 0'),
('server place now','if self.server and not mine { self.view }','if false { self.view }'),
]
only=[int(a) for a in sys.argv[1:]]
def run(job):
    i,(n,a,b),g,net=job
    d=tempfile.mkdtemp()
    shutil.copytree(f'{T}/{g}',d+'/g')
    for f in os.listdir(d+'/g'):
        p=d+'/g/'+f; s=open(p).read().replace('use rivet.act.','use act.'); open(p,'w').write(s)
    l=lib.replace(a,b,1)
    if n=='own() told to all who meet it':
        l=l.replace('                if theirs {\n                    viewer.own.push(thing.track.own!)\n                }\n            } else if known','                viewer.own.push(thing.track.own!)\n            } else if known')
    os.path.lexists(d+'/g/act.rivet') and os.remove(d+'/g/act.rivet'); open(d+'/g/act.rivet','w').write(l)
    try:
        o=subprocess.run(['rivet','test',d+'/g']+net,capture_output=True,text=True,timeout=120)
        t=o.stdout+o.stderr
    except subprocess.TimeoutExpired: t='FAIL  timeout. tests:'
    shutil.rmtree(d)
    if not re.search(r'\d+ tests?:', t): return i,g,net,['BROKEN '+t[:300].replace(chr(10),' ')]
    return i,g,net,[x[6:].split('.')[0].strip()[:22] for x in t.splitlines() if x.startswith('FAIL')]
def one(i):
    m=M[i]; out=[]
    for g,net in (('edges',[]),('dash',[]),('fight',['--ping','150','--loss','2'])):
        _,_,_,bad=run((i,m,g,net))
        if bad:
            out.append(g+('*' if net else '')+': '+','.join(bad)); break
    print(('caught ' if out else 'MISSED ')+m[0]+' '+' '.join(out),flush=True)
ids=only or range(len(M))
for i in ids:
    if M[i][1] not in lib: sys.exit('no longer there: '+M[i][0])
with ThreadPoolExecutor(3) as p: list(p.map(one,ids))
