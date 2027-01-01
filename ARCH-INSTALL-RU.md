# Установка Arch Linux ARM с Phosh на Realme 10 4G (RMX3630)

Статус: образ установлен и проверен на реальном Realme 10 4G (RMX3630),
31 декабря 2026 года. Телефон загружается с чистого `boot_a.img`, корень ext4
расширен до всего `userdata` (107 ГиБ), Phosh 0.59 выводится на экран
1080x2400 через Mesa/Panfrost (Mali-G57 MC2). Работают Wi-Fi (MT6789 WMT/WLAN
и NetworkManager), звуковой тракт на встроенный динамик (UCM HiFi + усилитель
SIA81xx, PulseAudio), Bluetooth (HCI через `/dev/stpbt` + `btattach`, сканирование
устройств), терминал Console (gnome-console), файловый менеджер Files
с букмарком корня «107 GB (root)», USB-композит RNDIS + MTP (телефон виден в
Проводнике Windows как `RMX3630` → `Internal storage`) и SSH по USB и Wi-Fi
(`rmx3630.local` через Avahi). Модем MT6789 поднят нативным стеком `md1d`
(CCCI + FSD/RPC/AT), SIM определяется, телефон регистрируется в LTE
(MegaFon RUS), ModemManager/NetworkManager и панель «Мобильная сеть» в
Settings показывают модем, SIM, оператора и уровень сигнала. Settings
открывается из иконки Phosh; установлены и запускаются GNOME Calls, Chatty
и Contacts, входящие SMS отображаются в Chatty. Перезагрузка проверена;
Power Off использует PMIC-хук `rmx3630_poweroff`, а при подключённом USB
systemd-guard `rmx3630-poweroff-guard` гасит экран и удерживает выключение,
пока кабель не отключат (тогда телефон остаётся выключенным) или не нажмут
кнопку питания (тогда телефон перезагружается в Phosh). Порт использует стоковое
ядро Realme из `boot.img`, наработки postmarketOS-порта, стоковые
firmware/модули и бэкпортированный из Linux 6.1 драйвер Panfrost.

## Что получится

Телефон загружает Arch Linux ARM (aarch64) с Phosh из слота A. Корневая
файловая система ext4 записывается в бывший раздел `userdata`; на проверенном
аппарате его размер `0x1afb7fb000` = 115 918 655 488 байт (около 108 ГиБ).
После первого запуска корень расширяется до всего `userdata` командой
`resize2fs`.

Проверено на реальном аппарате:

- дисплей 1080x2400, Phosh 0.59 выводится на экран (Phoc, modeset DSI-1
  1080x2400 @ 60 Гц);
- аппаратное ускорение Mali-G57 MC2 через Mesa 26.3.3 и Panfrost:
  `renderD128` и `card1`, GL renderer `Mali-G57 MC2 (Panfrost)`, рабочий стол
  и приложения отрисовываются GPU;
- сенсорный ввод и экранная клавиатура Squeekboard;
- Wi-Fi: `wlan0` поднимается при загрузке, NetworkManager сканирует сети и
  подключается к сохранённой сети, интернет и NTP работают; панель Wi-Fi в
  Settings открывается без дублирующихся вкладок;
- мобильная сеть: `md1d` поднимает MD1, SIM определяется (`AT+CPIN: READY`),
  регистрация LTE (`+CEREG: 0,1`, `+COPS: 0,0,"MegaFon RUS",7`), ModemManager
  создаёт модем `MTK2` (generic plugin, `ttyRMX0`), NetworkManager видит
  GSM-устройство, панель Settings «Мобильная сеть» показывает оператора,
  режим 2G/3G/4G, APN и SIM Lock;
- панели Settings открываются (Wi-Fi, Мобильная сеть, Bluetooth, Sound и
  остальные стандартные разделы); Settings запускается из иконки в сетке
  приложений Phosh, а не только из консоли; панель Bluetooth показывает
  адаптер `rmx3630` (`hci0`);
- звук: PulseAudio поднимает UCM-профиль HiFi и sink
  `alsa_output.platform-soc_sound.HiFi__Speaker__sink`, воспроизведение
  запускает маршрут DL1 → ADDA → динамик и усилитель SIA81xx; в Settings →
  Sound выбран «Internal speaker - Built-in Audio»; из UCM `HiFi.conf` удалён
  `DisableSequence`, который после простоя выключал `ADDA_DL_CH1`,
  `Ext_Speaker_Amp` и `LOL Mux`, поэтому маршрут сохраняется после idle и
  заново включается при воспроизведении (проверено через PulseAudio:
  `sia81xx_pa_enable_by_scene: enable = 1`); звук проверен программно (PCM,
  DAPM, усилитель SIA81xx), на слух не проверялся;
- Bluetooth: `hci0` регистрируется в ядре и BlueZ (`btmgmt info`), адаптер
  включён, сканирование находит BLE и BR/EDR устройства;
- приложения: GNOME Calls 51.1 (циферблат и недавние вызовы), Chatty 0.8.9
  (список чатов и входящие SMS от оператора), GNOME Contacts 51.0
  запускаются из сетки Phosh; SMS-приём через ModemManager проверен; для
  GNOME Calls добавлено polkit-правило
  `/etc/polkit-1/rules.d/49-rmx3630-modemmanager.rules`, разрешающее `user`
  действия `org.freedesktop.ModemManager1*` (`Voice`, `Location`), — ошибка
  `Error.Core.Unauthorized : Policykit auth failed` устранена;
- перезагрузка `systemctl reboot` проверена: после неё автоматически
  стартуют `rmx3630-modem`, `rmx3630-at-tty`, `ModemManager`, Phosh, Wi-Fi,
  `rmx3630-bluetooth` и звуковой маршрут;
- терминал Console (gnome-console, `/usr/bin/kgx`) в сетке приложений Phosh;
- Files (Nautilus) показывает домашние папки и букмарк «107 GB (root)»;
  шесть маленьких стоковых разделов (`sdc4/9/10/18/19/20`) скрыты через
  `UDISKS_IGNORE`;
- USB-композит RNDIS + MTP: Windows видит `RMX3630` → `Internal storage`
  (`/home/user`), копирование файлов в обе стороны проверено;
- SSH по USB (`172.16.42.1`) и по Wi-Fi (`192.168.0.x`, mDNS
  `rmx3630.local`), вход `user` и `root`;
- расчётный процент аккумулятора в UPower/Phosh;
- ограничение заряда до 80% с возобновлением при 75%.

Не работают или не проверены полностью:

- часы RTC при старте до NTP показывают неверную дату (RTC отсутствует,
  время синхронизируется через `systemd-timesyncd` после подключения Wi-Fi);
- точный coulomb-counter и полное определение состояния зарядки;
- нормальный suspend/resume и стандартный DRM DPMS;
- микрофоны и гарнитура: в Settings → Sound пока нет Input Device, запись
  звука и головной тракт не проверялись;
- камеры;
- голосовые звонки: ModemManager предоставляет голосовой интерфейс, GNOME
  Calls открывает циферблат, авторизация `Voice`/`Location` исправлена
  polkit-правилом, но реальный вызов и звук звонка (earpiece/микрофон) не
  проверялись; мобильный интернет/APN и передача данных LTE тоже не
  проверялись;
- GPS, NFC, фонарик и датчики движения: в `/sys/bus/iio` только AUXADC
  (напряжения/температуры), акселерометра и авто-поворота нет;
- Power Off: без подключённого USB телефон полностью выключается (проверено
  пользователем). При подключённом USB MT6366 всё равно перезапускает SoC
  после снятия `PWRHOLD`, поэтому `rmx3630-poweroff-guard` перехватывает
  выключение: экран гаснет, systemd ждёт; отключение USB завершает выключение,
  кнопка питания перезагружает телефон в Phosh (ветка кнопки питания
  проверена; ветка отключения USB проверяется).

Это Linux-планшет для экспериментов, а не готовая замена основному телефону.

## Поддерживаемая модель

Инструкция предназначена только для:

- Realme 10 4G;
- код модели `RMX3630`;
- SoC MediaTek MT6789 / Helio G99;
- Oplus project `2269E`.

Она не подходит для Realme 10 5G и других аппаратов с похожим названием.
Перед прошивкой сверьте модель в Android и аппаратную строку, которую выводит
UnlockTool. Если там не `RMX3630`, `MT6789` и `2269E`, остановитесь.

## Главные предупреждения

1. Установка уничтожает Android и все пользовательские данные в `userdata`.
2. Слот B не является надёжным способом вернуться в Android: оба слота Android
   используют один и тот же `userdata`, который после установки содержит ext4.
3. Обычный fastboot на этом аппарате может отвечать `the serial is not match`
   или `fastboot_unlock_verify_fail`. Проверенная прошивка выполнялась через
   MediaTek Preloader и UnlockTool.
