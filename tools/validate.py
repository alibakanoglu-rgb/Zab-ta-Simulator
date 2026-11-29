# Kullanım: python tools/validate.py data
import json,sys,os
os.chdir(sys.argv[1])
V={v['id']:v for v in json.load(open('venues.json'))}
import glob
for f in glob.glob('*/venues.json'):
    V.update({v['id']:v for v in json.load(open(f))})
M=json.load(open('missions.json'))['missions']; E=json.load(open('events.json')); P=json.load(open('phone.json'))
T=json.load(open('transit.json')); D=json.load(open('devriye.json'))
for f in glob.glob('*/transit.json'): T['lines']+=json.load(open(f))['lines']
for f in glob.glob('*/devriye.json'): D['spots']+=json.load(open(f))['spots']
msg_ids={m.get('id') for c in P['chats'].values() for m in c['msgs']}|{m.get('id') for m in P['civil']+P['karelik']}
err=[]
for m in M:
    for i,s in enumerate(m['steps']):
        t=s['type']
        if t in('goto','patrol','pazar') and s['id'] not in V: err.append((m['id'],i,'mekân yok',s['id']))
        if t=='event' and s['id'] not in E: err.append((m['id'],i,'olay yok',s['id']))
        if t=='msg' and s['id'] not in msg_ids: err.append((m['id'],i,'mesaj yok',s['id']))
        if t=='patrol' and s['id'] not in {x['id'] for x in D['spots']}: err.append((m['id'],i,'devriye noktası değil',s['id']))
        if t=='pazar' and 'pazar simülatörü' not in V[s['id']]['n'] and not V[s['id']]['n'].endswith('Pazarı'): err.append((m['id'],i,'pazar değil',s['id']))
        for l in s.get('lines',[]):
            for c in l.get('c',[]):
                if 'fx' not in c: err.append((m['id'],i,'fx eksik'))
for l in T['lines']:
    for s in l['stops']:
        if s not in V: err.append(('transit',l['n'],s))
for s in D['spots']:
    if s['id'] not in V: err.append(('devriye',s['id']))
for k,e in E.items():
    if k.startswith('v') and int(k[1:]) not in V: err.append(('event',k))
print('hatalar:',err if err else 'yok'); print('görev',len(M),'olay',len(E),'durak',sum(len(l['stops']) for l in T['lines']))
