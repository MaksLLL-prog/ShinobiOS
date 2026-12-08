# 🥷 ShinobiOS Gaming Edition

**ShinobiOS** — игровой дистрибутив на базе **Arch Linux** с рабочим окружением **KDE Plasma**, оптимизированным ядром `linux-zen`, полным игровым стеком от Valve и графическим установщиком **Calamares**.

---

## ✨ Ключевые особенности

* **⚡ Игровое ядро и твики производительности:**
  * Ядро **`linux-zen`** с оптимизированным планировщиком задач и поддержкой **`ntsync`** для минимальных задержек в Windows-играх.
  * Преднастроенные параметры ядра (`vm.max_map_count = 2147483642`, `vm.swappiness = 10`) для стабильной работы тяжёлых игр.
* **🎮 Полный игровой арсенал из коробки:**
  * **Steam**, **Lutris**, **Wine-Staging** и **Winetricks**.
  * **ProtonUp-Qt** — удобная установка свежих версий **Proton-GE** и **Wine-GE** в пару кликов.
  * **GameMode**, **MangoHud** и микрокомпозитор **Gamescope** (FSR-апскейлинг и контроль разрешения).
* **🕹️ Центр эмуляторов (`shinobi-emulators`):**
  * Встроенная графическая утилита на базе `zenity` для установки консольных эмуляторов в один клик (**RetroArch**, **Dolphin**, **PCSX2**, **PPSSPP**, **DuckStation**).
* **🖥️ Универсальная поддержка видеокарт и аудио:**
  * В образ интегрированы драйверы и 32/64-битные библиотеки Vulkan для **NVIDIA (`nvidia-open-dkms`)**, **AMD (`vulkan-radeon`)** и **Intel (`vulkan-intel`)**.
  * Современный звуковой сервер **PipeWire** с минимальной задержкой.
* **🖱️ Простая установка без терминала:**
  * Мгновенный автовход в Live-сессию KDE Plasma.
  * Графический установщик **Calamares** с выбором игровых компонентов при установке на диск и предустановленный AUR-помощник **`yay`**.

---

## 🛠️ Как собрать ISO-образ самостоятельно

Сборка выполняется на установленном **Arch Linux** (или производном дистрибутиве).

1. **Клонируйте репозиторий:**
   ```bash
   git clone https://github.com
   cd ShinobiOS
   ```

2. **Запустите автоматическую сборку:**
   ```bash
   ./build.sh
   ```
   Скрипт автоматически соберёт AUR-зависимости (`yay-bin`, `protonup-qt`, `calamares`), сформирует ISO-образ и упакует его в ZIP-архив в папке `out/`.

---

## 💻 Тестирование в QEMU (UEFI + KVM)

1. **Создайте виртуальный диск (25 ГБ):**
   ```bash
   qemu-img create -f qcow2 shinobi-test.qcow2 25G
   ```

2. **Запустите Live-образ для установки:**
   ```bash
   qemu-system-x86_64 \
     -enable-kvm \
     -m 3072 \
     -cpu host \
     -smp 2 \
     -bios /usr/share/edk2/x64/OVMF.4m.fd \
     -vga qxl \
     -spice port=5930,addr=127.0.0.1,disable-ticketing=on \
     -device virtio-serial-pci \
     -chardev spicevmc,id=vdagent,name=vdagent \
     -device virtserialport,chardev=vdagent,name=com.redhat.spice.0 \
     -drive file=shinobi-test.qcow2,format=qcow2 \
     -cdrom out/ShinobiOS-1.0-x86_64.iso &

   remote-viewer spice://127.0.0.1:5930
   ```

3. **Запустите уже установленную систему с диска (без ISO):**
   ```bash
   qemu-system-x86_64 \
     -enable-kvm \
     -m 3072 \
     -cpu host \
     -smp 2 \
     -bios /usr/share/edk2/x64/OVMF.4m.fd \
     -vga qxl \
     -spice port=5930,addr=127.0.0.1,disable-ticketing=on \
     -device virtio-serial-pci \
     -chardev spicevmc,id=vdagent,name=vdagent \
     -device virtserialport,chardev=vdagent,name=com.redhat.spice.0 \
     -drive file=shinobi-test.qcow2,format=qcow2 &

   remote-viewer spice://127.0.0.1:5930
   ```

---

## 📜 Лицензия

Проект распространяется под лицензией **GNU General Public License v3.0 (GPL-3.0)**.