4. Надпись `Orange State` после разблокировки загрузчика ожидаема.
5. Никогда не используйте `Format All`, `Re-Partition` и стирание NVRAM.
6. Не прошивайте `preloader`, GPT и калибровочные разделы из чужого дампа.
7. Не загружайте в Linux модуль `oplus_chg.ko`: на проверенном ядре он вызывает
   воспроизводимый kernel panic.

Продолжайте только при наличии полного собственного дампа и рабочего способа
подключиться к Preloader.

## Что в релизном комплекте

Каталог `dist\arch\`:

```text
rootfs.img      ext4-образ Arch Linux ARM + Phosh для userdata (4480 МиБ)
boot_a.img      стоковое ядро Realme + RMX3630 initramfs (64 МиБ)
misc.img        выбор слота A (512 КиБ)
SHA256SUMS      контрольные суммы SHA-256
```

Scatter-файла в комплекте нет: прошивайте только три раздела вручную
(`userdata`, `boot_a`, `misc`). Если в UnlockTool автоматически отмечены
`preloader`, `pgpt`, `super`, `nvram`, `nvdata`, `persist` или любые другие
разделы, не начинайте прошивку.

Контрольные суммы этого релиза:

```text
0fdeb2f8dad9c9fb147436e34b963e53f8b95b3e25f3dcc39eeba9c90432d6ed  boot_a.img
90ad95d748bdcce2e3582772a50158da43fb2a2ced83a91b328c7e69e96f36ae  misc.img
f415da1398132bf38ea95727b7881f7862669fcacf19aea5e6c4f359f6981ca4  rootfs.img
```

### Проверка сумм в PowerShell

Из каталога с релизом:

```powershell
Get-FileHash .\boot_a.img -Algorithm SHA256
Get-FileHash .\misc.img -Algorithm SHA256
Get-FileHash .\rootfs.img -Algorithm SHA256
```

Все три значения должны в точности совпасть с `SHA256SUMS`.

## Необходимые инструменты

- Windows 10 или 11;
- качественный USB-кабель и прямой порт компьютера;
- драйвер MediaTek PreLoader USB VCOM;
- действующая лицензия UnlockTool с поддержкой OPPO/Realme/OnePlus MTK;
- не менее 50% заряда аккумулятора;
- около 10 ГиБ свободного места для релиза и резервных копий, либо значительно
  больше для полного дампа `super` и `userdata`;
- по желанию: WSL2 Ubuntu с `mtkclient` или `dd`/`netcat` для альтернативного
  способа записи.

Fastbootd для основной процедуры не нужен.

## 1. Сделать резервную копию

В UnlockTool выберите MediaTek, профиль авторизации
`OPPO/REALME/ONEPLUS [3]` и точную модель/платформу, определённую программой.

Сохраните полный дамп UFS. Если полный дамп невозможен, обязательно сохраните
как минимум:

```text
preloader, pgpt, misc
boot_a, boot_b
vendor_boot_a, vendor_boot_b
dtbo_a, dtbo_b
vbmeta_a, vbmeta_b
vbmeta_system_a, vbmeta_system_b
vbmeta_vendor_a, vbmeta_vendor_b
super
nvram, nvdata, nvcfg, persist
proinfo, otp, seccfg, param, ocdt, oplus_custom
```

Если нужны данные Android, отдельно скопируйте их обычным способом. Образ
`userdata` может быть зашифрован и сам по себе не заменяет резервную копию
фотографий и документов.

Проверьте, что дампы не нулевого размера, и сделайте для них SHA-256. Храните
копию не на том же диске, где лежит рабочий каталог.

## 2. Разблокировать загрузчик

На проверенном RMX3630 штатный fastboot не принимал обычную команду unlock.
Рабочим оказался пункт UnlockTool `PERM|UNLOCK BL` через Preloader.

Названия кнопок меняются между версиями UnlockTool, поэтому ориентируйтесь на
операцию постоянной разблокировки bootloader для RMX3630. Не выбирайте FRP,
Format Data, Format All или Re-Partition.

После разблокировки телефон показывает `Orange State`. Это предупреждение о
разблокированном загрузчике, а не ошибка Arch Linux.

Если загрузчик уже разблокирован (в `getvar` было `unlocked: yes`), этот шаг
можно пропустить.

## 3. Подключить телефон к Preloader

1. Полностью выключите телефон.
2. В UnlockTool заранее запустите нужную операцию и дождитесь ожидания порта.
3. Для режима Preloader подключите выключенный телефон без зажатых кнопок.
4. В диспетчере устройств на несколько секунд должен появиться
   `MediaTek PreLoader USB VCOM (Android)`.

Если аппарат находится в цикле перезагрузки, удерживайте Power примерно
10 секунд, дождитесь отключения и переподключите кабель. BROM с кнопками
громкости нужен только если операция прямо требует BROM. Разбирать телефон и
замыкать test point для этой установки не требуется.

Если UnlockTool пишет `Handshake failed`, проверьте другой прямой USB-порт,
кабель, драйвер VCOM и отсутствие другой программы, удерживающей COM-порт.

## 4. Записать систему

### Вариант A: UnlockTool (основной)

1. Откройте в UnlockTool операцию прошивки разделов для RMX3630/MT6789.
2. Убедитесь, что накопитель определён как UFS, а платформа как MT6789.
3. Отключите `Format All`, `Re-Partition` и все дополнительные erase-операции.
4. Оставьте отмеченными ровно три раздела:

   | Раздел | Файл | Ожидаемый размер раздела |
   |---|---|---:|
   | `userdata` | `rootfs.img` | 115 918 655 488 байт (у этой ревизии) |
   | `boot_a` | `boot_a.img` | 64 МиБ |
   | `misc` | `misc.img` | 512 КиБ |

5. Сначала запишите `userdata`, затем `boot_a`, и последним `misc`. Если
   программа выполняет все три записи одной операцией, проверьте список ещё
   раз перед нажатием Flash.
6. Дождитесь успешного завершения и только затем отключите кабель.
7. Если UnlockTool имеет отдельную команду `SET BOOT SLOT`, выберите A. В
   журнале должно появиться `Set boot slot A... OK`.

`misc.img` можно не прошивать, если в `getvar` уже было `current-slot: a` и
`slot-successful:a: yes` (как на проверенном аппарате). Но запись `misc.img`
делает выбор слота A детерминированным и рекомендуется.

### Вариант B: mtkclient (альтернативный)

В WSL2 Ubuntu из каталога `mtkclient` (в этом проекте —
`~/rmx3630-arch/src/mtkclient`):

```bash
python3 mtk.py printgpt
python3 mtk.py w userdata /mnt/a/LinuxRMX3630/dist/arch/rootfs.img
python3 mtk.py w boot_a   /mnt/a/LinuxRMX3630/dist/arch/boot_a.img
python3 mtk.py w misc     /mnt/a/LinuxRMX3630/dist/arch/misc.img
python3 mtk.py reset
```

Телефон подключается выключенным: для BROM зажмите обе кнопки громкости и
подключите кабель, для Preloader — без кнопок. Если mtkclient не видит порт,
используйте UnlockTool.

Не записывайте Linux в `super`, `system_a`, `my_preload_b` или случайный
`oplusreserve*`. Финальная система использует обычный физический `userdata`.

## 5. Первый запуск

Включите телефон обычной кнопкой Power. Последовательность примерно такая:

1. предупреждение `Orange State`;
2. логотип Realme;
3. возможные краткие полосы во время инициализации vendor DRM;
4. экран блокировки Phosh.

Первый запуск может занять несколько минут. Не переключайте слот после одного
медленного старта. Если аппарат шесть раз подряд возвращается в recovery или
слот B, это уже ошибка: проверьте `misc`, выбор A и контрольную сумму rootfs.

Как устроена загрузка: `boot_a.img` содержит стоковое gzip-ядро и lz4
initramfs. Initramfs загружает 96 модулей дисплея/тача/DRM, монтирует
`/dev/sdc71` (ext4) и делает `switch_root` в
`/sbin/rmx3630-systemd-wrapper`. Обёртка поднимает USB RNDIS, dnsmasq и
telnet, отменяет аварийный таймер (240 с) и запускает systemd.

На проверенном аппарате `rootfs.img` (4,5 ГБ) не удалось записать через
`fastboot flash userdata` — Windows-версия падает с `std::bad_alloc`. Поэтому
использовался временный `boot_a_flasher.img`: его initramfs одноразово
копирует подготовленный образ из хвоста `userdata` в начало раздела, после
чего в `boot_a` записывается обычный чистый `boot_a.img`. Сейчас в телефоне
стоит именно чистый `boot_a.img` (sha256
`0fdeb2f8dad9c9fb147436e34b963e53f8b95b3e25f3dcc39eeba9c90432d6ed`), а
`/dev/sdc34` совпадает с ним по контрольной сумме.

После загрузки проверьте объём корня:

```sh
findmnt /
df -h /
```

Образ `rootfs.img` имеет размер 4480 МиБ и около 1 ГиБ свободного места.
На проверенном аппарате ext4 уже расширен онлайн до всего `userdata`
(`107 ГиБ`, свободно ~103 ГиБ). Для нового образа выполните:

```sh
sudo resize2fs /dev/sdc71
df -h /
```

В загрузочном/сервисном окружении, где раздел не смонтирован, можно сначала
дополнительно проверить файловую систему:

```sh
e2fsck -pf /dev/sdc71
resize2fs /dev/sdc71
```

Увеличение ext4 онлайн поддерживается; уменьшать смонтированный корень нельзя.

## 6. Доступ по USB, SSH и передача файлов

Обёртка создаёт USB-композит **RNDIS + MTP** (RNDIS создаётся сразу в
initramfs-обёртке, MTP-функцию `ffs.mtp` добавляет и перепривязывает
`rmx3630-mtp.service` вместе с userspace-демоном `umtprd`):

```text
телефон (USB): 172.16.42.1/24 и 169.254.42.1/16
компьютер: 172.16.42.2 (DHCP от dnsmasq на телефоне)
MTP: Windows «Этот компьютер» → RMX3630 → Internal storage (/home/user)
```

В Проводнике Windows телефон появляется как портативное устройство
`RMX3630` с накопителем `Internal storage` (класс WPD, VID/PID
`0525:a4a2`, интерфейс MTP). Файлы можно копировать в обе стороны.

SSH работает и по USB-линку, и по Wi-Fi. После подключения к Wi-Fi телефон
публикует mDNS-имя `rmx3630.local` (Avahi), поэтому из PowerShell/Git Bash
можно подключаться без знания IP:

```powershell
ping 172.16.42.1
ssh user@172.16.42.1
ssh user@rmx3630.local
```

Пароли в этом образе (временные, обязательно смените):

```text
user: rmx3630
root: rmx3630
```

Сразу смените пароли:

```sh
passwd
sudo passwd root
```

Прототип также запускает неаутентифицированную root-shell на TCP 23:

```powershell
telnet 172.16.42.1 23
```

Она предназначена только для bring-up по изолированному USB-линку. Для
повседневного использования её нужно удалить из
`/usr/bin/rmx3630-systemd-wrapper` (строки с `busybox nc -lk -p 23`), оставить
SSH и пересобрать `boot_a`/`rootfs`. До этого не подключайте USB-интерфейс к
мостам, общей сети или Интернету.

SSH host keys и `/etc/machine-id` в образе отсутствуют и создаются на первом
запуске. В sshd разрешён вход root по паролю (`PermitRootLogin yes`) — после
смены паролей это можно ужесточить в
`/etc/ssh/sshd_config.d/99-rmx3630-ssh.conf`.

## 7. Проверка после установки

Выполните по SSH:

```sh
systemctl --failed
systemctl is-active \
  rmx3630-audio rmx3630-battery rmx3630-charge-limit \
  rmx3630-gpu rmx3630-input rmx3630-softpower \
  rmx3630-pulse-sink rmx3630-phosh-direct rmx3630-wifi \
  rmx3630-mtp avahi-daemon user-runtime-dir@10000 \
  NetworkManager sshd

