"""Readable offline index compiled from the vault planning pages."""
from pathlib import Path
import html
import re
from shutil import copyfile

def build_index(here, out):
    sections={"ACHIEVEMENTS.md":"titles","INTEGRATION.md":"integration","PRESTIGE-PLAN.md":"ladder","HANGAR-PLAN.md":"hangar","COSMETICS.md":"skins","README.md":"rebuild"}
    def inline(s):
        s=html.escape(s)
        s=re.sub(r'\*\*(.+?)\*\*',r'<strong>\1</strong>',s)
        s=re.sub(r'`([^`]+)`',r'<code>\1</code>',s)
        def link(m):
            label,href=m.groups()
            if href in sections:href='#'+sections[href]
            elif href=='TOYBOX-PROPOSAL.md':href='../FlyFightPaper/future/update-one/'+href
            elif href.startswith('board/'):href=Path(href).name
            elif href.startswith('../../'):href='../FlyFightPaper/'+href[6:]
            return f'<a href="{href}">{label}</a>'
        return re.sub(r'\[([^\]]+)\]\(([^)]+)\)',link,s)

    def read(name):
        body=[]
        lines=(here/name).read_text(encoding='utf8').splitlines()
        active=''
        for line in lines:
            if line.startswith('# '):continue
            kind='table' if line.startswith('|') else 'ul' if line.startswith('- ') else 'ol' if re.match(r'^\d+\. ',line) else ''
            if active and active!=kind:
                body.append('</'+active+('>' if active!='table' else '></div>'))
                active=''
            if not line.strip():continue
            first=not active
            if kind and first:
                body.append('<div class="scroll"><table>' if kind=='table' else '<'+kind+'>')
                active=kind
            if kind=='table':
                if re.match(r'^\|[-: ]+\|',line):continue
                cell='th' if first else 'td'
                body.append('<tr>'+''.join(f'<{cell}>{inline(s.strip())}</{cell}>' for s in line.strip('|').split('|'))+'</tr>')
            elif kind:
                body.append('<li>'+inline(line.split(' ',1)[1])+'</li>')
            elif line.startswith('## '):body.append('<h3>'+inline(line[3:])+'</h3>')
            elif line.startswith('### '):body.append('<h4>'+inline(line[4:])+'</h4>')
            else:body.append('<p>'+inline(line)+'</p>')
        if active:body.append('</'+active+('>' if active!='table' else '></div>'))
        return ''.join(body)

    def image(name,desc):
        path=here/'board'/(name+'.png')
        if not path.exists(): return ''
        copyfile(path,out/path.name)
        return f'<a class="shot" href="{path.name}"><img alt="{desc}" src="{path.name}"></a>'
    page="""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>First Fold | Prestige vault</title>
<style>
*{box-sizing:border-box}body{background:#f7f4ea;color:#192e3b;font:17px/1.55 "Segoe UI",sans-serif;margin:0}
main{max-width:1180px;margin:auto;padding:44px 5% 88px}header{font-size:14px;font-weight:750;color:#13604f;letter-spacing:.12em}
h1,h2,h3{line-height:1.15;font-family:Georgia,serif}h1{font-size:clamp(36px,5vw,60px);margin:15px 0}
h2{font-size:37px;margin:36px 0 15px}h3{font-size:26px;margin:32px 0 12px}h4{font-size:21px}p,li{max-width:85ch}li{margin:8px 0}a{color:#086056}
nav{display:flex;gap:13px 24px;flex-wrap:wrap;margin:20px 0;font-weight:650}.shot{display:block}
img{width:100%;display:block;border-radius:7px}.pair{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin:14px 0}
.scroll{overflow:auto;background:white;box-shadow:3px 4px 0 #dfdbcb}table{width:100%;border-collapse:collapse}th,td{padding:12px 15px;border-bottom:1px solid #dfdbcb;vertical-align:top;text-align:left}th{color:white;background:#154e4d}
#ladder tr:nth-child(6),#ladder tr:nth-child(11){background:#ffedaa}section{border-top:2px solid #a4b7aa;margin-top:43px}
details{padding:13px;background:#fffdf6}summary{color:#085848;cursor:pointer;font-weight:650}
#skins ul{list-style:none;padding:0;display:grid;grid-template-columns:repeat(auto-fit,minmax(195px,1fr));gap:16px}#skins li{margin:0}
#skins img{aspect-ratio:1.5;object-fit:contain;background:#efe9dc;margin-bottom:6px}code{overflow-wrap:anywhere}
@media(max-width:640px){.pair{grid-template-columns:1fr}body{font-size:16px}td,th{padding:9px}}
</style><main><header>FIRST FOLD &nbsp; / &nbsp; UPDATE 1 &nbsp; / &nbsp; PRIVATE VAULT</header>
<h1>Update 1 FlightTest</h1><p>Open <a href="../../science-lab/FlightTest/UpdateOne-FlightTest.rbxlx">the combined Studio preview</a> and press Play. Choose My profile to try Achievements, Rank badges or Prestige. Choose Play on the menu to fly in Room 14. The combined test uses one temporary pilot.</p>
<nav><a href="#integration">Integration checklist</a><a href="#titles">Pilot titles</a><a href="#ladder">Ten rewards</a><a href="#frames">Badge frames</a><a href="#hangar">Saved planes</a><a href="#skins">Sixteen skin ideas</a><a href="RewardPlan.html">Pace and rewards</a><a href="#rebuild">Rebuild</a></nav>"""
    page+=image('PrestigeBoard','Ten Prestige ranks on the school board')
    page+='<div class="pair">'+image('EarnedFive','Halfway celebration')+image('EarnedTen','Final reset')+'</div>'
    page+='<div class="pair">'+image('Prize5','Try a preview from a reward card')+image('ExamplesMax','Example payouts')+'</div>'
    page+='<div class="pair">'+image('Room14','Room 14 in flight')+image('SecretRank','Prestige 10')+'</div>'
    page+='<section id="ladder"><h2>The ten steps</h2>'+read('PRESTIGE-PLAN.md')+'</section>'
    page+='<section id="frames"><h2>Ten rank badges</h2>'+image('BadgeShelf','Choose a badge in FlightTest')
    page+='<details><summary>Previous prototype before the raised badges</summary>'+image('FeedSize','Early badge shapes')+image('PhoneBoard','Earlier phone layout')+'</details>'
    page+=image('PrestigeReview','Reset review')+'</section>'
    page+='<section id="titles"><h2>Pilot achievements</h2>'+image('PilotAwards','First Flight title earned')+image('CareerSkins','Career goals for three matching skin sets')+read('ACHIEVEMENTS.md')+'</section>'
    page+='<section id="hangar"><h2>Saved plane capacity</h2>'+read('HANGAR-PLAN.md')+'</section>'
    skins=read('COSMETICS.md')
    def link(m):
        path,caption=m.groups()
        return f'<li><a href="{path}"><img loading="lazy" src="{path}" alt="{caption}">{caption}</a></li>'
    skins=re.sub(r'<li><a href="([^"]+\.png)">([^<]+)</a></li>',link,skins)
    assert skins.count('loading="lazy"')==16
    page+='<section id="skins"><h2>Cosmetics to revisit</h2>'+skins+'</section>'
    page+='<section id="integration"><h2>Integration checklist</h2>'+read('INTEGRATION.md')+'</section>'
    page+='<section id="rebuild"><h2>Rebuild and integration</h2>'+read('README.md')+'</section></main></html>'
    (out/'StartHere.html').write_text(page,encoding='utf8')
