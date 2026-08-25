# Makefile for staging-ipu7-dkms
KERNELRELEASE ?= $(shell uname -r)
KERNEL_SRC ?= /lib/modules/$(KERNELRELEASE)/build
MODSRC := $(shell pwd)

export CONFIG_VIDEO_INTEL_IPU7 = m
export CONFIG_VIDEO_INTEL_IPU7_ISYS_RESET = y
export CONFIG_DEBUG_FS = n

obj-y += drivers/staging/media/ipu7/
obj-y += drivers/media/pci/intel/ipu7/psys/

subdir-ccflags-y += -I$(src)/include
subdir-ccflags-y += $(subdir-ccflags-m)

all:
	$(MAKE) -C $(KERNEL_SRC) M=$(MODSRC) modules

modules_install:
	$(MAKE) INSTALL_MOD_DIR=updates -C $(KERNEL_SRC) M=$(MODSRC) modules_install

clean:
	$(MAKE) -C $(KERNEL_SRC) M=$(MODSRC) clean