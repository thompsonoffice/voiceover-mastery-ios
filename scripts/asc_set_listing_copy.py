import sys; sys.path.insert(0,'app-store-copy')
from state import *
import common as c
for p in ('IOS','MAC_OS','TV_OS','VISION_OS'):
    s,d=req('GET',f'/v1/appStoreVersions/{V[p]}/appStoreVersionLocalizations')
    lid=d['data'][0]['id']
    attrs={'description':c.description(p),'promotionalText':c.PROMO,
           'keywords':'screen reader,blind,low vision,accessibility,gestures,rotor,braille,tutorial,learn,training,guide',
           'supportUrl':'https://github.com/thompsonoffice/voiceover-mastery-ios/issues',
           'marketingUrl':'https://thompsonoffice.github.io/voiceover-mastery-ios/about/'}
    if p=='IOS': attrs['whatsNew']=c.WHATS_NEW_IOS
    if p=='MAC_OS': attrs['whatsNew']=c.WHATS_NEW_MAC
    s,d=req('PATCH',f'/v1/appStoreVersionLocalizations/{lid}',{'data':{'type':'appStoreVersionLocalizations','id':lid,'attributes':attrs}})
    print(p,s,errs(d))