findmnt -no SOURCE,FSTYPE,SIZE,AVAIL /
ip -br address show usb0
ip -br address show wlan0
cat /sys/class/drm/renderD128/device/uevent
cat /run/rmx3630-gpu.log
cat /proc/gpufreqv2/mfgsys_power_control
cat /sys/kernel/config/usb_gadget/rmx3630/UDC
ls /sys/kernel/config/usb_gadget/rmx3630/functions/
pgrep -a umtprd
pacman -Q gnome-console wireless-regdb
cat /home/user/.config/gtk-3.0/bookmarks
```

Ожидается `/dev/sdc71`, ext4, активные сервисы и `DRIVER=panfrost`;
`rmx3630-gpu.log` содержит `Panfrost ready at 226:128`, а
`mfgsys_power_control` — `MFGSYS is DBG_POWER_ON`. В gadget должны быть
`rndis.usb0` и `ffs.mtp`, в `UDC` — `musb-hdrc`, а `umtprd` запущен. После
`resize2fs` корень занимает весь `userdata` (~107 ГиБ). Снимок экрана Phosh
можно сделать так:

```sh
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 \
  WAYLAND_DISPLAY=wayland-0 grim /tmp/screen.png
```

На проверенном аппарате `systemctl --failed` пуст, а `rmx3630-gpu`,
`rmx3630-wifi`, `rmx3630-mtp`, `rmx3630-phosh-direct`, `avahi-daemon` и
`user-runtime-dir@10000`, `rmx3630-bluetooth` и `rmx3630-pulse-sink` активны
сразу после перезагрузки; звуковой UCM-маршрут применяется до старта PulseAudio
(см. раздел «Что получится»).

Проверка OpenGL:

```sh
sudo -u user env \
  XDG_RUNTIME_DIR=/run/user/10000 \
  WAYLAND_DISPLAY=wayland-0 \
  eglinfo -B
```

Renderer должен содержать `Mali-G57 MC2 (Panfrost)`, а не `llvmpipe`.

Проверка звука:

```sh
aplay -l
systemctl status rmx3630-audio rmx3630-pulse-sink --no-pager
sudo -u user env XDG_RUNTIME_DIR=/run/user/10000 pactl list sinks short
sudo -u user env XDG_RUNTIME_DIR=/run/user/10000 speaker-test -D pulse -c 2 -t sine -f 440 -l 1
```

Ожидается карта `mt6789mt6366` (UCM2-конфигурация лежит в
`/usr/share/alsa/ucm2/mt6789mt6366/`), sink
`alsa_output.platform-soc_sound.HiFi__Speaker__sink` и звук из встроенного
динамика; в `dmesg` при воспроизведении появляются `ADDA Playback Enable` и
`sia81xx_pa_enable_by_scene: enable = 1`.

Проверка pacman:

```sh
pacman -Q | wc -l
pacman -Dk
```

Ожидается 651 пакет и отсутствие ошибок базы. В `pacman.conf` включены
`DisableSandbox` и `DownloadUser = root`, потому что стоковое ядро 5.10 не
поддерживает Landlock. Зеркала: официальный redirect, aliyun, bfsu, iscas, ocf.

## 8. Wi-Fi

Через интерфейс Phosh выберите сеть и введите пароль экранной клавиатурой.
Из SSH то же самое можно сделать так:

```sh
nmcli radio wifi on
nmcli device wifi list
nmcli device wifi connect 'ИМЯ_СЕТИ' password 'ПАРОЛЬ'
```

Драйвер `gen4m` (WLAN MT6789) при probe запрашивает через
`request_firmware()` три конфигурационных файла: `wifi_sigma.cfg`, `wifi.cfg`
и `txpowerctrl.cfg`. Ядро ищет их только в `firmware_class.path`
(`/vendor/firmware`), а в стоке они лежат в `/etc/wifi` и
`/etc/firmware`; кроме того, WMT op таймаутит через 4 с и уводит чип в
`hw_rst`. Поэтому в образе (и на телефоне) файлы продублированы в
`/vendor/firmware`:

```text
/etc/wifi/wifi.cfg          -> /vendor/firmware/wifi.cfg
/etc/wifi/wifi_sigma.cfg    -> /vendor/firmware/wifi_sigma.cfg
/etc/wifi/txpowerctrl.cfg   -> /vendor/firmware/txpowerctrl.cfg
```

Также установлен `wireless-regdb` (`/usr/lib/firmware/regulatory.db` и
`.p7s`), чтобы ядро не ждало 60 с fallback-поиска regulatory.db. После
загрузки в журнале видны `kalRequestFirmware(): wifi_sigma.cfg OK`,
`txpowerctrl.cfg OK`, `wlanProbe: probe success`, а `wlan0` поднимается и
подключается к сохранённой сети.

Диагностика:

```sh
systemctl status rmx3630-wifi --no-pager
journalctl -b -u rmx3630-wifi -u NetworkManager --no-pager
journalctl -b -k --no-pager | grep -iE 'kalRequestFirmware|wlanProbe|gen4m|hw_rst'
ip link show wlan0
nmcli device status
```

## 9. Терминал Console, Files и MTP

**Терминал.** В образе установлен `gnome-console` (`/usr/bin/kgx`, пункт
«Console» в сетке приложений Phosh) с зависимостями `vte4`, `vte-common`,
`libgtop`, `simdutf`. Запускается из Phosh или по SSH командой `kgx`.
Проверка: `pacman -Q gnome-console` и `/usr/bin/kgx --version`.

**Files (Nautilus).** Шесть маленьких томов, которые раньше показывались в
сайдбаре, — это стоковые ext4-разделы `sdc4` (oplusreserve2), `sdc9`
(nvcfg), `sdc10` (nvdata), `sdc18` (persist), `sdc19`/`sdc20`
(protect1/protect2). Они не трогаются, а скрываются от udisks правилом
`/etc/udev/rules.d/99-rmx3630-hide-stock-volumes.rules`
(`ENV{UDISKS_IGNORE}="1"`). Вместо них в сайдбар добавлен букмарк
`107 GB (root)` → `file:///` в
`/home/user/.config/gtk-3.0/bookmarks` и `gtk-4.0/bookmarks`, а в домашнем
каталоге созданы стандартные папки (`Desktop`, `Documents`, `Downloads`,
`Music`, `Pictures`, `Videos`, `Public`, `Templates`, `Projects`) с
`user-dirs.dirs`.

