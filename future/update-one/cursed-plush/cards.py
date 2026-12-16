"""Editable layer recipe for the local pass icon and prize sticker."""
from look import *
def print_cards():
    sticker=render(build(),-42,33,1100,870,cutout=True)
    icon=Image.new('RGBA',(512,512))
    icon.alpha_composite(sticker.resize((512,405),Image.Resampling.LANCZOS),(0,53))
    icon.save(here/'Icon.png')
    card=Image.new('RGBA',(1024,512),'#aae0f2')
    p=ImageDraw.Draw(card)
    for y,colour in [(338,'#6cb95a'),(420,'#bbd845')]:
        p.polygon([(x,y+55*math.cos(x*.009+y*.01)) for x in range(1025)]+[(1024,512),(0,512)],colour)
    card.alpha_composite(sticker.resize((637,504),Image.Resampling.LANCZOS),(193,4))
    card.resize((512,256),Image.Resampling.LANCZOS).save(here/'Card.png')
if __name__=='__main__':print_cards()
