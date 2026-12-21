# 🛠️ SM-a03_BakaSU — Branche de Développement (`dev`)

> [!WARNING]
> **Branche instable / Expérimentale**  
> Cette branche contient les derniers commits de travail, rétroportages et expérimentations pour le **Samsung Galaxy A03 (`SM-A035F`)**.  
> **Ne flashez pas un build issu de cette branche sur votre appareil principal sans sauvegarde complète.**  
> Pour la version stable validée, rendez-vous sur la branche [**`main`**](../../tree/main).

---

## 📌 Chantiers & Roadmap en cours (`dev`)

- [x] **Intégration BakaSU v2.1.2** & Inline Hooks 4.19
- [x] **SuSFS v2.4.0 complet** (avec patchs `susfs_get_data_path` et `jadard_debug.c`)
- [x] **Overclocking T616** (CPU A75 @ 1.95 GHz, GPU Mali-G57 @ 850 MHz)
- [x] **Rétroportage EROFS Linux 5.15** + LZ4/LZ4HC + MicroLZO
- [x] **ZRAM ZSTD** + TCP BBR + SELinux per-domain
- [ ] **[WIP] Rétroportage eBPF Linux 5.15** :
  - [ ] Atomics 5.12 / 5.18 & JIT aarch64 pour compatibilité Android 15 / QPR2 (`bpfloader`, `netd`)
- [ ] **[WIP] Spoofing conditionnel `uname`** :
  - [ ] Interception de `sys_newuname` ciblant uniquement `bpfloader` et `netd` (renvoi `5.15.136`)
- [ ] **[WIP] Patch `sec_battery` / Health HAL** :
  - [ ] Exposition sysfs de `voltage_max` et `current_max` pour les ROMs AOSP / LineageOS

---