**MTP.** Демон `umtprd` (`/usr/local/bin/umtprd`, конфиг
`/etc/umtprd/umtprd.conf`) публикует `/home/user` как `Internal storage`;
`rmx3630-mtp.service` вызывает `/usr/local/sbin/rmx3630-mtp-service`, который
перепривязывает gadget к композиту `rndis.usb0 + ffs.mtp` и запускает
демон. В Windows телефон виден как `RMX3630` → `Internal storage`.
Проверка:

```sh
systemctl status rmx3630-mtp --no-pager
ls /sys/kernel/config/usb_gadget/rmx3630/functions/
cat /sys/kernel/config/usb_gadget/rmx3630/UDC
pgrep -a umtprd
```

**SSH и mDNS.** `sshd` включён; вход `user`/`root` работает по USB
(`172.16.42.1`) и по Wi-Fi (`rmx3630.local` через Avahi, либо текущий
DHCP-адрес из `ip -br address show wlan0`). `avahi-daemon.service` и
`avahi-daemon.socket` включены. Юнит `rmx3630-phosh-direct.service` теперь
требует `user-runtime-dir@10000.service` (`Requires=`/`After=`), чтобы
завершение runtime-каталога при SSH-логине не удаляло `/run/user/10000` с
Wayland-сокетом.

## 10. Особенности управления питанием

Стандартное выключение DRM-коннектора не пробуждает vendor AMOLED. Поэтому
кнопка Power обрабатывается сервисом `rmx3630-softpower`: он ставит яркость в
0, блокирует события тача, а следующим нажатием возвращает яркость.

Это не настоящий suspend. Телефон продолжает работать и расходовать энергию.
Уровень включённой яркости можно задать числом от 1 до 2047:

```sh
echo 1024 | sudo tee /etc/rmx3630-softpower-brightness
sudo systemctl restart rmx3630-softpower
```

## 11. GPU и Panfrost

Стоковый `panfrost` из ядра 5.10.209 поддерживает только Midgard/Bifrost и не
знает Valhall, поэтому в дереве ядра собран бэкпорт Panfrost из Linux 6.1
(исходники в `work\pf61`, сборка — `scripts\arch_build_pf61.sh`). Телефонный
GPU — Mali-G57 с `GPU_ID=0x90930010` (product ID `0x9093`); в таблице моделей
он описан как `g57` (`0x9003`/`0x9093`). Без записи в таблице и без
завершающего `{0}` цикл поиска модели уходил за границу массива и вешал
телефон при probe.

Питание, часы и регуляторы MFG на MT6789 принадлежат вендорному стеку
`gpufreq`/`ged`. Драйвер Panfrost не получает clock/regulator из DT
(`no clock, relying on vendor GPU power stack`), поэтому
`/usr/local/sbin/rmx3630-load-gpu` перед `modprobe panfrost` включает MFG:

```sh
echo power_on > /proc/gpufreqv2/mfgsys_power_control
```

Если этого не сделать, probe падает с `gpu soft reset timed out` (-110).
Сейчас вендорный gpufreq держит GPU на OPP 44 (390 МГц); этого достаточно для
Phosh, но для тяжёлых приложений частоту позже стоит поднимать через
`gpufreq_commit`/OPP.

Проверка:

```sh
cat /run/rmx3630-gpu.log
cat /proc/gpufreqv2/mfgsys_power_control
ls -l /sys/class/drm/renderD128
dmesg | grep -E 'panfrost|mali-g57'
journalctl -u rmx3630-phosh-direct --no-pager | grep -E 'GL renderer|Panfrost'
```

Ожидается `Panfrost ready at 226:128`, `MFGSYS is DBG_POWER_ON`,
`mali-g57 id 0x9093`, `GL renderer: Mali-G57 MC2 (Panfrost)`. На телефоне
оставлены резервные копии модуля `panfrost.ko.debug` (отладочная сборка) и
`panfrost.ko.old` в
`/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/`.

## Типовые проблемы

### `the serial is not match` / `fastboot_unlock_verify_fail`

Это ограничение загрузчика Realme, обнаруженное и на проверенном устройстве.
Не пытайтесь бесконечно войти в fastbootd кнопками. Используйте собственный
дамп и авторизованный Preloader-доступ UnlockTool.

### Только `Orange State` и логотип Realme

Подождите до трёх минут. Затем проверьте:

- записан ли полный `rootfs.img` в `userdata`;
- совпадает ли его SHA-256;
- выбран ли слот A;
- соответствует ли `boot_a.img` этому rootfs;
- не попал ли образ в `boot_b` вместо `boot_a`.

### Телефон уходит в recovery или обратно в B

Повторно выполните `SET BOOT SLOT A` и запишите `misc.img`. Если `userdata`
осталась Android/F2FS либо образ повреждён, initramfs не сможет смонтировать
корень и загрузка также не продолжится.

### Экран чёрный, но USB отвечает

```sh
systemctl status rmx3630-gpu rmx3630-phosh-direct --no-pager
journalctl -b -u rmx3630-gpu -u rmx3630-phosh-direct --no-pager
cat /run/rmx3630-gpu.log
cat /run/rmx3630-phosh.log
cat /proc/gpufreqv2/mfgsys_power_control
dmesg | grep -E 'panfrost|mali' | tail -20
```

Если в dmesg `gpu soft reset timed out` — GPU не включён вендорным gpufreq:
проверьте `/proc/gpufreqv2/mfgsys_power_control` и
`/usr/local/sbin/rmx3630-load-gpu`. Если телефон зависает на `modprobe
panfrost` — проверьте, что в `panfrost_gpu.c` есть запись `g57` для `0x9093`
и завершающий элемент `{0}` в `gpu_models[]`. Не переключайте Phosh обратно на
pixman, если Panfrost успешно создал `/dev/dri/renderD128`. Не запускайте
обычный DPMS-off вручную: панель может не включиться до перезагрузки.

### Нет USB-сети или SSH

```sh
cat /run/rmx3630-systemd-wrapper.log
cat /run/rmx3630-dnsmasq.log
cat /run/rmx3630-nc-shell.log
ip -br address show usb0
systemctl status sshd --no-pager
```

Если USB-сеть пропала после перезапуска `rmx3630-mtp`, проверьте
`systemctl status rmx3630-mtp`, `/sys/kernel/config/usb_gadget/rmx3630/UDC`
(`musb-hdrc`) и наличие `functions/ffs.mtp`. Для команд, меняющих gadget,
подключайтесь по Wi-Fi (`rmx3630.local`).

### Не открывается MTP в Проводнике Windows

```sh
systemctl status rmx3630-mtp --no-pager
journalctl -b -u rmx3630-mtp --no-pager
ls -l /dev/ffs-mtp
cat /sys/kernel/config/usb_gadget/rmx3630/UDC
```

В Windows диспетчер устройств должен показывать `WPD RMX3630` и
`Remote NDIS Compatible Device`; при необходимости переподключите кабель.
Сообщение `mq_open error 38` в логе `umtprd` безвредно (в ядре нет POSIX
mqueue).

### Wi-Fi не поднимается или `wlan0` недоступен

Проверьте наличие конфигов прошивки в `/vendor/firmware`
(`wifi.cfg`, `wifi_sigma.cfg`, `txpowerctrl.cfg`) и `regulatory.db` в
`/usr/lib/firmware`. В журнале ядра ищите `kalRequestFirmware`,
`wlanProbe`, `wmt` и `hw_rst`. Если конфигов нет — скопируйте их из
`/etc/wifi` (см. раздел 8).

### После SSH-логина не запускаются GUI-приложения

Симптом: `/run/user/10000/wayland-0` исчез, `grim`/новые окна не стартуют.
Причина — остановка `user-runtime-dir@10000.service` при выходе SSH-сессии;
в образе юнит `rmx3630-phosh-direct.service` уже содержит
`Requires=user-runtime-dir@10000.service`. Проверьте
`systemctl is-active user-runtime-dir@10000` и наличие сокета; при
необходимости перезапустите `rmx3630-phosh-direct`.

### Диагностика загрузки через pstore

Initramfs и обёртка пишут маркеры в `/dev/pmsg0` (pstore):

