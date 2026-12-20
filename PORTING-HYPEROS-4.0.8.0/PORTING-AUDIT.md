# Porting audit: HyperOS 4.0.8.0 on POCO F5 (marble)

Audit date: 2026-12-20

## Scope and evidence

Target is the user's HyperOS 4.0.8.0 port for `marble`. The user reports that its vendor blobs come from HyperOS 3.0.2.0. The reference project is [AMD178B/Marble-6.6-Porting](https://github.com/AMD178B/Marble-6.6-Porting), inspected at upstream `main` commit `7f06041f67dc8d23db1354712053d5e652581a76` (tree `0603950211054830200cac87a494653a3e06e4a9`).

This is a kernel/platform-artifact integration effort, not a HyperOS ROM source rebuild. The target ROM source tree is not available. Do not infer the contents of the 4.0.8.0 port from the upstream project's historical reference files.

## What the AMD178B project actually builds

The current upstream project builds Linux `6.6.165-4k-marble-r1` in two separate variants:

- Rootless: no KernelSU, intended for ROM integration.
- Nova: SukiSU Nova builtin-new + SUSFS + KernelPatch.

Its workflow does **not** create a flashable ZIP or complete ROM. It produces:
- `Image` for the target boot image's kernel payload;
- `early.tar.zst`: 86 early modules intended for `vendor_boot`;
- `modules.tar.zst`: 441 modules intended for `vendor_dlkm`;
- `dtbo.img`, which is a pinned signed image verified by the project's script;
- `.config`, `System.map`, `Module.symvers`, certificate and module verification manifests.

All these inputs must come from the same workflow run and the same variant. Rootless and Nova module archives are not interchangeable. The project creates separate signing keys per variant/run, so signatures must be checked against the matching Image certificate.

## Reproducible build chain read from upstream

1. Fetch kernel and vendor-module source at the exact revisions in `config/upstream-lock.json`.
2. Apply the pinned Linux 6.6.165 stable increment and verify the resulting Git tree.
3. Apply device, UFS/ICE, seccomp, ThinLTO, fingerprint, Millet, Minet and other Marble patches in the exact order in `ci/marble-sources.sh`.
4. For Nova only, fetch the separately pinned SukiSU Nova `builtin-new` revision, apply its maintenance patch and the pinned SUSFS patch. Rootless must remain free of KernelSU/SUSFS/KPM symbols.
5. Merge the variant base config and `marble66-thin.fragment`; Nova additionally merges `nova-full.fragment`. Run `olddefconfig` and validate the resulting config.
6. Build Image and in-tree modules; validate kernel release/banner, fingerprint symbols, config and Image certificate.
7. Build 28 external driver groups in the declared dependency order, using the generated `Module.symvers` files.
8. Strip/sign modules with the build's key and verify CMS signatures, module names, `vermagic`, WALT/display symbols and expected module count.
9. Verify the signed DTBO and its AVB descriptor. The current upstream workflow pins one DTBO image; that is not proof that it matches the HyperOS 4.0.8.0 port.

## Critical compatibility gap for this target

The upstream historical vendor-input documentation names a different baseline: Marble China OS3.0.5.0.VMRCNXM / Android 15. The user's target port is reported to use vendor blobs from OS3.0.2.0. These must not be treated as identical.

The reference project also documents 18 vendor/user-space inputs. Some are expected to be extracted from an exact provider ROM; some are locally rebuilt compatibility shims; some are historical patched binaries or still require a compatible build/author-provided input. Its own documentation says touch, automatic brightness, wallet/NFC and camera need compatible userspace inputs and renewed acceptance testing. Therefore, importing those binaries or assuming the reference vendor recipe fits 3.0.2.0 is not justified.

## What must be compared against the actual 4.0.8.0 port

Required read-only target inputs:
- exact ROM build fingerprint / full build identifier and Android version;
- `boot.img`, `vendor_boot.img`, `dtbo.img`, `vendor_dlkm.img` (or equivalent read-only partition dumps from the running target);
- the exact OS3.0.2.0 vendor package/build identifier and, if possible, matching partition images;
- current target kernel `uname -a`, `/proc/version`, `/proc/modules`, and module load/dependency configuration.

Comparison gates:
- kernel release, GKI/KMI expectations, page size and boot image format;
- module `vermagic`, MODVERSIONS CRCs, exported/imported symbols, signatures and dependency graph;
- module placement and early-load ordering across `vendor_boot` and `vendor_dlkm`;
- DTBO table, overlays, board/panel nodes, AVB descriptors and the target ROM's selected overlay;
- vendor HAL / userspace ABI, init scripts, ueventd rules, SELinux contexts and module load lists;
- partition sizes, filesystem layout, AVB chain and rollback/recovery path.

No module, DTBO, vendor binary or boot image is approved for the target until these checks are made against the actual port.

## Important version distinction

The user's previously reported running kernel string `6.6.144-android15-8-g6364dcff9196-4k` is not the same release string as the current AMD178B `6.6.165-4k-marble-r1`. That does not by itself prove incompatibility, but it means the artifacts cannot be assumed ABI-compatible. CRC/vermagic and the actual target partition contents must decide.

## Current decision

Do not blindly transplant the complete AMD178B `Image`, module set or DTBO into the port. First reproduce the reference build unchanged and establish the target partition/ABI baseline. Then make the smallest compatibility changes required by measured differences. Keep the existing source and tuning untouched until the baseline and target ABI are understood.

## Upstream documents inspected

- `README.md`
- `docs/BUILD.zh.md`
- `docs/REPRODUCE.zh.md`
- `docs/FIX-HISTORY.zh.md`
- `docs/VENDOR-INPUTS.zh.md`
- `docs/USERSPACE-COMPAT.zh.md`
- `ci/marble-sources.sh`, `ci/marble-build.py`, `ci/marble-verify.py`, `ci/dtbo.py`
- `config/upstream-lock.json`, `config/nova-lock.json`, `config/module-layout-reference.json`, `config/platform-build-plan.json`, `config/vendor-binary-inputs.json`
- `verification/platform-source-diff.json`, `verification/marble-runtime.json`, `verification/kernel-cold-build.json`
