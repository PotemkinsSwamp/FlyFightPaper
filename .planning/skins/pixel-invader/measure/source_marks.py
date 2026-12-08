"""Number the approved art itself. Keep measurements on the matching detail pages."""
import structure as s
from structure import Image,ART,HERE,txt,dot,path,ink,grey
s.start(1240,'Numbered parts in the approved picture','The same numbers appear on the measured drawings. Matching parts on opposite sides share a number.')
s.page.paste(Image.open(ART),(4,171))
marks=[(1,869,358),(2,196,810),(3,246,770),(4,309,698),(5,392,627),
 (6,513,573),(7,620,482),(8,698,439),(9,822,345),(10,981,250),
 (11,548,246),(11,1169,434),(12,440,106),(12,1548,455),(13,665,295),(13,1044,411),
 (14,1108,276),(14,1024,211),(15,982,201),(15,1109,249),(16,1019,159),(16,1144,207),
 (17,1111,149),(17,1238,201)]
for i,x,y in marks:dot(x+4,y+171,i)
assert set(i for i,x,y in marks)==set(range(1,18))
txt(65,1160,'1   Body       2 to 9   Stepped nose and stripe       10   Deck square       11 to 13   Wings and tips       14 to 17   Fins and caps',26,ink,'lm')
txt(65,1202,'The proposed underside and rear details have separate numbers, 18 to 24. The effects and accessories in the picture are outside the skin.',23,grey,'lm')
s.save('numbered-art')