```text
RMX3630_ARCH_STAGE1: PID1_STARTED / LOAD <module> / DONE <module> /
  DRM_CARD0_OK / FULL_ROOT_MOUNTED / FAILSAFE_REBOOT / USERDATA_ROOT_MOUNT_FAILED
RMX3630_ARCH: WRAPPER_STARTED / USB_READY / USB_BIND_FAILED / EXEC_SYSTEMD
```

После перезагрузки их можно прочитать из Android/recovery или через
`/sys/fs/pstore/console-ramoops-0`, если система загрузилась.

### Аккумулятор и ограничение 80%

Локальный `rmx3630_battery` читает напряжение через MT6358 AUXADC и
регистрирует стандартный Linux `power_supply`. UPower и Phosh отображают
расчётный процент:

```sh
cat /sys/class/power_supply/battery/uevent
upower -i /org/freedesktop/UPower/devices/battery_battery
systemctl status rmx3630-battery --no-pager
```

Это оценка по напряжению, а не штатный coulomb-counter, поэтому под нагрузкой
возможны колебания на несколько процентов.

Модуль `rmx3630_charge_limit` управляет только битом `CHG_CONFIG` зарядника
TI BQ25890H: отключает заряд при 80% и включает снова при 75%. Проверка:

```sh
systemctl status rmx3630-charge-limit --no-pager
journalctl -b -k | grep rmx3630-charge-limit
```

Не загружайте `oplus_chg.ko`: он по-прежнему вызывает падение ядра в этом
Linux-окружении.

## Возврат на Android

Надёжное восстановление требует собственного полного дампа или полной
официальной прошивки именно для RMX3630 и вашей ревизии.

Минимально нужно:

1. вернуть стоковые `boot_a`/`boot_b`, соответствующие им `vendor_boot`,
   `dtbo` и все `vbmeta`;
2. вернуть исходный `misc` или корректно выбрать стоковый слот;
3. восстановить `super`, если он менялся во время экспериментов;
4. стереть/переформатировать `userdata` в ожидаемый Android формат — Linux
   ext4 несовместим с прежним зашифрованным `/data`;
5. только после успешной стоковой загрузки решать вопрос с повторной
   блокировкой bootloader.

Не блокируйте загрузчик при смешанном наборе Linux/Android-разделов. Не
восстанавливайте чужие `nvram`, `nvdata`, `persist`, `proinfo`, `otp`,
`seccfg`, `ocdt` и `param`.

## Приложение A: что и как собрано

### Состав rootfs

- Arch Linux ARM aarch64, 651 пакет, полное обновление до декабря 2026;
- Phosh 0.59.0, phoc 0.59.0, squeekboard 1.43.1, phosh-mobile-settings;
- gnome-console 51.0-1 (`/usr/bin/kgx`), vte4 0.84.2-1, vte-common,
  libgtop 2.41.5-1, simdutf 9.3.3-1, wireless-regdb;
- GNOME Calls 51.1-2 (dialer), Chatty 0.8.9-11 (SMS/Matrix), GNOME Contacts
  51.0-1, callaudiod 0.1.99-3; зависимости (evolution-data-server, folks,
  gtk4, libcmatrix, pipewire-audio, alsa-card-profiles и др.) установлены
  через pacman;
- NetworkManager 1.58.1, OpenSSH 10.6p2, Avahi, dnsmasq, busybox 1.36.1;
- Python 3.14, PulseAudio, alsa-utils, alsa-ucm-conf, Mesa 26.3.3,
  mesa-utils, libdrm (`modetest`), UPower, polkit, network-manager-applet,
  `iw`, `sudo`, `socat`, `htop`, `tmux`, `git`, `nano`;
- удалены `linux-aarch64`, `linux-firmware*`, `mkinitcpio*`, `netctl`, `dhcpcd`,
  `net-tools`, включённый `systemd-networkd`;
- пользователь `user` (uid/gid 10000), группы
  `wheel,video,audio,input,render,storage,network,rfkill,users`;
- hostname `rmx3630`, locale `C.UTF-8`, timezone `Europe/Moscow`,
  `/etc/resolv.conf -> /run/systemd/resolve/resolv.conf`;
- `/etc/machine-id` и SSH host keys удалены (создаются на первом запуске);
- pacman keyring инициализирован (183 ключа), кэш пакетов очищен.

### Ядро и модули

- Ядро: стоковое gzip-ядро из `boot.img`, sha256
  `183d01cb9e578308414b00130f0726c366940b0313a7ffd8d8bbf3dbc698c358`,
  release `5.10.209-android12-9-o-gae960139474e`.
- Модули в `/usr/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/`:
  - `rmx3630-audio` — 35 модулей (включая `scp.ko`, пропатченный
    `patch-scp-disable-dvfs.py`, sha256
    `24fed286027b7f6047ac8c3d3a45514aefc021d4e49dee5131aece1c9dbf8e95`);
  - `rmx3630-gpu` — 15 вендорных модулей;
  - `rmx3630-panfrost` — `gpu-sched.ko` (стоковый планировщик 5.10) и
    `panfrost.ko` — бэкпорт драйвера Panfrost из Linux 6.1 в стоковое ядро
    5.10.209 (sha256
    `ebc861bf4a7ad3484cce231b1a0a89085d5a210b2cbaa775d10502bae3a5ee65`).
    Добавлены compatibles `arm,mali-valhall` и `mediatek,mali`, модель `g57`
    для GPU ID `0x9093` (нормализуется в `0x9003`), fallback имён IRQ
    `gpu`/`GPU`, `mmu`/`MMU`, `job`/`JOB`, опциональные clock/regulator и
    пропуск devfreq без clock. Штатное питание MFG (power/clock/regulator)
    выполняет вендорный gpufreq, поэтому `rmx3630-load-gpu` перед
    `modprobe panfrost` пишет `power_on` в
    `/proc/gpufreqv2/mfgsys_power_control`;
  - `rmx3630-wifi` — 9 модулей;
  - `rmx3630-bt` — `bt_drv_connac1x.ko` (стоковый MTK Connac Bluetooth
    transport, sha256
    `7992c87d07c741d1623c82d84c36cde2b65eb9744b7be8f0b20c08bb10297343`);
  - `rmx3630-input` — `mtk-kpd.ko`, `mtk-pmic-keys.ko`;
  - `rmx3630-battery` — `rmx3630_battery.ko`;
  - `rmx3630-charge-limit` — `rmx3630_charge_limit.ko`;
  - `rmx3630-modem` — `ccci_md_clk.ko`, `ccci_rtc.ko`, `ccci_ccif.ko`,
    `ccci_dpmaif.ko` (остальные CCCI-модули уже в `rmx3630-audio`);
  - `rmx3630-at-tty` — `rmx3630_at_tty.ko`: виртуальный tty `/dev/ttyRMX0`
    и misc-мост `/dev/rmx_at_bridge` для ModemManager (исходник
    `work/at-tty/rmx3630_at_tty.c`);
  - `rmx3630-poweroff` — `mt6397.ko`, `rtc-mt6397.ko`, `rmx3630_poweroff.ko`
    (минимальный `pm_power_off`-хук: снимает `PWRHOLD` в PMIC; sha256
    `14e0eee7fec4968452519ca83c586729ba40f98b5f5328b09795fc1d21a13d05`).
- `depmod` выполнен, `modprobe --show-depends` проверен для всех модулей.
- Firmware: `/vendor/firmware` (60 файлов Wi-Fi/WMT/BT/FM из стока плюс
  продублированные `wifi.cfg`, `wifi_sigma.cfg`, `txpowerctrl.cfg` из
  `/etc/wifi`), `/odm/firmware/sipa.bin`, `/etc/wifi/` и `/odm/etc/wifi/`
  (`wifi.cfg`, `wifisar.cfg`, `txpowerctrl.cfg`), а также
  `/usr/lib/firmware/regulatory.db` и `regulatory.db.p7s` из
  `wireless-regdb`.

### Загрузочный образ

`boot_a.img` (64 МиБ, sha256
`0fdeb2f8dad9c9fb147436e34b963e53f8b95b3e25f3dcc39eeba9c90432d6ed`):

- Android boot header v4, os_version 12.0.0, os_patch_level 2025-01;
- cmdline: `rdinit=/init panic=10 loglevel=8 ignore_loglevel printk.devkmsg=on`;
- kernel: стоковый gzip (sha256 совпадает со стоком);
- initramfs: lz4, 5 296 120 байт — 96 модулей из `modules.load.display-probe`,
  статический aarch64 busybox 1.1 МБ, `/init` (стадия 1: монтирование
  `/dev/sdc71` ext4, `switch_root` в `/sbin/rmx3630-systemd-wrapper`,
  аварийная перезагрузка через 240 с);
- boot_signature: 4096 нулевых байт;
- AVB hash footer SHA256_RSA2048 на тестовом ключе (тот же ключ
  `cdbb77177f731920bbe0a0f94f84d9038ae0617d`, что у рабочего DroidSpaces
  `boot.img`).

