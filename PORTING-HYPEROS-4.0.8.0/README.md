# HyperOS 4.0.8.0 port — POCO F5 (marble)

This branch starts the kernel-side work for the HyperOS 4.0.8.0 port on POCO F5 / Redmi Note 12 Turbo (`marble`).

## Known baseline

- Device: `marble` (SM7475).
- Target ROM: HyperOS 4.0.8.0 port for `marble`.
- Existing vendor blob baseline reported for this port: HyperOS 3.0.2.0.
- Kernel reference: [AMD178B/Marble-6.6-Porting](https://github.com/AMD178B/Marble-6.6-Porting).
- Reference kernel line: Linux 6.6.165-4k-marble-r1.
- Kernel reference provides Rootless and SukiSU Nova build variants, device patches, external driver build plan, DTBO verification tooling, and module verification tooling.

## Important scope

The HyperOS 4.0.8.0 ROM source tree is not available. This project therefore does **not** attempt to rebuild the ROM. It focuses on reproducing and validating the kernel artifacts required by the port.

The 3.0.2.0 vendor blobs are treated as the known baseline, not silently replaced. No vendor binary, DTBO, module, or boot image is considered compatible merely because the reference kernel booted on an earlier build. Any change must be backed by the port maintainer's tested configuration or by artifact-level comparison.

## Initial workflow

1. Reproduce the upstream AMD178B build at a pinned commit before changing kernel code.
2. Keep the Rootless and Nova variants separate; never mix Image, early modules, and regular modules from different workflow runs.
3. Record the exact target port build fingerprint and the source of each supplied image/blob.
4. Compare the available target boot/vendor_boot/dtbo/vendor_dlkm artifacts against the 3.0.2.0 baseline when supplied.
5. Verify kernel release, module `vermagic`, symbol CRCs, module dependency order, DTBO compatibility, and SHA-256 manifests.
6. Only after these checks, assemble a separate installable package. The reference project's Actions artifacts are ROM-integration inputs, not a flashable ZIP.

## Required inputs for the first compatibility pass

- Exact HyperOS 4.0.8.0 port build fingerprint/version string.
- The port's boot, vendor_boot, dtbo, and vendor_dlkm images if available (or a device-side dump of the matching partitions).
- Confirmation of the exact 3.0.2.0 blob package/build used by the port.
- Current running kernel release from the target port, if it boots.

## Safety and reproducibility

- Device codename must remain `marble`; do not substitute `tuna`.
- Preserve the reference source locks and patch order for the baseline reproduction.
- Do not change scheduler, CPU tuning, memory policy, or vendor blobs during the first reproduction build.
- Do not publish a ZIP as flash-ready until its partition targets, boot image layout, AVB behavior, module placement, and rollback path have been verified.

## Upstream reference

See the [AMD178B porting repository](https://github.com/AMD178B/Marble-6.6-Porting), especially its build guide, source locks, vendor input manifest, module layout reference, and verification scripts.
