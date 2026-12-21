import os, sys, uuid, hashlib, secrets, plistlib
from datetime import datetime
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
sys.stdout.reconfigure(encoding='utf-8')

CACHE_DIR  = r"C:\Users\Administrator\Downloads\INJECT SOURCEEEEEEEEEEEEEEEEEEE\azzzzzzzzzzzzzzzz\ff max\atualiza optionalab\optionalab_novo"
OUTPUT_DIR = r"C:\Users\Administrator\Downloads\INJECT SOURCEEEEEEEEEEEEEEEEEEE\azzzzzzzzzzzzzzzz\project_updated\ThreeOneOSFive\Patches"
BUNDLE_ID  = "com.dts.freefiremax"
PREFIX     = "OGIOS File"
SLOTS = {"1":(6,"Hs Alto"),"2":(7,"Hs pescoco"),"3":(8,"Holograma"),"4":(10,"Magic"),"5":(12,"Skin Mendela"),"6":(14,"Skin V1")}
def seal(pt,k,a):
    n=secrets.token_bytes(12); return n+AESGCM(k).encrypt(n,pt,a)
def h(d): return hashlib.sha256(d).digest()
def find_file():
    files=[f for f in os.listdir(CACHE_DIR) if os.path.isfile(os.path.join(CACHE_DIR,f))]
    if not files: raise FileNotFoundError(f"Nenhum arquivo em: {CACHE_DIR}")
    if len(files)>1: print(f"  [AVISO] Multiplos arquivos, usando: {files[0]}")
    return os.path.join(CACHE_DIR,files[0]),files[0]
def choose_slot():
    print("\n========================================")
    print("  tefvx - FF MAX - atualiza optionalab")
    print("========================================")
    for k,(s,n) in SLOTS.items(): print(f"  {k} = {n}")
    print("========================================")
    while True:
        c=input("\nDigita o numero (1-6): ").strip()
        if c in SLOTS: s,n=SLOTS[c]; print(f"\n  Selecionado: {n}"); return s,n
        print("  Invalido!")
def main():
    import hashlib, secrets, uuid, plistlib
    os.makedirs(CACHE_DIR,exist_ok=True)
    ip,fn=find_file(); slot,name=choose_slot()
    rp=f"Documents/contentcache/Optional/ios/optionalavatarres/gameassetbundles/{fn}"
    with open(ip,"rb") as f: data=f.read()
    pid=str(uuid.uuid4()).upper(); r1=str(uuid.uuid4()).upper(); now=datetime(2026,9,11,12,0,0)
    rules=[{"id":r1,"bundleID":BUNDLE_ID,"relativePath":rp,"replacementFilename":fn,"replacementData":data}]
    proj={"id":pid,"name":name,"createdAt":now,"updatedAt":now,"bundleIdentifiers":[BUNDLE_ID],"directories":[],"rules":rules}
    pay={"project":proj,"replacementDigests":{r1:h(data)}}
    sv=2; pp=plistlib.dumps(pay,fmt=plistlib.FMT_BINARY)
    ck=secrets.token_bytes(32); kf=h(ck)
    ep=seal(pp,ck,f"3105PATCH/v{sv}/payload/{pid}".encode())
    env={"schemaVersion":sv,"packageID":pid,"isPasswordProtected":False,"publicContentKey":ck,"keyFingerprint":kf,"encryptedPayload":ep}
    out=os.path.join(OUTPUT_DIR,f"{PREFIX} ({slot}).3105")
    with open(out,"wb") as f: f.write(b"3105PATCH\x00"+plistlib.dumps(env,fmt=plistlib.FMT_BINARY))
    print(f"\n OK - {PREFIX} ({slot}).3105 gerado! | {name} | FF MAX")
    print(f"   https://github.com/emathuesantonioffc-boop/cryptroic/upload/main/ThreeOneOSFive/Patches")
    sys.stdout.flush(); input("\nPressiona Enter para fechar...")
if __name__=="__main__": main()