`misc.img` (512 КиБ, sha256
`90ad95d748bdcce2e3582772a50158da43fb2a2ced83a91b328c7e69e96f36ae`):
BCB по смещению 0x800, suffix `_a`, magic BCAB, version 1, nb_slot 2,
slot A = 0xFF (priority 15, tries 7, successful), slot B = 0xFE,
CRC `0x709E0C47`.

### Образ rootfs

`rootfs.img` (4697620480 байт = 4480 МиБ, sha256
`f415da1398132bf38ea95727b7881f7862669fcacf19aea5e6c4f359f6981ca4`):

- ext4, label `rmx3630-arch`, 286720 inode, 1146880 блоков по 4 КиБ;
- занято 100491 inode и 873401 блоков (~3,4 ГиБ), свободно ~1,1 ГиБ;
- собран через `fakeroot` + `mkfs.ext4 -d` (без proot, чтобы не терять файлы
  на больших каталогах); владельцы: root:root по умолчанию, `/home/user` —
  10000:10000, `/var/log/journal` — root:systemd-journal (02755),
  `/var/lib/colord` — colord:colord, `/var/lib/geoclue` — geoclue:geoclue,
  `/usr/lib/dbus-daemon-launch-helper` — root:dbus (04110),
  `/usr/lib/utempter/utempter` — root:utmp (02711),
  `/usr/bin/wall` и `/usr/bin/write` — root:tty (02755);
- setuid-биты сохранены (`sudo`, `su`, `passwd`, `pkexec`, `mount`, `umount`,
  `newgrp`, `chsh`, `chfn`, `gpasswd`, `ksu`, `fusermount3`, `unix_chkpwd`);
- `e2fsck -fn` — чисто (100491 inode, 873401 блоков).
- В образе: `/etc/udev/rules.d/99-rmx3630-hide-stock-volumes.rules`
  (скрывает `sdc4/9/10/18/19/20`), букмарки
  `/home/user/.config/gtk-3.0/bookmarks` и `gtk-4.0/bookmarks`
  (`file:/// 107 GB (root)`), каталоги `Desktop`, `Documents`, `Downloads`,
  `Music`, `Pictures`, `Videos`, `Public`, `Templates`, `Projects` и
  `user-dirs.dirs`/`user-dirs.locale`; `/usr/local/bin/umtprd` 0755
  root:root, `/usr/local/sbin/rmx3630-mtp-service` 0755 root:root,
  `/etc/umtprd/umtprd.conf` 0644 root:root, `/usr/bin/kgx` 0755;
- Power Off guard: `/usr/local/sbin/rmx3630-poweroff-guard` 0755 root:root,
  `/etc/systemd/system/rmx3630-poweroff-guard.service` 0644 root:root,
  `/etc/systemd/system/poweroff.target.d/10-rmx3630-guard.conf` 0644
  root:root и симлинк
  `/etc/systemd/system/poweroff.target.wants/rmx3630-poweroff-guard.service ->
  ../rmx3630-poweroff-guard.service`;
- модемный стек: `/usr/local/bin/md1d` 0755, `/etc/md1d.conf` 0644
  (`root.T=/vendor/etc/mdota`, `root.S=/vendor/etc`, `rpc.enable=1`,
  `rpc.mode=1`, `log.level=1`, без `fs.dump`), `/vendor/etc/mdota` с тремя
  стоковыми generic-файлами `MTK_OPOTA*.mcfopota`/`MTK_OTA.mcfota`,
  `/usr/local/sbin/rmx3630-at-tty-load`,
  `/etc/udev/rules.d/78-mm-rmx3630-at-tty.rules` (ID_MM_DEVICE_PROCESS для
  `ttyRMX0`), `rmx3630_at_tty.ko`; персональные NVRAM/IMEI в образ не
  входят — `rmx3630-modem-prepare` при первом запуске копирует
  `nvdata`/`protect1`/`protect2` только через read-only `ro,noload`.

### Systemd-юниты

Включены:

- `multi-user.target.wants`: `NetworkManager.service`, `sshd.service`,
  `avahi-daemon.service`, `systemd-resolved.service`, `ModemManager.service`,
  `bluetooth.service`, `rmx3630-audio.service`,
  `rmx3630-battery.service`, `rmx3630-charge-limit.service`,
  `rmx3630-gpu.service`, `rmx3630-wifi.service`, `rmx3630-input.service`,
  `rmx3630-softpower.service`, `rmx3630-mtp.service`,
  `rmx3630-poweroff.service`, `rmx3630-modem.service`,
  `rmx3630-at-tty.service`, `rmx3630-bluetooth.service`;
- `sockets.target.wants`: `avahi-daemon.socket`;
- `graphical.target.wants`: `rmx3630-phosh-direct.service`,
  `rmx3630-pulse-sink.service`;
- `poweroff.target.wants`: `rmx3630-poweroff-guard.service`;
- `default.target -> graphical.target`.

`rmx3630-poweroff-guard.service` (`DefaultDependencies=no`, `Type=oneshot`,
`Before=umount.target final.target systemd-poweroff.service`,
`TimeoutStartSec=infinity`) запускает `/usr/local/sbin/rmx3630-poweroff-guard`,
а drop-in `/etc/systemd/system/poweroff.target.d/10-rmx3630-guard.conf` снимает
30-минутный `JobTimeoutSec` у `poweroff.target`. Guard читает бит `CHRDET`
(`0x20`) регистра `CHR_CON0` PMIC через
`/sys/kernel/debug/regmap/10026000.pwrap/registers`, гасит подсветку
`/sys/class/leds/lcd-backlight/brightness` и слушает `KEY_POWER` на
`mtk-pmic-keys`: без заряда сразу выходит и штатное выключение продолжается;
с зарядом ждёт, пока USB отключат (выходит, после чего выключение
завершается и телефон остаётся выключенным) или нажмут кнопку питания
(перезагружает телефон в Phosh).

`rmx3630-phosh-direct.service` запускает
`dbus-run-session -- phoc -v -S -C /etc/phosh/rmx3630-phoc.ini -E /usr/local/bin/rmx3630-phosh-session`
от пользователя `user` с группами `video audio input render` и содержит
`Requires=rmx3630-gpu.service user-runtime-dir@10000.service` и
`After=... user-runtime-dir@10000.service`.

`rmx3630-mtp.service` запускает `/usr/local/sbin/rmx3630-mtp-service`,
который отвязывает UDC, создаёт `functions/ffs.mtp`, монтирует
FunctionFS в `/dev/ffs-mtp`, запускает `umtprd`, ждёт появления
`/dev/ffs-mtp/ep1` и привязывает gadget `rndis.usb0 + ffs.mtp` к
`musb-hdrc`. Обёртка `/sbin/rmx3630-systemd-wrapper` (установлена в
`/usr/bin/rmx3630-systemd-wrapper`) задаёт product `RMX3630` и конфигурацию
`RNDIS + MTP`.

### Модем и Settings

`rmx3630-modem.service` запускает `/usr/local/bin/md1d run`: демон
обслуживает CCCI FS (NVRAM), RPC и AT-канал `/dev/ttyC0`. В `md1d` исправлены
сборка потоковых FSD-запросов (фрагменты с `CCCI_FS_SEND_AGAIN`), разбиение
ответов больше `CCCI_MTU`, `rat_config`/`md_type` в `boot_data`, геометрия
`GETDISKINFO` (`z_total_clusters=13308`) и автоматический `AT+CFUN=1` +
`AT+CPIN?` после готовности MD1. `rmx3630-modem-prepare` загружает CCCI
транспортные модули, создаёт `/dev/ccci_*` и при необходимости копирует
NVRAM-разделы только в режиме `ro,noload`.

`rmx3630-at-tty.service` ждёт маркер `/run/md1d/tty-open`, загружает
`rmx3630_at_tty.ko`, создаёт `/dev/ttyRMX0` и `/dev/rmx_at_bridge` и
передаёт udev-теги `ID_MM_CANDIDATE`/`ID_MM_DEVICE_PROCESS`. `atd` в `md1d`
прозрачно пересылает байты между `/dev/ttyC0` и мостом, поэтому
ModemManager видит обычный tty-порт, а не сырой CCCI-узел. В результате
`mmcli -L` показывает `[MTK1] MTK2`, состояние `registered`, LTE, оператора
и SIM.

`gnome-control-center` запускается через `/usr/local/bin/gnome-control-center`
с `XDG_CURRENT_DESKTOP=GNOME`; в favorites Phosh добавлен
`org.gnome.Settings.desktop`, `99-rmx3630-phosh.gschema.override` и
`99-rmx3630-usb-unmanaged.conf` убирают лишние вкладки/интерфейсы, а
`arch_patch_phosh_threshold.py` патчит порог home-bar в Phosh.

