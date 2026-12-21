import os, sys, uuid, hashlib, secrets, plistlib
from datetime import datetime
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
sys.stdout.reconfigure(encoding='utf-8')

CACHE_DIR  = r"C:\Users\Administrator\Downloads\azzzzzzzzzzzzzzzz\ff max\atualiza cache\cache_novo"
OUTPUT_DIR = r"C:\Users\Administrator\Downloads\azzzzzzzzzzzzzzzz\project_updated\ThreeOneOSFive\Patches"
BUNDLE_ID  = "com.dts.freefiremax"
PREFIX     = "OGIOS File"
PASSWORD   = "xTop1-External-Internal-Patch-Key-2026"
SLOTS = {"1":(6,"Hs Alto"),"2":(7,"Hs pescoco"),"3":(8,"Holograma"),"4":(10,"Magic"),"5":(12,"Skin Mendela"),"6":(14,"Skin V1")}
def derive_key(p,s,i): return hashlib.pbkdf2_hmac("sha256",p.encode(),s,i,dklen=32)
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
    print("  tefvx - FF MAX - atualiza cache")
    print("========================================")
    for k,(s,n) in SLOTS.items(): print(f"  {k} = {n}")
    print("========================================")
    while True:
        c=input("\nDigita o numero (1-6): ").strip()
        if c in SLOTS: s,n=SLOTS[c]; print(f"\n  Selecionado: {n}"); return s,n
        print("  Invalido!")
def main():
    os.makedirs(CACHE_DIR,exist_ok=True)
    ip,fn=find_file(); slot,name=choose_slot()
    rp=f"Documents/contentcache/Compulsory/ios/gameassetbundles/{fn}"
    with open(ip,"rb") as f: data=f.read()
    pid=str(uuid.uuid4()).upper(); r1=str(uuid.uuid4()).upper(); now=datetime(2026,9,11,12,0,0)
    rules=[{"id":r1,"bundleID":BUNDLE_ID,"relativePath":rp,"replacementFilename":fn,"replacementData":data}]
    proj={"id":pid,"name":name,"createdAt":now,"updatedAt":now,"bundleIdentifiers":[BUNDLE_ID],"directories":[],"rules":rules}
    pay={"project":proj,"replacementDigests":{r1:h(data)}}
    # Sem senha — usa publicContentKey
    sv=2; pp=plistlib.dumps(pay,fmt=plistlib.FMT_BINARY)
    ck=secrets.token_bytes(32); kf=h(ck)
    key_aad=f"3105PATCH/v{sv}/key/{pid}".encode()
    payload_aad=f"3105PATCH/v{sv}/payload/{pid}".encode()
    ep=seal(pp,ck,payload_aad)
    env={"schemaVersion":sv,"keyAADVersion":None,"packageID":pid,"isPasswordProtected":False,"kdfSalt":None,"kdfIterations":None,"wrappedContentKey":None,"publicContentKey":ck,"keyFingerprint":kf,"encryptedPayload":ep}
    # Remove chaves None
    env={k:v for k,v in env.items() if v is not None}
    out=os.path.join(OUTPUT_DIR,f"{PREFIX} ({slot}).3105")
    with open(out,"wb") as f: f.write(b"3105PATCH\x00"+plistlib.dumps(env,fmt=plistlib.FMT_BINARY))
    print(f"\n OK - {PREFIX} ({slot}).3105 gerado!")
    print(f"   Tamanho : {os.path.getsize(out):,} bytes")
    print(f"   Botao   : {name} | FF MAX")
    print(f"\n Sobe no GitHub:")
    print(f"   https://github.com/emathuesantonioffc-boop/cryptroic/upload/main/ThreeOneOSFive/Patches")
    sys.stdout.flush(); input("\nPressiona Enter para fechar...")
if __name__=="__main__": main()
