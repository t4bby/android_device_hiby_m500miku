## OrangeFox Recovery device tree for the HiBy M500 (Miku Edition)

The HiBy M500 (Miku Edition - `M500_MIKU`, codenamed _"m500miku"_, fastboot product _"khaje"_) is a digital audio player from HiBy.

## Device specifications

| Feature                        | Specification                                                                             |
| -----------------------------: | :---------------------------------------------------------------------------------------- |
| Chipset                        | Qualcomm SM6225 (6 nm)                                                                    |
| CPU                            | Octa-core Kryo (`bengal`)                                                                 |
| GPU                            | Adreno 610                                                                                |
| Memory                         | 4GB RAM (LPDDR4X)                                                                         |
| Shipped OS                     | Android 13                                                                                |
| Storage                        | 64GB (eMMC)                                                                               |
| MicroSD                        | microSDXC                                                                                 |
| Display                        | 720 x 1280 portrait                                                                       |

---
# Building

```bash
export ALLOW_MISSING_DEPENDENCIES=true LC_ALL=C FOX_BUILD_DEVICE=m500miku
source build/envsetup.sh
lunch twrp_m500miku-eng
mka adbd recoveryimage

python3 device/hiby/m500miku/tools/package-recovery.py \
  out/target/product/m500miku/recovery.img \
  OrangeFox-m500miku.img
sha256sum -c OrangeFox-m500miku.img.sha256
```

# Flashing
## Flashing with fastboot:
    * Unlock the bootloader and reboot to bootloader fastboot
    * Verify the active slot with `fastboot getvar current-slot`
    * Flash the packaged recovery image: `fastboot flash recovery_a OrangeFox-m500miku.img`
    * Reboot to OrangeFox: `fastboot reboot recovery`
    * To restore stock recovery: `fastboot flash recovery_a /path/to/stock/recovery.img && fastboot reboot recovery`

## Issues
	* USB OTG does not mount

---
## Copyright

```
#
# Copyright (C) 2026 The TWRP Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
#  *  Copyright (C) 2026 The OrangeFox Recovery Project
#  *
#  * This program is free software: you can redistribute it and/or modify
#  * it under the terms of the GNU General Public License as published by
#  * the Free Software Foundation, either version 3 of the License, or
#  * (at your option) any later version.
#  *
#  * This program is distributed in the hope that it will be useful,
#  * but WITHOUT ANY WARRANTY; without even the implied warranty of
#  * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#  * GNU General Public License for more details.
#  *
#  * You should have received a copy of the GNU General Public License
#  * along with this program.  If not, see <http://www.gnu.org/licenses/>.
#
```