### Звук, Bluetooth, Settings и приложения

Звук: `/usr/share/alsa/ucm2/mt6789mt6366/HiFi.conf` описывает устройство
Speaker и маршрут DL1 → ADDA → LOL/Lineout → Ext_Speaker_Amp (SIA81xx).
PulseAudio при проверке профиля открывает PCM с параметрами по умолчанию,
поэтому до включения UCM-маршрута ASoC возвращает `EINVAL` («no backend DAIs
enabled»). `/usr/local/bin/rmx3630-phosh-session` перед запуском PulseAudio
выполняет `alsaucm -c hw:0 set _verb HiFi set _enadev Speaker`; после этого
PulseAudio находит профиль `HiFi`, создаёт sink
`alsa_output.platform-soc_sound.HiFi__Speaker__sink`, а
`rmx3630-pulse-sink.service` выставляет его по умолчанию и громкость 70%.
При воспроизведении в dmesg включаются `ADDA Playback Enable`, `set_speaker_gain`
и `sia81xx_pa_enable_by_scene: enable = 1`.

Раньше UCM-блок `DisableSequence` при простое выключал `ADDA_DL_CH1 DL1_CH1`,
`ADDA_DL_CH2 DL1_CH2`, `Ext_Speaker_Amp Switch` и `LOL Mux Open`, а PulseAudio
после этого не запускал `EnableSequence` заново, и звук пропадал. В
`HiFi.conf` блок `DisableSequence` удалён: микшерные переключатели остаются
включёнными после idle, а после suspend PulseAudio переоткрывает PCM и снова
включает усилитель SIA81xx.

Bluetooth: `rmx3630-bluetooth.service` загружает `bt_drv_connac1x.ko`, создаёт
`/dev/stpbt`, запускает `/usr/local/lib/rmx3630-bt-bridge.py` (сырой PTY,
чтение из `/dev/stpbt` порциями до 2048 байт) и `btattach -B <pty> -P h4`.
Прошивка MT6789 отвечает на обязательную команду инициализации
`HCI_OP_READ_SYNC_TRAIN_PARAMS` (opcode `0x0c77`) статусом
`Unknown HCI Command`, из-за чего ядро прерывало init; bridge перехватывает
эту команду и локально возвращает успешный Command Complete. После этого
`hci0` регистрируется в BlueZ (`btmgmt info`, `bluetoothctl show`), адаптер
включён, сканирование BLE/BR-EDR работает.

Settings: оба файла `org.gnome.Settings.desktop`
(`/usr/local/share/applications` и `/usr/share/applications`) используют
`DBusActivatable=false` и `Exec=/usr/local/bin/gnome-control-center`; обёртка
выставляет `XDG_CURRENT_DESKTOP=GNOME`. D-Bus-сервис
`/usr/share/dbus-1/services/org.gnome.Settings.service` также запускает
обёртку. Поэтому ярлык Phosh больше не падает с «Application is slow or failed
to start», а GNOME-панели Settings открываются.

Приложения: `org.gnome.Calls.desktop`, `sm.puri.Chatty.desktop` и
`org.gnome.Contacts.desktop` зарегистрированы в Phosh и запускаются из
сетки приложений. Для Chatty в
`/usr/share/glib-2.0/schemas/99-rmx3630-chatty.gschema.override` задан размер
окна `(720, 1600)` (логический экран при scale 1.5), чтобы чат открывался на
всю ширину. Chatty получает SMS от ModemManager; голосовой интерфейс
ModemManager доступен GNOME Calls.

Диалер: Phosh запускается под `dbus-run-session`/`phoc` без активной
logind-сессии, поэтому ModemManager polkit отклонял действия
`org.freedesktop.ModemManager1.Voice`/`Location` с `PolicyKit authorization
failed`, и GNOME Calls показывал `Error.Core.Unauthorized : Policykit auth
failed`. Правило `/etc/polkit-1/rules.d/49-rmx3630-modemmanager.rules` разрешает
пользователю `user` все действия `org.freedesktop.ModemManager1*` (по аналогии
с `49-rmx3630-network.rules` для NetworkManager). Проверено от `user`:
`mmcli -m 0 --location-get` и D-Bus-метод `CallWaitingQuery` выполняются без
`Unauthorized`.

### Power Off при подключённом USB

PMIC MT6366 видит VBUS/заряд (`CHRDET` в `CHR_CON0`), и после снятия
`PWRHOLD` или `PSCI SYSTEM_OFF` при подключённом кабеле перезапускает SoC:
телефон вместо выключения загружается обратно в Phosh. Попытки отключить
детектор заряда через `CHR_CON1=0xff`, очистить `CHRDET` и выполнить
вендорную последовательность (`test_mode=3`: RTC cleanup + TMA key +
`SDN_DLY_ENB` + `PWRHOLD`) не помогли — PMIC восстанавливает `CHR_CON1` и
всё равно перезапускается.

Поэтому выключение при подключённом USB перехватывает
`rmx3630-poweroff-guard.service`: он запускается как `Type=oneshot` с
`Before=umount.target final.target systemd-poweroff.service`, поэтому systemd
не доходит до `systemd-poweroff.service`, пока guard не завершится. Guard
гасит экран и ждёт:

- USB отключён — guard выходит с кодом 0, systemd размонтирует файловые
  системы и вызывает `rmx3630_poweroff`; без VBUS телефон остаётся
  выключенным;
- нажата кнопка питания — guard перезагружает телефон в Phosh через
  `reboot(LINUX_REBOOT_CMD_RESTART)` (с fallback `/usr/bin/reboot -f`).

Без подключённого USB guard сразу выходит и выключение проходит штатно.
Проверено на телефоне: при подключённом USB `systemctl poweroff` гасит экран,
телефон не перезагружается, нажатие кнопки питания возвращает Phosh;
ветка отключения USB проверяется.

## Приложение B: пересборка

