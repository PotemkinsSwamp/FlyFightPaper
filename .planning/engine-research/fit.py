# What each thing costs, from halves.lua's rows: python fit.py a.csv [b.csv]. ms a frame explained by each count (ridge fit on standardised
# columns), at its average and in the slowest tenth of half seconds. Correlated counts share the blame: read it as a pointer, then bench.
import sys,csv,numpy as np
rows=[r for f in sys.argv[1:] for r in csv.DictReader(open(f)) if r.get('ms')]
y=np.array([float(r['ms']) for r in rows])
S=sorted({r['state'] for r in rows}); num=[k for k in rows[0] if k not in('ms','max','cpu','gpu','state')]
X=np.array([[float(r[k]) for k in num]+[1.*(r['state']==s) for s in S] for r in rows]); names=num+['state '+s for s in S]
keep=X.std(0)>0; X=X[:,keep]; names=[n for n,k in zip(names,keep) if k]
m,sd=X.mean(0),X.std(0); Z=(X-m)/sd; b=np.linalg.solve(Z.T@Z+8*np.eye(Z.shape[1]),Z.T@(y-y.mean()))
top=y>=np.quantile(y,.9); fit=Z@b+y.mean(); print(f'{len(y)} half seconds, mean {y.mean():.2f} median {np.median(y):.2f} slowest tenth {y[top].mean():.2f} ms, fit explains {1-((y-fit)**2).sum()/((y-y.mean())**2).sum():.0%}')
for i in np.argsort(-(Z[top].mean(0)*b)): print(f'{names[i]:16} in the slow tenth {Z[top,i].mean()*b[i]:+.2f} ms   (average {m[i]:.0f}, slow tenth {X[top,i].mean():.0f}; one more unit {b[i]/sd[i]*1000:+.2f} us)')
