#!/usr/bin/env python3
"""Package public store materials only; APK and private signing files stay separate."""
from pathlib import Path
import argparse,struct,zipfile
parser=argparse.ArgumentParser();parser.add_argument('version');args=parser.parse_args()
root=Path(__file__).resolve().parents[1];version=args.version;docs=root/'docs/release';media=docs/('media'+(version[2:].replace('.','') if version.startswith('0.') else version.replace('.','')))
files=[docs/name for name in ['rustore-draft.md','privacy-policy.md','privacy-policy.html','signing-lineage.md',f'native-{version}.md',f'audit-{version}.json']]
files.append(sorted(docs.glob('rustore-requirements-*.md'))[-1])
files+=sorted(media.glob('*.png'))+[media/'README.md']
for p in files:
 if not p.is_file():raise SystemExit('Missing public material: '+str(p))
 if p.suffix=='.png':
  raw=p.read_bytes();assert raw[:8]==b'\x89PNG\r\n\x1a\n' and len(raw)<3*1024*1024
  size=struct.unpack('>II',raw[16:24]);assert size==((512,512) if p.name=='icon512.png' else (1280,720))
output=root/f'releases/Dustrivo-{version}-RuStore-draft.zip'
with zipfile.ZipFile(output,'w',zipfile.ZIP_DEFLATED) as z:
 for p in files:z.write(p,p.relative_to(docs))
 z.write(root/f'releases/NOTES-{version}.md',f'NOTES-{version}.md')
 z.writestr('README.txt',f'Dustrivo {version}: store draft for owner review. Nothing submitted to RuStore.\nAPK is separate: https://raw.githubusercontent.com/Rokiru/onetime-bot/main/releases/Dustrivo-{version}.apk\nPrivate signing keys/passwords are NOT in this ZIP. New 0.35 signer cannot update 0.33/0.34. Uninstalling older builds deletes local progress.\n00-launch is branding, not gameplay. See media README and native validation report. Real Android/Poco F5 testing remains.\n')
with zipfile.ZipFile(output) as z:
 assert z.testzip() is None
 assert not any(n.endswith(('.keystore','.jks')) or n.endswith('signing.properties') for n in z.namelist())
print('Public RuStore draft:',output.name,output.stat().st_size,'bytes')