Скрипты лежат в `scripts\` (запуск из WSL2 Ubuntu:
`wsl.exe -d Ubuntu -- bash /mnt/a/LinuxRMX3630/scripts/<имя>.sh`):

- `arch_setup_tools.sh`, `arch_extract_stock.sh` — инструменты и распаковка
  стока;
- `arch_build_panfrost_m.sh`, `arch_build_power_modules.sh` — сборка модулей
  Panfrost и battery/charge-limit из OEM-исходников;
- `arch_build_pf61.sh` — сборка бэкпорта Panfrost 6.1 (`work\pf61`) в
  `~/rmx3630-build/out-pf61`; `arch_build_gpufreq_test*.sh` — тестовые модули
  для регистров GPU и вендорного gpufreq;
- `arch_assemble_rootfs.sh`, `arch_install_modules.py` — сборка rootfs и
  установка модулей/firmware/overlay;
- `arch_build_initramfs.sh`, `arch_build_boot.sh`,
  `arch_build_flasher_boot.sh` — initramfs, `boot_a.img` и временный
  `boot_a_flasher.img`;
- `arch_make_misc.py` — `misc.img`;
- `arch_make_rootfs_image2.sh` — финальный `rootfs.img` через fakeroot;
- `arch_package_dist.sh` — копирование образов в `dist\arch\` и `SHA256SUMS`;
- `arch_verify_rootfs_img2.sh`, `arch_verify_rootfs_img3.sh`,
  `arch_verify_boot.sh`, `arch_verify_initramfs.sh` — проверки;
- `arch_phone_ui.sh`, `arch_phone_touch.sh`, `arch_phone_type.sh` — запуск
  GUI-приложений и снимки экрана/ввод через SSH.

`umtp-responder` (MTP-демон) собран из исходников под aarch64:
`make CC=aarch64-linux-gnu-gcc` в `~/rmx3630-build/umtp-responder`
(бинарник `umtprd` ~200 КБ, зависит только от libc), установлен в
`/usr/local/bin/umtprd`.

Overlay-файлы: `arch-overlay\` (`sbin/rmx3630-systemd-wrapper`,
`usr/local/sbin/*`, `usr/local/bin/rmx3630-phosh-session`,
`usr/local/lib/rmx3630-bt-bridge.py`, `usr/local/bin/umtprd`,
`etc/umtprd/umtprd.conf`, `etc/systemd/system/*`,
`etc/udev/rules.d/99-rmx3630-hide-stock-volumes.rules`, `etc/*`,
`usr/share/alsa/ucm2/*`, `usr/share/dbus-1/services/org.gnome.Settings.service`,
`usr/local/share/applications/org.gnome.Settings.desktop`,
`usr/share/applications/org.gnome.Settings.desktop`,
`usr/share/glib-2.0/schemas/99-rmx3630-chatty.gschema.override`,
`initramfs-init`).

## Приложение C: что проверено на устройстве и что осталось

Проверено на реальном RMX3630:

- загрузка стокового ядра с initramfs и обёрткой, SSH/SCP по USB RNDIS и по
  Wi-Fi (`rmx3630.local`/DHCP), вход `user` и `root`;
- Phosh 0.59 (phoc 0.59) на DSI-1 1080x2400 @ 60 Гц, Squeekboard,
  скриншоты через `grim` (1080x2400 PNG);
- Panfrost: `mali-g57 id 0x9093`, `renderD128`/`card1`,
  `GL renderer: Mali-G57 MC2 (Panfrost)` (Mesa 26.3.3), загрузка GPU через
  вендорный gpufreq (`MFGSYS is DBG_POWER_ON`);
- автозапуск `rmx3630-gpu.service`, `rmx3630-phosh-direct.service`,
  `rmx3630-mtp.service`, `avahi-daemon` и `user-runtime-dir@10000` после
  перезагрузки, `systemctl --failed` пуст;
- `resize2fs /dev/sdc71` онлайн: 107 ГиБ, свободно ~103 ГиБ;
- чистый `boot_a.img` в `/dev/sdc34` (sha256 совпадает) — телефон загружается
  с него, `boot_a_flasher.img` больше не используется;
- батарея/UPower отображаются в Phosh (85%), `rmx3630-charge-limit` активен;
- Wi-Fi: `wlan0` UP, DHCP, сканирование сетей и подключение работают; в
  журнале `wifi_sigma.cfg OK`, `txpowerctrl.cfg OK`, `wlanProbe: probe success`,
  без `hw_rst`; NTP синхронизирует время;
- модем: `ATI`/`AT+CGMM`/`AT+CGMR` отвечают (`MTK2`,
  `MOLY.LR13.R2.TC16.PR1.SP.V1.P33`), `AT+CFUN=1`, `AT+CPIN?` → `READY`,
  `AT+COPS?` → `MegaFon RUS`, `AT+CREG?`/`+CGREG?`/`+CEREG?` → `0,1`,
  `AT+CSQ` → `8`, ModemManager создаёт `Modem/0 [MTK1] MTK2` в состоянии
  `registered`, access tech `lte`, signal 40%, NetworkManager показывает
  `ttyRMX0 gsm`;
- после `systemctl reboot` автоматически поднимаются `rmx3630-modem`,
  `rmx3630-at-tty`, `ModemManager`, Phosh, Wi-Fi, `rmx3630-bluetooth` и
  звуковой UCM-маршрут; `mmcli -L` снова видит модем; `rmx3630_poweroff`
  регистрирует `pm_power_off` в dmesg;
- скриншоты Phosh подтверждают открытые панели Settings: «Мобильная сеть»
  (MegaFon RUS, 2G/3G/4G, APN, SIM Lock, Modem Details), Wi-Fi (одна панель,
  подключённая сеть и список сетей), Bluetooth (адаптер `rmx3630`), Sound
  («Internal speaker - Built-in Audio»); Settings открывается нажатием иконки
  в сетке Phosh;
- `systemctl reboot` проверен; Power Off без USB полностью выключает телефон;
  при подключённом USB `systemctl poweroff` запускает
  `rmx3630-poweroff-guard`, экран гаснет, телефон не перезагружается, а
  нажатие кнопки питания возвращает Phosh; ветка отключения USB проверяется;
- терминал Console (`gnome-console`) виден в сетке Phosh, запускается и
  показывает приглашение `[user@rmx3630 ~]$`;
- Files показывает домашние папки и букмарк «107 GB (root)», шесть мелких
  стоковых томов скрыты (`UDISKS_IGNORE`);
- MTP: Windows видит `RMX3630` → `Internal storage`, копирование файлов в
  обе стороны проверено (файл в `/home/user` с владельцем 10000:10000);
- `rmx3630-audio` active; PulseAudio загружает UCM-профиль HiFi и sink
  `alsa_output.platform-soc_sound.HiFi__Speaker__sink`; воспроизведение
  (speaker-test через PulseAudio) запускает `ADDA Playback Enable` и
  `sia81xx_pa_enable_by_scene: enable = 1`, `rmx3630-pulse-sink` выставляет
  sink по умолчанию; после удаления UCM `DisableSequence` переключатели
  `ADDA_DL_CH1 DL1_CH1` и `Ext_Speaker_Amp Switch` остаются включёнными после
  idle, а после suspend PulseAudio переоткрывает PCM и снова включает
  усилитель; маршрут на встроенный динамик включён, звук проверен программно
  (на слух не проверялся);
- Bluetooth: `btmgmt info`/`bluetoothctl show` показывают `hci0` (адрес
  `00:00:46:67:61:01`, powered), `btmgmt find` находит BLE и BR/EDR
  устройства; сервис `rmx3630-bluetooth.service` активен после перезагрузки;
- GNOME Calls 51.1, Chatty 0.8.9 и Contacts 51.0 запускаются из сетки
  приложений Phosh; Chatty показывает входящее SMS от MegaInfo, Calls
  открывает циферблат и вкладку Recent;
- часы без RTC при старте сбиты; после поднятия Wi-Fi время
  синхронизируется через `systemd-timesyncd`;
- на тестовом телефоне дополнительно установлены `fastfetch`, `yyjson`,
  `firefox`, `base-devel` (`gcc`, `make`, `autoconf`, `automake`, `pkgconf`),
  `go`, `gdb` и другие инструменты разработки (в образ не входят, поэтому
  на телефоне 686 пакетов против 651 в образе).

Офлайн-проверки (актуальны для `dist\arch\`):

- `rootfs.img`: `e2fsck -fn` без ошибок (100491 inode, 873401 блок),
  `panfrost.ko` в образе совпадает с `ebc861bf...`, `rmx3630-load-gpu`
  содержит `power_on`, UCM `platform-soc_sound` на месте; присутствуют
  guard-скрипт `/usr/local/sbin/rmx3630-poweroff-guard` 0755 root:root,
  юнит `rmx3630-poweroff-guard.service` 0644, drop-in
  `poweroff.target.d/10-rmx3630-guard.conf` 0644, симлинк в
  `poweroff.target.wants` и минимальный `rmx3630_poweroff.ko` (sha256
  `14e0eee7...`, без экспериментальных строк `CHR_CON`/`test_mode`);
  конфиги Wi-Fi в `/vendor/firmware`, `regulatory.db`, `/usr/bin/kgx`,
  `umtprd`, `rmx3630-mtp-service`, `umtprd.conf`, udev-правило, букмарки
  (0600, uid 10000), `Requires`/`After` на `user-runtime-dir@10000` в юните
  Phosh, включённые `avahi-daemon`, `rmx3630-mtp`, `rmx3630-modem`,
  `rmx3630-at-tty`, `rmx3630-bluetooth`, `ModemManager`; `md1d` совпадает с
  финальной сборкой (`fd0badb4...`), `/etc/md1d.conf` без `fs.dump`,
  `/vendor/etc/mdota` содержит 3 generic-файла, `rmx3630_at_tty.ko`,
  `rmx3630-modem` и `rmx3630-bt/bt_drv_connac1x.ko` модули на месте, а
  `/var/lib/md1_*` и `/var/log/md1` в образе отсутствуют (NVRAM не
  поставляется); в образе также есть `chatty`, `gnome-calls`,
  `gnome-contacts`, исправленные desktop-файлы Settings, D-Bus-сервис
  Settings, `rmx3630-bt-bridge.py`, `99-rmx3630-chatty.gschema.override`,
  `rmx3630-phosh-session` с применением UCM перед PulseAudio, polkit-правило
  `/etc/polkit-1/rules.d/49-rmx3630-modemmanager.rules` и `HiFi.conf` без
  `DisableSequence`;
- `boot_a.img`: заголовок v4, kernel sha256 совпадает со стоком, initramfs
  lz4, 96 модулей и `/init` на месте;
- `misc.img`: BCB с корректным CRC и слотом A;
- `SHA256SUMS` проверен после копирования в `dist\arch\`.

Что осталось сделать:

- поднять GPU-частоту выше OPP 44 (390 МГц) через `gpufreq_commit`;
- починить/синхронизировать RTC (пока время берётся по NTP);
- убрать отладочную telnet-shell на TCP 23 из
  `/sbin/rmx3630-systemd-wrapper` перед повседневным использованием;
- проверить переподключение MTP после физического отключения кабеля
  (`loop_on_disconnect=1` в `umtprd.conf`);
- датчики движения/авто-поворот (в ядре доступны только AUXADC-каналы);
- проверить голосовые звонки (звук earpiece/микрофон) и передачу данных LTE
  (APN/маршрутизация); сейчас проверены регистрация LTE, SMS-приём, запуск
  звонилки и авторизация `Voice`/`Location` в ModemManager;
- добавить UCM-устройства для микрофона/гарнитуры (сейчас только Speaker);
- проверить ветку отключения USB у `rmx3630-poweroff-guard` и фактическое
  выключение на финальном образе (перезагрузка и ветка кнопки питания уже
  проверены).
