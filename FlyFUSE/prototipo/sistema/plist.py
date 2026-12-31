# Info.plist de los paquetes flyfuse_ntfs.fs y flyfuse_ext.fs (GPL 2 o posterior): plist.py ntfs|ext version > Info.plist
import plistlib,sys
x,v=sys.argv[1:3]; SIN='sin' in sys.argv[3:]      # sin mke2fs ni e2fsck: solo se reconoce y se monta
BAS='EBD0A0A2-B9E5-4433-87C0-68B6B72699C7'; LIN='0FC63DAF-8483-4772-8E79-3D69D8477DE4'; MAX=1<<44
def s(o,h=None,w=False): m={'Leaf':True}; h and m.update({'Content Hint':h}); w and m.update({'Whole':True}); return {'FSMediaProperties':m,'FSProbeArguments':'-p','FSProbeExecutable':f'flyfuse_{x}.util','FSProbeOrder':o}
def p(n,mask,a,**k): return {'FSName':n,'FSFormatContentMask':mask,'FSFormatExecutable':f'newfs_flyfuse_{x}','FSFormatArguments':a,'FSFormatInteractive':False,'FSFormatMinimumSize':20<<20,'FSFormatMaximumSize':MAX,'FSMountExecutable':f'mount_flyfuse_{x}','FSMountArguments':'','FSVerificationExecutable':f'fsck_flyfuse_{x}','FSVerificationArguments':'-n','FSRepairExecutable':f'fsck_flyfuse_{x}','FSRepairArguments':'-y',**k}
# Por delante de los demás (Apple pone de 1000 a 4000; Paragon, 1): si el formato está desactivado, el sondeo dice que no y sigue el siguiente
if x=='ntfs': t={'Windows_NTFS':s(0,'Windows_NTFS'),BAS:s(0,BAS),'Partitionless':s(0,None,True)}; q={'FLYFUSE_NTFS':p('NTFS (FlyFUSE)','Windows_NTFS','')}
else: t={'GPT_Linux':s(0,LIN),'MBR_Linux':s(0,'Linux'),BAS:s(0,BAS),'Partitionless':s(0,None,True)}; q={f'FLYFUSE_EXT{n}':p(f'ext{n} (FlyFUSE)','Linux',f'-{n}',FSSubType=n) for n in (4,3,2)}
if SIN: q={n:{k:w for k,w in d.items() if not k.startswith(('FSFormat','FSVerif','FSRepair'))} for n,d in q.items()}
plistlib.dump({'CFBundleDevelopmentRegion':'es','CFBundleIdentifier':f'net.lamosquita.flyfuse.fs.{x}','CFBundleInfoDictionaryVersion':'6.0','CFBundleName':f'flyfuse_{x}','CFBundlePackageType':'fs  ','CFBundleSignature':'????','CFBundleShortVersionString':v,'CFBundleVersion':v,'FSMediaTypes':t,'FSPersonalities':q},sys.stdout.buffer)
