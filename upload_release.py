import os
import json
import requests
import getpass

TOKEN = os.environ.get("GITHUB_TOKEN") or getpass.getpass("🔑 Colle ton token GitHub (PAT) : ")
OWNER = "Yanis0alpha"
REPO = "SM-a03_BakaSU"
TAG = "V2.1.0"

headers = {
    "Authorization": f"Bearer {TOKEN.strip()}",
    "Accept": "application/vnd.github+json"
}

# 1. Obtenir les détails de la release
res = requests.get(f"https://api.github.com/repos/{OWNER}/{REPO}/releases/tags/{TAG}", headers=headers)
if res.status_code != 200:
    print(f"❌ Erreur récupération release ({res.status_code}): {res.text}")
    exit(1)

release = res.json()
release_id = release["id"]
upload_url = release["upload_url"].split("{")[0]
print(f"✅ Release V2.1.0 trouvée (ID: {release_id})")

# 2. Supprimer les anciens assets
target_files = ["BakaSU-A035F-V2.1.0.tar", "BakaSU-A035F-V2.1.0.img"]
for asset in release.get("assets", []):
    asset_name = asset.get("name")
    asset_id = asset.get("id")
    if asset_name in target_files:
        print(f"🗑️ Suppression de l'ancien asset : {asset_name}...")
        del_res = requests.delete(f"https://api.github.com/repos/{OWNER}/{REPO}/releases/assets/{asset_id}", headers=headers)
        if del_res.status_code == 204:
            print(f"   -> {asset_name} supprimé.")

# 3. Uploader les nouveaux fichiers (64M / 65M)
for fname in target_files:
    fpath = f"/content/build_output/{fname}"
    if not os.path.exists(fpath):
        print(f"⚠️ Fichier introuvable: {fpath}")
        continue
    size_mb = os.path.getsize(fpath) / (1024 * 1024)
    print(f"⬆️ Upload de {fname} ({size_mb:.1f} Mo)...")
    with open(fpath, "rb") as f:
        up_res = requests.post(
            f"{upload_url}?name={fname}",
            headers={**headers, "Content-Type": "application/octet-stream"},
            data=f
        )
    if up_res.status_code == 201:
        print(f"✅ {fname} uploadé avec succès !")
    else:
        print(f"❌ Échec upload {fname} ({up_res.status_code}): {up_res.text}")

# 4. Mettre à jour les SHA-256 dans la description
body = release.get("body", "")
old_hashes = """# BakaSU-A035F-V2.1.0.tar (Odin AP)
0C899CF0EC225B7438526F1909751D900F2559AD751D5996B2096F2B3518E556

# BakaSU-A035F-V2.1.0.img (Heimdall / Fastboot)
240E7BBC60D251BE20D8FB6320C75613AD031269C61C24935F945CE60A599507"""

new_hashes = """# BakaSU-A035F-V2.1.0.tar (Odin AP)
97c2dbe796981600585575f72bbce68c4da32ac6e79b86cd156c26d02127678e

# BakaSU-A035F-V2.1.0.img (Heimdall / Fastboot)
2402c9c008f957511c9f49a8c1686bb03066f1287f0047dcb066e6be615faf01"""

if old_hashes in body:
    updated_body = body.replace(old_hashes, new_hashes)
    patch_res = requests.patch(
        f"https://api.github.com/repos/{OWNER}/{REPO}/releases/{release_id}",
        headers=headers,
        json={"body": updated_body}
    )
    if patch_res.status_code == 200:
        print("✅ Description de la release mise à jour avec les nouveaux hashs !")

print("\n🎉 Tout est à jour sur GitHub !")
