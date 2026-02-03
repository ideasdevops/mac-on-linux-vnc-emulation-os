#!/bin/bash

# Script para ejecutar macOS en QEMU con VNC
# Uso: ./run-macos.sh

OSK="ourhardworkbythesewordsguardedpleasedontsteal(c)AppleComputerInc"
VMDIR=$(cd "$(dirname "$0")" && pwd)
OVMF=$VMDIR/firmware
SYSTEM_DISK=${1:-MyDisk.qcow2}
MEM=${MEM:-4G}
CPUS=${CPUS:-4}

echo "╔════════════════════════════════════════════════════════════╗"
echo "║         Iniciando macOS Catalina en QEMU/KVM              ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "📊 Configuración:"
echo "   • Memoria: $MEM"
echo "   • CPUs: $CPUS"
echo "   • Disco: $SYSTEM_DISK"
echo "   • VNC: localhost:5900"
echo ""
echo "🖥️  Conectarse: gvncviewer localhost:5900"
echo ""

cd "$VMDIR"

nohup qemu-system-x86_64 \
    -enable-kvm \
    -m $MEM \
    -machine q35,accel=kvm \
    -smp $CPUS \
    -cpu Penryn,vendor=GenuineIntel,kvm=on,+sse3,+sse4.2,+aes,+xsave,+avx,+xsaveopt,+xsavec,+xgetbv1,+avx2,+bmi2,+smep,+bmi1,+fma,+movbe,+invtsc \
    -device isa-applesmc,osk="$OSK" \
    -smbios type=2 \
    -drive if=pflash,format=raw,readonly=on,file="$OVMF/OVMF_CODE.fd" \
    -drive if=pflash,format=raw,file="$OVMF/OVMF_VARS-1024x768.fd" \
    -nographic \
    -vnc :0 -k en-us \
    -usb -device usb-kbd -device usb-tablet \
    -netdev user,id=net0 \
    -device e1000-82545em,netdev=net0,id=net0,mac=52:54:00:0e:0d:20 \
    -device ich9-ahci,id=sata \
    -drive id=ESP,if=none,format=qcow2,file=ESP.qcow2 \
    -device ide-hd,bus=sata.2,drive=ESP \
    -drive id=InstallMedia,format=raw,if=none,file=BaseSystem.img \
    -device ide-hd,bus=sata.3,drive=InstallMedia \
    -drive id=SystemDisk,if=none,file="$SYSTEM_DISK" \
    -device ide-hd,bus=sata.4,drive=SystemDisk \
    > /tmp/qemu-macos.log 2>&1 &

QEMU_PID=$!
echo "✓ QEMU iniciado (PID: $QEMU_PID)"
echo "✓ Log: /tmp/qemu-macos.log"
echo ""
echo "Para detener la máquina: kill $QEMU_PID"
