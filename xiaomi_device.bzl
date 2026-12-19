# SPDX-License-Identifier: GPL-2.0

load("@bazel_skylib//rules:common_settings.bzl", "BuildSettingInfo")

def _xiaomi_device_build_config_impl(ctx):
    device = ctx.attr.target_product[BuildSettingInfo].value
    out = ctx.actions.declare_file(ctx.attr.name)
    content = "# Generated: per device defconfig fragment for '{}'\n".format(device)

    # Build configs are sourced before the kernel sources are staged, so
    # look the fragment up here instead of testing for it in the shell.
    fragment = None
    if device:
        for f in ctx.files.fragments:
            if f.basename == device + ".config":
                fragment = f
    if fragment:
        content += "apply_defconfig_fragment ${{KERNEL_DIR}}/arch/${{ARCH}}/configs/vendor/xiaomi/{}\n".format(fragment.basename)

    ctx.actions.write(out, content)
    return [DefaultInfo(files = depset([out]))]

xiaomi_device_build_config = rule(
    implementation = _xiaomi_device_build_config_impl,
    doc = """Writes a build config that applies
    arch/arm64/configs/vendor/xiaomi/<target_product>.config, if it exists,
    on top of the common waipio_perf.config.""",
    attrs = {
        "target_product": attr.label(mandatory = True),
        "fragments": attr.label_list(allow_files = [".config"]),
    },
)
