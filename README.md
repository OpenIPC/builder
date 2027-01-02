![OpenIPC logo][logo]

## OpenIPC Builder
_(based on Buildroot)_

[![Telegram](https://raw.githubusercontent.com/OpenIPC/.github/refs/heads/main/assets/telegram-button.svg)][telegram]

### Specialized features

- Tweaker for automatically configuring devices according to profile (gpio, wifi, etc).
- Specialized _[storage location](https://github.com/OpenIPC/builder/releases/tag/latest)_ for customized firmware for well-known devices.
- QR code recognition to automatically _[connect to WiFi](https://openipc.org/tools/qr-code-generator)_ on your home network.


### List of known and supported devices

```
Amcrest IP4M-1026E       S3L          OV4689    -                NOR_32M   testing, video-ok, ircut-ok, day/night-ok
anbiux A8B-3MP           XM530AI      SC3335    ATBM603X_USB     NOR_8M    in progress
Anjoy MC-D80             SSC359G      GC5623x2  -                NOR_16M   testing, video-ok (stacked or panorama), day/night and lamp untested (OpenIPC/majestic#494)
Anjoy MC-L12D2           SSC377D      IMX335    -                NOR_16M   testing, video-ok, zoom/focus-ok (pelco-xm ttyS2), af-pending (OpenIPC/majestic#373)
Anjoy MC-L18             SSC30KQ      GC5603    -                NOR_16M   video-ok, no ir-cut or lamp (starlight, fixed lens) (OpenIPC/firmware#3210)
Anjoy MC800S             SSC338Q      IMX415    -                NOR_16M   testing, video-ok, pan/tilt-ok, zoom/focus/af-ok (anjoy ttyS2), day/night untested (OpenIPC/firmware#2982)
Anxinshi ASRIH698T       HI3516DV100  IMX291    -                NOR_8M    video-ok, pan/tilt-ok (pelco-d UART1), zoom/focus-no
Aoni EP01J05             T31L         ?         RTL8188FU_USB    NOR_16M   new
APPIX SC03-W             AK3918EV300L SC1346x2  ATBM603X_USB     NOR_8M    testing, video-ok (lower lens; upper not streamed), pan/tilt-ok (gpiostep), day/night-ok, ir-ok, wifi-ok (OpenIPC/majestic#380)
Azarton C1               T20X         JXF23     RTL8189FS_SDIO   NOR_16M   done
Azarton C1               T31X         GC2053    RTL8189FS_SDIO   NOR_16M   done
Babysense See HD IP206   SSC333       GC2053    RTL8188FU_USB    NOR_16M   done
Baolian 11R6W25-HX20Y    HI3518EV200  JXH65     MT7601U_USB      NOR_8M    testing, zoom/focus lens, pan/tilt (pelco-d RS-485 UART1) (OpenIPC/firmware#2675)
Botslab C213             T23N         SC3332    ATBM6012B_USB    NOR_8M    **INIT** - frozen
CCDCAM IM50Q01           SSC377QE     IMX335    -                NOR_16M   done
ChinaTelecom DS-YTJ5301  SSC30KD      GC2053    RTL8188FU_USB    NOR_16M   video-ok, wifi-no, motors-no
ChinaTelecom Y4H-50      T31L         ?         ?                NOR_16M   new
Chuangmi IPC017          SSC323       GC2053    MT7601U_USB      NOR_16M   video-yes, wifi-yes, ir-yes (vendor U-Boot)
CMCC HDC-51 A5-V12       T21N         SC2235    RTL8189FTV_SDIO  NOR_16M   done
CMCC HDC-51 A6-V10       T31L         JXF37     RTL8188FU_USB    NOR_16M   done
CMCC HDC-51 A6-V11       T31L         SC2332    RTL8188FU_USB    NOR_16M   done
Cootli CAMV0103          GK7202V300   SC223A    SSV6355_USB      NOR_8M    in progress
CP Plus CP-UNC-TA21L2C   GK7205V200   SC223A    -                NOR_16M   video-ok, ir-cut-no, audio-no
Emax Wyvern Link         SSC338Q      IMX415/335                 NOR_16M   done
Escam QF002              HI3518EV100  JXH22     RTL8188EU_USB    NOR_8M    testing, video-ok, wifi-ok, ethernet-ok, pan/tilt-ok
EYEPLUS AJ-GK7102C       GK7102C_A    OV9732    RDA5995_USB      NOR_8M    video-ok, wifi-ok, pan/tilt-ok, mic-ok, speaker-ok, day/night-ok (OpenIPC/firmware#3255)
Escam QF518              XM550        SC5332    ATBM603X_USB     NOR_8M    testing, video-ok, ircut-ok, irled-ok, speaker-ok, mic-ok, pan/tilt-ok, ethernet-ok
Foscam X5                SSC337DE     GC4653    RTL8188FU_USB    NOR_16M   done
GARUS GSL-5030X-30AP-NM  HI3516EV200  SC2315E?  -                NOR_8M    done
G.Craftsman GCA50        T31ZX        GC4653    -                NOR_16M   done
Ginzzu HK-428W           FH8856V100   JXK05     MT7601U_USB      NOR       testing, video-ok (OpenIPC/firmware#3269), wifi untested with this profile (OpenIPC/firmware#3270)
EC37-T11                 T20L         SC2232    RTL8188FU_USB    MOR_16M   in progress
H3C TC2101               SSC337       JXQ03     RTL8188FU_USB    NOR_16M   done
HB-WIFI-Z6 v1.2          T10          JXH62     RTL8188EU_USB    NOR_8M    in progress
HeimVision HM202         SSC325       GC2063    RTL8188FU_USB    NOR_8M    video-ok, wifi-ok, ir-ok, pan/tilt-ok (74HC595)
HeimVision PE3020-W      AK3918EV300  JXF37     RTL8188FU_USB    NOR_8M    testing: flash boot ok, RTSP main + sub streams (hardware, #234), ircut GPIO 42 night / 41 day, photocell on AIN0 for day/night
iFlytek XFP301-M         T31ZX        JXQ03     RTL8188FU_USB    NOR_16    research
Imilab EC3 CMSXJ25A      SSC325       GC2053    MT7603UN_?       NOR_16M   in progress
Dahua IPC-HFW1230SP-V2   SSC335DE     GC2053                     NOR_16M   done
Dahua IPC-HFW4431R-Z     HI3516DV100  OV4689    -                NOR_16M   testing, this image booted (owner): video-ok, ethernet-ok, zoom/focus/af-ok (MS41909 SPI); ircut-ok, irled-ok on stock OpenIPC
Imou IPC-C22E-S2-v2      SSC335DE     GC2053    RTL8188FU_USB    NOR_16M   done
Imou IPC-C22EN (Cue 2)   HI3516EV200  SC2235    RTL8188FU_USB    NOR_8M    in progress
Imou IPC-C22EP-S2        SSC325DE     SC2239    RTL8188FU_USB    NAND      testing stage 1
Imou IPC-C22EP-S2 ?      SSC325DE     SC2335    RTL8188FU_USB    NAND      wait sensor driver
Imou IPC-С22СP           SSC325       SC2239    RTL8188FU_USB    NOR_8M    in progress
Jienuo JN-107AR-E-WIFI   T31X         SC5235    RTL8733BU_USB    NOR_16M   done
Jooan A6M-U              T23N         SC1346    ATBM6012B_USB    NOR_8M    **INIT** - in progress
Jooan A6M-U vB           T23N         SC1A4T    ATBM6012B_USB    NOR_8M    **INIT** - in progress
Jooan Q3R-U              T23N         SC1346    ATBM6012B_USB    NOR_8M    **INIT** - in progress
JORTAN A03AK2H1N         AK3918EV200  SC1345    RDA5995_USB      NOR_8M    testing, this image untested on the camera; stock OpenIPC on it: video-ok, wifi-ok, day/night-ok, audio-ok; pan/tilt by gpiostep-ctl only (OpenIPC/majestic#469)
JRS P08GM1SXN            GM8135S      SC1045    MT7601U_USB      NOR_8M    this image untested on the camera; an older local build on one camera: video-ok (mirrored), wifi-ok, ethernet-ok, pan/tilt-ok, audio-no, day/night off (vendor U-Boot)
JVS INGT10 GQS60EP       T10A         OV9750    -                NOR_8M    done
Juan 5523-W6-Q           AK3918AV100X SC3336    AIC8800D80_USB   NOR_8M    testing, video-ok, wifi-ok, pan/tilt-ok (gpiostep), day/night-ok, ir-ok, audio-ok, sd-ok
Lenovo Snowman 1080P     HI3518EV200  SC2035    RTL8188EUS_USB   NOR_16M   in progress, LightSensor-no
LookCam V3089-V2         AK3918EV200  JXH63P    RTL8188FU_USB    NOR_8M    testing, video-ok, wifi-ok, softap-ok, irled-ok, day/night-ok, audio-ok, battery-ok (also NOR_16M ultimate)
LSC 3215672              T23N         SC2331    ATBM6012B_USB    NOR_8M    **INIT** - progress
MBK-IP4510A              RV1109       IMX335    -                eMMC      testing: stock-web-UI FLS upgrade-ok,video-ok; ircut-ok; irled-ok; audio-ok; sd-ok; zoom-no, af-no
Meari Speed 6S           SSC333       JXF37     RTL8188FU_USB    NOR_16M   video-yes, wifi-yes, motors-no
Mercury MS200C           SSC325       GC2053    RTL8188FU_USB    NOR_16M   done
Mercury MIPC251-4 V2.0   SSC325       SC2231    -                NOR_8M    testing, video-ok, pan/tilt-ok, day/night-ok, audio-ok, sdcard-ok (OpenIPC/sensors#18)
Misecu XM-63-AI-50W      XM550        SC5332    ATBM603X_USB     NOR_8M    testing, video-ok, wifi-ok (several-day owner test), ircut-ok, irled-ok, day/night-ok (exposure), speaker-ok, mic-ok
Movols MO-805P           T40N         GC4653    -                NOR_8M    in progress, if NAND replaced to NOR
Movols MO-805P           T40N         GC4653    -                NAND      in progress
Night Owl WCM-PWNVR20W-BU HI3518EV200  SC2135    RTL8188EUS_USB   NOR_8M    testing, video-ok, wifi-ok (several-day owner test), ircut-ok, irled-ok, audio-ok, lightsensor-ok
OpenIPC AIO Mario        SSC338Q      IMX335    RTL8812AU_USB    NOR_16M   done
OpenIPC AIO Thinker      SSC338Q      IMX335                     NOR_16M   done
OpenIPC AIO UltraSight   SSC338Q      IMX415    RTL8812AU_USB    NOR_16M   done
OpenIPC URLLC            SSC338Q                                 NOR_16M   done
Qtech QVC-IPC-136W       HI3518EV200  OV9732    RTL8188EU_USB    NOR_16M   done
Reolink E1 Pro           NT98566      GC5603    AIC8800D80_USB   NAND      testing, video-ok, wifi-ok, eth-ok
Reolink E340/E1 Zoom     NT98566      OS05A10   RTL8812CU_USB    NAND      testing
Rostelecom IPC8232SWC-WE HI3516EV300  SP2305    RTL8188FU_USB    NAND      done
RunCam WiFiLink          SSC338Q      IMX415                     NOR_16M   done
RVi-1NCMW2028 (2.8)      HI3516EV300  SC2330    RTL8188FU_USB    NAND      testing
SIP K662C6S              HI3516CV610  IMX662    -                NOR_16M   testing, video from source driver, ir-cut untested
Smartwares CIP-37210     HI3518EV200  OV9732    RTL8188FU_USB    NOR_16M   done
Smartwares CIP-37210AT   T21N         JXF37     RTL8188FU_USB    NOR_16M   done
Smitch 360 PTZ           HI3518EV300  JXF23     RTL8188FU_USB    NOR_16M   video-yes, wifi-yes, motors-no
SpezVision SVI-252B K202 HI3516CV200  IMX323    -                NOR_8M    done
Switcam HS303 v1         HI3518EV200  JXF22     RTL8188FU_USB    NOR_16M   done
Switcam HS303 v2         HI3518EV200  OV9732    RTL8188EU_USB    NOR_16M   done
Tenda CP3 V2.2           FH8626V100   GC2083    RTL8188FU_USB    NOR_8M    untested (kernel 7.3, pins from OpenIPC/linux#366)
Tiandy TC-C321N          GK7205V200   OS02G10   -                NOR_8M    done
Tiandy TC-C321N v2       SSC337       SC2336P   -                NOR_8M    done
Tiandy TC-C32QN          GK7205V210   OS02G10   -                NOR_8M    done
TP-Link Kasa KC110       HI3518EV200  OV2735    RTL8188FU_USB    NOR_16M   ptz-yes, video-WIP (pending majestic MIPI fix)
TP-Link Tapo C110 v1     SSC335       SC3335    ATBM6032i_USB    NOR_8M    done
TP-Link Tapo C110 v1     SSC337       SC3335    SSW101B_USB      NOR_8M    done
TP-Link Tapo C110 v2     SSC333       SC3338    SSW101B_USB      NOR_8M    done
TP-Link Tapo C110 v26    SSC333       ?         ?                NOR_?     done
TP-Link Tapo C210 v2     SSC333       SC3338    SSW101B_USB      NOR_8M    done
TP-Link Tapo C120        SSC377       SC430AI   RTL8188FU_USB    NOR_16M   testing
TP-Link Tapo C310 v1     SSC325       SC3335    RTL8192EU_USB    NOR_8M    in progress
TP-Link Tapo C310 v2.20  SSC335       SC3338    RTL8192EU_USB    NOR_8M    testing
TP-Link Tapo TC60 V5     T23N                   WQ9001_?         NOR_8M    **INIT** - frozen
TP-Link Tapo TC70 V3     T31L         SC2336    RTL8188FU_USB    NOR_8M    done
Trassir TR-D4121IR1 v2   HI3516CV200  AR0237    -                NOR_16M   done
Trassir TR-W2C1 v1       SSC325       GC2053    MT7601U_USB      NOR_16M   done
Trassir TR-W2C1 v2       SSC335       GC2053    MT7601U_USB      NOR_16M   done
Tuya GV7630-T31-PTZ      T31L         SC2336    ATBM6012B_USB    NOR_8M    in progress
Tuya F1602-D2            FH8852V200   MIS4001   RTL8733BU_USB    NOR_8M    testing, video-ok, wifi-ok, audio-ok (two-way), day/night-ok (SADC), ir-ok, pan/tilt-ok (gpiostep), sdcard-ok (1-bit, fh_mci.buswidth=1)
Umea QC012               GK7102C_A    MIS2003   RDA5995_USB      MOR_8M    wip
Uniview C1L-2WN-G        SSC335DE     OS02G10   RTL8188FU_USB    NOR_16M   done
Vixand IPC-1             GK7205V200   none      EC200N_USB       NOR_8M    frozen
Vixand IPH-5-4G          GK7205V200   SC2239    EC200N_USB       NOR_8M    frozen
Vixand IVG-G3S           GK7205V210   IMX307    -                NOR_16M   in progress
Vixand IVG-G4F-A         GK7205V210   SC223A    -                NOR_16M   in progress
Vixand IVG-G4F-A-W       GK7205V210   SC223A    ATBM6032i_USB    NOR_16M   w/ext wifi board
Vixand IVG-G4H           GK7205V210   MIS2008   -                NOR_16M   done
Vixand IVG-G6S           GK7205V300   IMX335    -                NOR_16M   done
Vixand IVG-G6S-W         GK7205V300   IMX335    ATBM6032i_USB    NOR_16M   w/ext wifi board
VStarcam C43S(B)         SSC333       JXF37     MT7601U_USB      NOR_16M   in progress
VStarcam CS55            T31N         GC2053    RTL8188FU_USB    NOR_16M   in progress
VStarcam C8622           T23N         GC1084    AIC8800DC_USB    NOR_8M    testing, video-ok, ir-ok, speaker-ok, wifi-ok, sd - in progress, ptz/ircut - in progress (gc6153)
XiongMai 85H50AI         HI3516EV300  IMX335    -                NOR_16M   testing, motorized zoom+focus (pelco-xm)
XiongMai HI3516D_N81820  HI3516DV100  IMX291    -                NOR_16M   testing, motorized zoom+focus (ms41908 SPI)
XiongMai IPC_G6S 20X     GK7205V300   IMX335    -                NOR_16M   untested, 20x zoom+focus (pelco-xm), board of Vixand IVG-G6S
XiongMai IPG-N2-WE2      NT98566      2xSC223A  XM713G_USB       NOR_8M    testing, both lenses + panorama video-ok (OpenIPC/majestic#501), pan/tilt, this image untested
XiongMai IPG-N4C-WQ2     NT98566      2xSC2336  XM713G_USB       NOR_8M    testing, both lenses video-ok, wifi-ok, audio-ok, ircut+lamps-ok, pan/tilt-ok; runs from flash as a hand-made image, this build untested
XiongMai IVG-N8S         NT98566      IMX415    -                NOR_16M   testing, 4-lane video-ok (OpenIPC/majestic#390), this image untested
XiongMai JZC-N51813L     HI3518CV100  AR0130    -                NOR_16M   testing, 18x zoom+focus (visca lens MCU)
XiongMai XM72050200      GK7201V200   SC2336    RTL8733BU_USB    NOR_16M   done
XiongMai 7201V2_02M10    GK7201V200   SP2308    RTL8733BU_USB    NOR_16M   done, sold as JN-107AR-D-WIFI
VStarcam C23S            HI3518EV200  OV2710    MT7601U_USB      NOR_16M   testing, video-ok, pan coils held off (pins known), tilt-no, ircut-ok, IR LEDs not switched by any SoC pin, local switch did not fire on the one unit checked (#255)
VStarcam C8892WIP        HI3518EV200  AR0237    MT7601U_USB      NOR_16M   done
VStarcam C8896WIP        GK7102C_A    GC2033    RTL8189ES_SDIO   NOR_8M    wip
Wansview Q5 1080p        T21Z         OV2735B   RTL8188FU_USB    NOR_16M   done, video-ok, wifi-ok, pan/tilt-ok (gpio), day/night-ok, ir-ok, audio-ok
Wansview Q5 (MT7601U)    T21N         OV2735B   MT7601U_USB      NOR_16M   testing, video-ok, wifi-ok, pan/tilt-ok (gpio, tilt inverted), day/night-ok, ir-ok, audio-ok, status-led-ok
Wansview Q5 2K           T31L         SC2336    ATBM6031_SDIO    NOR_8M    done
Wyze V3 (WYZEC3B)        T31X         GC2053    RTL8189FS_SDIO   NOR_16M   done
X-06S v2.2               T21          JXH62     RTL8188FU_USB    NOR_8M    in progress
Xiaomi MJSXJ02HL         HI3518EV300  JXF22     RTL8189FS_SDIO   NOR_16M   preparation
Xiaomi MJSXJ03HL         T31N         JXQ03     RTL8189FS_SDIO   NOR_16M   done
Xiaomi MJSXJ03HL         T31N         JXQ03P    RTL8189FS_SDIO   NOR_16M   done
Xiaomi MJSXJ05HL         T31L         GC2053    ATBM6031_SDIO    NOR_16M   preparation
XVI ISI-2010C            T31N         GC2053    -                NOR_8M    done
Yeskamo NK02             HI3518EV200  SC2135    RTL8188EU_USB    NOR_8M    done, long first boot
Yoton WS03               AK3918AV130  SC3B2AQ?  ATBM6132_USB     NOR_8M    testing: RAM boot only, wifi-ok (OpenIPC/firmware#2962), no sensor driver yet
YuanCam DGK-423403       HI3518EV300  JXH62     RTL8188FU_USB    NOR_8M    research
Yoosee SC-B3             FH8626V200   SC2336    RTL8188FU_USB    NOR_8M    testing, image not booted yet; run by hand from RAM: video-ok, wifi-ok, audio-ok, day/night-ok (SADC), pan/tilt-ok (gpiostep) (OpenIPC/firmware#3149)
Zenointel SD-2N-4G       GK7205V510   MIS2009   EC200A_USB       NAND      done, pan/tilt (gpiostep), IR + white lamps
ZMODO ZP-IBH15-S         HI3518CV100  JXH22     -                NOR_16M   testing, video-ok and ircut-ok by hand on stock-OpenIPC (owner), this image untested
ZTE K540                 T31X         SC4336    ATBM6012B_USB    NOR_16M   done
ZTE K543                 SSC337DE     SC401AI   MT7601U_USB      NOR_16M   done
ZTE K545                 T31X         SC4336    ATBM6012B_USB    NOR_16M   done
4G Camera XG521 V1.2     GK7202V300   GC1054    EC800E-CN_USB    NOR_8M    done
XM IPG-G3-WR             GK7202V300   JXH63     ATBM60321S_USB   NOR_8M    done
XM G2-WR-V (TFT robot)   GK7201V300   JXH63P    SSV6020_SDIO     NOR_8M    in progress, untested on hardware: LCD via openipc-spilcd, pan/tilt and IR-cut via mx2208a (motors)
XM IPC-RM1-BLK7202V3     GK7202V300   SC223A    SV6115C/8188EUS  NOR_8M    video-yes, wifi-yes (ssv6x5x#1), pan/tilt-yes, ir+audio untested
XM IPC-RM1-BLK562        NT98566      SC501AI   ATBM6062_USB     NOR_16M   testing: video-ok, wifi-ok, ircut+lamps and pan/tilt pins confirmed, no photocell, automatic day/night not set up
XM X2-WQ-BL              XM530V200    ?         SSV6355_USB      NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware
XM X4C-WQ-BL             XM530V200    SC2336P   SV6115C_USB      NOR_8M    video-yes (1080p), wifi-yes (ssv6x5x#1), ir+audio+sd-yes, pan/tilt-yes (gpiostep, calibrated), day/night manual
XM X2-WQ2                XM530V200    ?         XM713G_USB       NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware
XM X4-WEQ                XM530V200    ?         SSV6158M_SDIO    NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware
XM X2S-WR-BL             XM530V200    ?         SSV6158M_SDIO    NOR_8M    wifi+sd-yes (clock phase 0), pan/tilt-yes (gpiostep), SC2336 (autodetected), 64 MB RAM
XM X6C-WEQ               XM530V200    2xSC2336P ATBM6012B_USB    NOR_8M    new, untested on hardware
XM X6C-WEQ SV6355        XM530V200    2xSC2331  SV6355_USB       NOR_8M    confirmed on hardware (openxiongmai#177): both lenses, wifi, day/night, pan/tilt
XM X6-WEQ                XM530V200    ?         SSV6020_SDIO     NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware
XM IPG-X6-WEQ2           XM530V200    MIS2009x3 SSV6020_SDIO     NOR_8M    testing, video-ok (fixed lens and one of the two moving ones at a time), wifi scan-ok (clock phase 0), ir+audio+sd-ok, pan/tilt-ok (gpiostep, calibrated)
XM X3-WQ-B               XM533        ?         SSV6020_SDIO     NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware, pan/tilt via open_motor
XM X6E-WEQ               XM535D1      ?         ATBM6012B_USB    NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware
XM 85X40                 XM530V200    ?         -                NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware; 64 MB RAM: no video expected until OpenIPC/firmware#3226 (unmerged) lands
XM X4-WQ2                XM530V200    ?         XM713G_USB       NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware
XM X2-WQ                 XM530V200    ?         XM713G_USB       NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware; 64 MB RAM: no video expected until OpenIPC/firmware#3226 (unmerged) lands
XM X2-WQ-M               XM530V200    ?         XM713G_USB       NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware; 64 MB RAM: no video expected until OpenIPC/firmware#3226 (unmerged) lands
XM X2-WR                 XM530V200    ?         XM713G_USB       NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware; 64 MB RAM: no video expected until OpenIPC/firmware#3226 (unmerged) lands
XM X3-WR-BL              XM530V200    ?         SSV6158M_SDIO    NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware; 64 MB RAM: no video expected until OpenIPC/firmware#3226 (unmerged) lands
XM K80XV40               XM530V200    ?         ATBM6012B_USB    NOR_16M   new, sensor not named by the stock firmware (autodetected), untested on hardware
XM IPG-X2C-WR            XM533        ?         SSV6256P_SDIO    NOR_8M    new, sensor not named by the stock firmware (autodetected), untested on hardware; ssv615x-openipc untested on SDIO; 64 MB RAM: no video expected until OpenIPC/firmware#3226 (unmerged) lands
oQo ICF001 Tivi          AK3918AV100N MIS5001   RTL8733BU_USB    NOR_8M    done
```


### Compatibility and clones

Many devices sold in online stores are clones of original devices or, more often, devices adapted for the local national market.

```
Model names                            Our firmware

Dahua IPC-HFW1230SP-V3          =>     Dahua IPC-HFW1230SP-V2
Dahua IPC-C22C-LC               =>     Imou IPC-С22CP
Dahua IPC-HFW5431R-Z            =>     Dahua IPC-HFW4431R-Z
Ginzzu HK-429W                  =>     Ginzzu HK-428W
Ginzzu HK-840W                  =>     Ginzzu HK-428W
Ginzzu HK-841W                  =>     Ginzzu HK-428W
Heimlink HM202                  =>     HeimVision HM202
HeimVision HM202A               =>     HeimVision HM202
Imou IPC-С22EP-A                =>     Imou IPC-С22CP
Imou IPC-F22AP                  =>     Imou IPC-С22CP
Switcam HS303 v3                =>     Qtech QVC-IPC-136W
Tiandy TC-C320N                 =>     Tiandy TC-C321N
Tiandy TC-C320N v2              =>     Tiandy TC-C321N v2
TP-Link Tapo C110 v2.20         =>     TP-Link Tapo C110 v2
TP-Link Tapo C200 v3.00         =>     TP-Link Tapo TC70 V3
Rostelecom IPC8232SWC-WE-B      =>     Uniview C1L-2WN-G
Rostelecom IPC C22E-S2 v2       =>     Imou IPC-C22E-S2-v2
Uniview C1L-2WN-G-RU            =>     Rostelecom IPC8232SWC-WE
```


### Device setup

#### WiFi Settings
Run these commands and enjoy:
```
fw_setenv wlanssid 'OpenIPC'
fw_setenv wlanpass 'mypassword'
reboot
```


### Requirements for registration of new devices

When adding new devices, please follow a few simple rules. 
The list of files to be added should be minimal, try not to store binary files, remember that all common files 
and configurations should be stored in the [firmware](https://github.com/openipc/firmware) repository. 
However, some list of files must be required.

```
processor_flavor_vendor-model-version/br-ext-chip-sigmastar/configs/processor_flavor_vendor-model-version_defconfig
processor_flavor_vendor-model-version/general/overlay/usr/share/openipc/customizer.sh
processor_flavor_vendor-model-version/general/scripts/excludes/processor_flavor.list
```

The file names contain variables with option names - **flavor, model, processor, vendor, version**

- flavor - firmware direction in the openipc system, by default try to use "lite" as much as possible
- model - official model name from the main device manufacturer
- processor - official name of the processor in the OpenIPC [structure](https://openipc.org/supported-hardware/full-list)
- vendor - the name of the official equipment manufacturer; if there are several of them, a [description](https://github.com/OpenIPC/builder/tree/master#compatibility-and-clones) is created
- version - usually this is an addition to the model, version or revision of hardware differences

### Preparing and using the project

```
sudo apt-get update -y
sudo apt-get install -y automake autotools-dev bc build-essential curl fzf git libtool rsync \
  unzip mc tree python-is-python3
git clone https://github.com/openipc/builder.git
cd builder
./builder.sh
```

### Create firmware with built-in credentials
- Usage: `repack.sh [uboot] [firmware] [ssid] [pass]`
```
sh repack.sh ssc337de ssc337de_ultimate_foscam-x5-nor router password
```

### Existing problems

- On some devices NOR flash 8M is small, and the WiFi driver is very large and the QR scanner currently does not fit into the firmware

### Additional information

- https://github.com/OpenIPC/wiki/blob/master/en/guide-supported-devices.md

### Technical support and donations

Please **_[support our project](https://openipc.org/support-open-source)_** with donations or orders for development or maintenance. Thank you!

<p align="center">
<a href="https://opencollective.com/openipc/contribute/backer-14335/checkout" target="_blank"><img src="https://opencollective.com/webpack/donate/button@2x.png?color=blue" width="250" alt="Open Collective donate button"></a>
</p>

[firmware]: https://github.com/openipc/firmware
[logo]: https://raw.githubusercontent.com/OpenIPC/.github/refs/heads/main/assets/openipc-logo-black.svg
[mit]: https://opensource.org/license/mit
[opencollective]: https://opencollective.com/openipc
[paypal]: https://www.paypal.com/donate/?hosted_button_id=C6F7UJLA58MBS
[project]: https://github.com/openipc
[telegram]: https://openipc.org/community
[website]: https://openipc.org
[wiki]: https://github.com/openipc/wiki
