# staging-ipu7-dkms
This repository contains Linux staging `intel_ipu7` driver (`drivers/staging/media/ipu7/`) including missing `intel_ipu7_psys` (`drivers/media/pci/intel/ipu7/psys/`) with updated patches (`patch/v7.0.0_iot/...`) from Intel’s repository for fixes not yet available in-tree, packaged as DKMS to avoid needing kernel rebuilds.

## Patches to include:
**Important**:
```shell
patch/v7.0.0_iot/0003-media-ipu-Dma-sync-at-buffer_prepare-callback-as-DMA.patch # Required patch to fix lines artefacts in libcamera (imx471)
patch/v7.0.0_iot/0005-patch-staging-add-enable-CONFIG_DEBUG_FS.patch # Required patch to fix psys probe for icamera
```

**Suggested**:
```shell
patch/v7.0.0_iot/0001-ipu7-Wait-ipu-fw-requests-to-clear.patch # Patch needed for 0003-media-ipu-Dma-sync-at-buffer_prepare-callback-as-DMA.patch
patch/v7.0.0_iot/0002-staging-ipu7-reclaim-pending-fw-msg-buffers-by-strea.patch
patch/v7.0.0_iot/0003-media-ipu-Dma-sync-at-buffer_prepare-callback-as-DMA.patch # Required patch to fix lines artefacts
patch/v7.0.0_iot/0004_staging_ipu7_add_isys_reset_feature.patch
patch/v7.0.0_iot/0005-patch-staging-add-enable-CONFIG_DEBUG_FS.patch # Required patch to fix probe of intel_ipu7_psys.0 deferred
## patch/v7.0.0_iot/0006-patch-staging-add-enable-CONFIG_INTEL_IPU_ACPI.patch # Patch error: 'struct ipu7_isys' has no member named acquire_fw_msgbuf_lock'
patch/v7.0.0_iot/0007-patch-staging-add-enable-ENABLE_FW_OFFLINE_LOGGER.patch
patch/v7.0.0_iot/0008-patch-staging-add-patch-for-use-DPHY-as-the-default-.patch
## patch/v7.0.0_iot/0009-patch-staging-add-pacth-for-ipu7-Kconfig-Makefile.patch # Patch error: drivers/staging/media/ipu7/psys/Makefile: No such file or directory
patch/v7.0.0_iot/0010-patch-staging-add-ipu7-isys-tpg-and-MGC-config.patch
## patch/v7.0.0_iot/0011-INT3472-Support-LT6911GXD.patch # Patch error: applies on not included drivers/platform/x86/intel/int3472/discrete.c
## patch/v7.0.0_iot/0012-media-i2c-add-support-for-lt6911gxd.patch # Patch error: applies on not included drivers/media/i2c/Kconfig
## patch/v7.0.0_iot/0013-media-pci-enable-lt6911gxd-in-ipu-bridge.patch # Patch error: applies on not included drivers/media/pci/intel/ipu-bridge.c
### patch/v7.0.0_iot/0014-ipu-bridge-add-CPHY-support.patch # Patch error: applies on not included drivers/media/pci/intel/ipu-bridge.c
## patch/v7.0.0_iot/0015-max9x-add-config-in-makefile-kconfig.patch # Patch error: applies on not included drivers/media/i2c/Kconfig
### patch/v7.0.0_iot/0016-drivers-media-set-v4l2_subdev_enable_streams_api-tru.patch # Patch error: applies on not included drivers/media/v4l2-core/v4l2-subdev.c
## patch/v7.0.0_iot/0017-staging-ipu7-Update-IPU7-firmware-ABI-version-to-1.2.patch # Note: already added in-tree staging
patch/v7.0.0_iot/0018-patch-staging-add-IPU8_PCI_ID-support.patch
## patch/v7.0.0_iot/0019-staging-ipu7-Add-IPU8-ABI-version-1.0.14.patch # Patch error: 'struct ipu7_insys_resp' has no member named 'mipi_fn'
patch/v7.0.0_iot/0020-staging-ipu7-Define-gpreg_stride-for-different-IPU-v.patch
patch/v7.0.0_iot/0021-staging-media-ipu7-Fix-potential-NULL-pointer-derefe.patch
patch/v7.0.0_iot/0022-staging-media-ipu7-set-skipframe-flag-when-frame-err.patch
patch/v7.0.0_iot/0023-staging-ipu7-Add-more-insys-frame-format.patch
```

## Source
- `intel_ipu7` (staging in-tree) [d7f48aa]: https://github.com/torvalds/linux/tree/master/drivers/staging/media/ipu7
- `ipu7-drivers` (out-of-tree) [495acc9]: https://github.com/intel/ipu7-drivers

_ _ _

# ipu7-drivers

This repository supports MIPI cameras through the IPU7 on Intel Lunar Lake platform.
There are 4 repositories that provide the complete setup:

- https://github.com/intel/ipu7-drivers - kernel drivers for the IPU and sensors
- https://github.com/intel/ipu7-camera-bins - IPU firmware and proprietary image processing libraries
- https://github.com/intel/ipu7-camera-hal - HAL for processing of images in userspace
- https://github.com/intel/icamerasrc/tree/icamerasrc_slim_api (branch:icamerasrc_slim_api) - Gstreamer src plugin


## Content of this repository
- IPU7 kernel driver (support IPU8 by adding KCFLAGS="-DIPU8_INSYS_NEW_ABI" to make command)
- Kernel patches needed

## Dependencies
- Kernel config IPU_BRIDGE should be enabled when kernel version >= v6.6.
- Kernel config INTEL_SKL_INT3472 should be enabled if camera sensor driver is using discrete power control logic, like ov13b10.c.
- The camera sensor drivers you are using should be enabled in kernel config.
- For other camera sensor drivers and related ipu-bridge changes, please [go to IPU6 release repository](https://github.com/intel/ipu6-drivers).

## Build instructions:
Three ways are available:
1. Build with kernel source code tree (in-tree build)
2. Build with kernel headers only (out-of-tree build)
3. Build and install by dkms (DKMS build)

### 1. In-tree build
- Tested with kernel v6.8 to v6.17
1. Check out kernel source code
2. Patch kernel source code, using patches under `patch/<kernel-version>` and `patch/<kernel-version>/in-tree-build` depending on what you need.
3. Copy `drivers` and `include` folders to kernel source code.
4. Enable the following settings in .config:
	```conf
	CONFIG_VIDEO_INTEL_IPU7=m
	CONFIG_IPU_BRIDGE=m
	```
	And other components, depending on what you need:
	```conf
	CONFIG_PINCTRL_INTEL_PLATFORM=m
	CONFIG_INTEL_SKL_INT3472=m
	CONFIG_VIDEO_OV13B10=m
	CONFIG_VIDEO_OV02C10=m
	CONFIG_VIDEO_OV05C10=m
	```
	```conf
	To enable HDMI2MIPI camera:
	CONFIG_VIDEO_INTEL_IPU7_ISYS_RESET=y
	CONFIG_VIDEO_LT6911GXD=m
	```
5. Build you kernel

### 2. Out-of-tree build
- Requires kernel headers installed on build machine
- Requires dependencies enabled in kernel, and patches under `patch/<kernel-version>` (not `in-tree-build`) applied to the kernel you will run the modules on
- To build and install:
	```sh
	make -j`nproc` && sudo make modules_install && sudo depmod -a
	```

### 3. Build with dkms

- Register, build and auto install:
	```sh
	sudo dkms add .
	sudo dkms autoinstall ipu7-drivers/0.0.0
	```

---

## Badges

[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/13159/badge)](https://www.bestpractices.dev/en/projects/13159)
