# Build on Linux Mint XFCE (and what to do with only 54 GB free)

You said: Linux Mint XFCE, no extra machine, need this badly. Here is the honest, practical path.

## Reality check
- A full Android 14 GSI build needs **~250-400 GB free** (source + out + ccache). 200 GB is tight; **54 GB is not enough**.
- Your OS (Linux Mint 22.x, Ubuntu 24.04 base) is **fine** for building - the scripts use `apt` and work on Mint.

## Option A (recommended, no big disk needed): Build via GitHub Actions (free)
This uses GitHub's cloud runners (they have the disk/CPU). You get the built `system.img.xz` as an artifact.

1. Create a GitHub account (if you don't have one) and create a new **empty** repo.
2. Copy this whole project into that repo (including `.github/workflows/build-gsi.yml`) and push:
   ```bash
   cd "/home/dell/Documents/Default Project"
   git init
   git add .
   git commit -m "evox a14 a64 vanilla gsi build"
   git branch -M main
   git remote add origin https://github.com/<YOU>/<REPO>.git
   git push -u origin main
   ```
3. On GitHub: open the repo -> **Actions** -> "Build EvoX A14 a64 GSI" -> **Run workflow**.
   - keep defaults: `arch=a64`, `partition=ab`, `variant=vanilla`
4. Wait for the build to finish (can take 2-4+ hours). Download the artifact `evox-a14-a64-ab-vanilla` -> contains `system.img.xz`.

**Notes:**
- Free runners can be tight on disk/time for Android builds. The workflow includes a "maximize build space" step to help. If it fails due to space/time, use Option B.
- This produces the *stock* EvoX A14 a64 vanilla GSI. The workflow also applies the overlays in this project (animation/AOD/split-shade). Confirm the overlays applied in the "Apply patches and customizations" log.

## Option B: Local build using external storage (needs a big USB disk)
If you have an external HDD/SSD (>= 300 GB free, formatted ext4 recommended):

```bash
# mount your disk (example)
sudo mkdir -p /mnt/bigdisk
sudo mount /dev/sdX1 /mnt/bigdisk
sudo chown -R $USER:$USER /mnt/bigdisk

cd "/home/dell/Documents/Default Project"
./scripts/setup.sh
WORKDIR=/mnt/bigdisk/src ./scripts/init-sync.sh
WORKDIR=/mnt/bigdisk/src ./scripts/apply-customizations.sh
WORKDIR=/mnt/bigdisk/src ./scripts/build.sh a64 vanilla ab
```

## Option C: Use an already-built EvoX A14 GSI (fastest, no build)
If you mainly need "EvoX + Pixel-like + vanilla + Android 14" now, you can flash a prebuilt EvoX 9.x A14 GSI and then apply the look/feel:
- Prebuilt EvoX A14 GSIs (arm64 examples): https://github.com/mytja/treble_evo/releases (A14 builds labeled 9.x) and https://github.com/KoysX/treble_build_evo/releases.
- **But you asked for arm32-binder64 (a64) + vanilla.** Prebuilt a64 vanilla EvoX A14 images are rare; most are arm64. If your device supports arm64, an arm64 vanilla GSI is fine (not "lighter" in the a64 sense, but works). If your device is truly arm32-binder64 only, you need the a64 build (Option A/B).

### Making an existing GSI feel like you asked (no rebuild)
- **Pixel-like UI/AOD:** EvoX already includes Pixel UI features; enable AOD/Pixel style in Settings.
- **HyperOS-like animations:** set Window/Transition/Animator scales to ~0.85x (Settings > Developer options) and use EvoX animation settings - approximate feel.
- **Control center (one side controls, other notifications):** on A14 this is the split shade (landscape) by default; some EvoX builds expose a QS split/notification shade toggle. A true phone-portrait HyperOS control center needs a SystemUI mod (not safely doable without rebuilding/patching).

## Which should you pick?
- No big disk, need the exact a64 vanilla image -> **Option A (GitHub Actions)**.
- Have a 300+ GB external disk -> **Option B (local)**.
- Device is arm64 and you want it now -> **Option C** (flash a prebuilt arm64 vanilla EvoX A14 GSI).

## Device partition note
- Most devices are **A/B** -> use `ab` (default) image like `*a64*bvN*`.
- A-only devices -> use `a` / `*a64*avN*`.
- Check on device: `getprop ro.build.ab_update` (true = A/B).
