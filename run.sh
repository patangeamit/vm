#!/bin/bash

# ── Config ──────────────────────────────────────────────────────────────────
ISO="$HOME/Developer/vm/debian-13.4.0-arm64-netinst.iso"   # adjust path if needed
DISK="$HOME/Developer/vm/debian.qcow2"
DISK_SIZE="20G"
RAM="4096"        # MB
CPUS="4"
# ─────────────────────────────────────────────────────────────────────────────

mkdir -p "$HOME/VMs"

# Create disk image if it doesn't exist yet
if [ ! -f "$DISK" ]; then
    echo "Creating disk image at $DISK ($DISK_SIZE)..."
    qemu-img create -f qcow2 "$DISK" "$DISK_SIZE"
fi

# Grab the QEMU EFI firmware for ARM64 (comes with qemu brew formula)
FIRMWARE="$(brew --prefix)/share/qemu/edk2-aarch64-code.fd"

if [ ! -f "$FIRMWARE" ]; then
    echo "ERROR: EFI firmware not found at $FIRMWARE"
    echo "Try: brew install qemu"
    exit 1
fi

echo "Starting Debian ARM64 VM..."

qemu-system-aarch64 \
    -machine virt,accel=hvf \
    -cpu host \
    -smp "$CPUS" \
    -m "$RAM" \
    -bios "$FIRMWARE" \
    -drive file="$DISK",format=qcow2,if=virtio \
    -device virtio-net-pci,netdev=net0 \
    -netdev user,id=net0,hostfwd=tcp::2222-:22 \
    -device virtio-gpu-pci \
    -display cocoa \
    -device qemu-xhci \
    -device usb-tablet \
    -device usb-kbd

# for initial setup, you can boot from the ISO to install Debian, then remove the ISO from the command line for subsequent boots.
    # -cdrom "$ISO" \
    # -boot order=d \