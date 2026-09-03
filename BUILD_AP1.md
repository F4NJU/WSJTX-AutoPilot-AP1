# BUILD_AP1.md

## WSJT-X Improved PLUS 3.2.0 — AutoPilot AP1 Windows Build

This document records the build procedure that worked for the custom FT8-AutoPilot-compatible WSJT-X build.

### Target

- Base: **WSJT-X v3.2.0 260818 improved PLUS edition**
- Custom revision: **260818-AP1**
- Runtime title: **WSJT-X v3.2.0 260818-AP1 improved PLUS edition**
- Source archive MD5: `b21eaa014e55b5a09fb6a9a468ce615f`
- Complete source ZIP: `WSJTX-3.2.0-260818-AP1-source.zip` (GitHub Release asset)
- Complete source ZIP SHA-256: recorded in `SHA256SUMS.txt`
- Network schema: **3**
- Custom UDP message IDs:
  - `18` — retired (reserved; never reused)
  - `19` — `SetTxPeriod`
 - `20` — `SetDialFrequency`
  - `21` — `SetTxAudioAttenuation`
  - `22` — `QueryTxAudioAttenuation`
  - `23` — `TxAudioAttenuationState`

---

## 1. Directory layout

Persistent project directory:

```text
C:\Users\maxim\Desktop\wsjtx-autopilot-patch
```

Expected layout:

```text
wsjtx-autopilot-patch\
├── src\
│   ├── wsjtx.tgz
│   └── wsjtx.tgz.md5sum
├── work\
│   ├── baseline\
│   └── wsjtx-autopilot\
├── patches\
│   ├── wsjtx-improved-3.2.0-260818-autopilot.patch
│   ├── wsjtx-improved-3.2.0-260818-build-compat-gcc16.patch
│   └── wsjtx-improved-3.2.0-260818-AP1-full.patch
├── build\
├── dist\
├── AUTOPILOT_PATCH.md
├── BUILD_AP1.md
└── SHA256SUMS.txt
```

`src\wsjtx.tgz` must remain untouched.
`WSJTX-3.2.0-260818-AP1-source.zip` is generated from `work\wsjtx-autopilot`,
verified before publication, and retained locally for a GitHub Release asset;
it is intentionally ignored by Git.

---

## 2. Build environment

The successful build used the JTSDK MSYS2 installation in:

```text
C:\JTSDK64-Tools
```

Use the **MINGW64** shell, not a plain MSYS shell.

From JTSDK PowerShell:

```powershell
mingw64
```

Verify:

```bash
echo $MSYSTEM
```

Expected:

```text
MINGW64
```

The PATH must contain:

```text
/mingw64/bin
```

---

## 3. Compiler/tool versions used

The working environment used:

```text
GCC / G++    16.2.0
GFortran     16.2.0
CMake        MSYS2 MinGW64 package
Ninja        MSYS2 MinGW64 package
Qt           5.15.x MSYS2 MinGW64
Hamlib       4.7.2 built manually
```

Check:

```bash
gcc --version
g++ --version
gfortran --version
cmake --version
qmake --version
ninja --version
```

---

## 4. Required MSYS2 packages

Qt 5:

```bash
pacman -S \
  mingw-w64-x86_64-qt5-base \
  mingw-w64-x86_64-qt5-tools \
  mingw-w64-x86_64-qt5-serialport \
  mingw-w64-x86_64-qt5-multimedia \
  mingw-w64-x86_64-qt5-websockets \
  mingw-w64-x86_64-qt5-activeqt
```

Compiler / dependencies:

```bash
pacman -S \
  mingw-w64-x86_64-gcc-fortran \
  mingw-w64-x86_64-boost \
  mingw-w64-x86_64-fftw \
  mingw-w64-x86_64-portaudio \
  mingw-w64-x86_64-libusb \
  mingw-w64-x86_64-ninja
```

Verify Qt:

```bash
qmake --version
```

Verify libusb:

```bash
pkg-config --modversion libusb-1.0
```

---

## 5. OmniRig / ActiveQt requirement

WSJT-X CMake requires OmniRig to be registered on Windows.

The original Afreet OmniRig 1.x was installed.

MSYS2 Qt 5 ActiveQt provides:

```text
/mingw64/bin/dumpcpp-qt5.exe
```

WSJT-X expects `dumpcpp.exe`, so if necessary create:

```bash
ln -s /mingw64/bin/dumpcpp-qt5.exe /mingw64/bin/dumpcpp.exe
```

Then verify that OmniRig can be resolved:

```bash
dumpcpp.exe -getfile '{4FE359C5-A58F-459D-BE95-CA559FB4F270}'
```

It must return the registered OmniRig COM server path.

---

## 6. Hamlib 4.7.2

### Important

Do **not** use the old JTSDK `menu -> Build Hamlib` script with the current MSYS2 environment.

The script generated invalid flags because its legacy variables were empty:

```text
CPPFLAGS=-I/include
LDFLAGS=-L
```

This caused:

```text
C compiler cannot create executables
configure exit 77
```

The working solution was to build Hamlib **4.7.2 manually**.

### Build Hamlib

In MINGW64:

```bash
cd ~/src/hamlib/src

git fetch --tags
git checkout 4.7.2

rm -rf ../build
mkdir ../build

./bootstrap

cd ../build

../src/configure \
  --prefix=/c/JTSDK64-Tools/tools/hamlib-4.7.2 \
  --disable-shared \
  --enable-static \
  --without-cxx-binding

make -j$(nproc)
make install
```

Verify:

```bash
find /c/JTSDK64-Tools/tools/hamlib-4.7.2 \
  -iname "libhamlib*" -o -iname "hamlib.pc"
```

Expected at minimum:

```text
.../include/hamlib/rig.h
.../lib/libhamlib.a
.../lib/pkgconfig/hamlib.pc
```

Optionally:

```bash
export PKG_CONFIG_PATH=/c/JTSDK64-Tools/tools/hamlib-4.7.2/lib/pkgconfig:/mingw64/lib/pkgconfig:$PKG_CONFIG_PATH

pkg-config --modversion hamlib
```

Expected:

```text
4.7.2
```

---

## 7. AP1 protocol patch

The protocol patch modifies only the intended WSJT-X source paths:

```text
Network/NetworkMessage.hpp
Network/MessageClient.hpp
Network/MessageClient.cpp
UDPExamples/MessageServer.hpp
UDPExamples/MessageServer.cpp
widgets/mainwindow.cpp
tests/CMakeLists.txt
tests/test_ap1_attenuation_protocol.cpp
revision_utils.cpp
```

Private message types:

```text
18 retired (reserved; ignored)

19 SetTxPeriod
   QByteArray Id
   bool TxFirst

20 SetDialFrequency
   QByteArray Id
   quint64 FrequencyHz

21 SetTxAudioAttenuation
   QByteArray Id
   quint16 AttenuationTenthsDb (0..450)

22 QueryTxAudioAttenuation
   QByteArray Id

23 TxAudioAttenuationState
   QByteArray Id
   quint16 AttenuationTenthsDb (0..450)
```

`Reply` handling remains unchanged.

The normal WSJT-X option:

```text
Settings -> Reporting -> Accept UDP requests
```

must remain enabled for these inbound controls.

---

## 8. GCC 16 / OpenMP compatibility fixes

### Why this is required

With OpenMP enabled, GFortran 16.2 failed while compiling:

```text
wsjt_fort_omp
```

with:

```text
Error: unknown pseudo-op: `.tls_common'
```

The working build therefore disables OpenMP compilation.

However, old WSJT-X CMake code did not handle a completely absent
`OPENMP_FOUND` variable safely, and some non-OpenMP Fortran code still
references OpenMP runtime functions.

Two build compatibility changes were required.

### 8.1 Fix old CMake boolean tests

In:

```text
CMakeLists.txt
tests/CMakeLists.txt
```

replace uses such as:

```cmake
if (${OPENMP_FOUND} OR APPLE)
```

with:

```cmake
if (OPENMP_FOUND OR APPLE)
```

The command used was:

```bash
cd /c/Users/maxim/Desktop/wsjtx-autopilot-patch/work/wsjtx-autopilot

sed -i 's/${OPENMP_FOUND}/OPENMP_FOUND/g' \
  CMakeLists.txt \
  tests/CMakeLists.txt
```

### 8.2 Link libgomp to wsjt_fort

Because `decoder.f90` still references:

```text
omp_get_num_procs_
omp_set_dynamic_
omp_set_nested_
```

the non-OpenMP static Fortran library still needs the OpenMP runtime at link time.

Change:

```cmake
target_link_libraries (wsjt_fort  ${FFTW3_LIBRARIES})
```

to:

```cmake
target_link_libraries (wsjt_fort ${FFTW3_LIBRARIES} gomp)
```

Command:

```bash
sed -i \
  's/target_link_libraries (wsjt_fort  ${FFTW3_LIBRARIES})/target_link_libraries (wsjt_fort ${FFTW3_LIBRARIES} gomp)/' \
  CMakeLists.txt
```

Verify libgomp exists:

```bash
gcc -print-file-name=libgomp.a
```

---

## 9. Configure WSJT-X AP1

From the persistent project directory:

```bash
cd /c/Users/maxim/Desktop/wsjtx-autopilot-patch

rm -rf build
mkdir build
mkdir -p dist
```

Configure:

```bash
cmake -S work/wsjtx-autopilot -B build -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_C_COMPILER=gcc \
  -DCMAKE_CXX_COMPILER=g++ \
  -DCMAKE_Fortran_COMPILER=gfortran \
  -DCMAKE_INSTALL_PREFIX="C:/Users/maxim/Desktop/wsjtx-autopilot-patch/dist" \
  -DCMAKE_PREFIX_PATH="C:/JTSDK64-Tools/tools/hamlib-4.7.2;C:/JTSDK64-Tools/tools/msys64/mingw64" \
  -DHamlib_INCLUDE_DIR="C:/JTSDK64-Tools/tools/hamlib-4.7.2/include" \
  -DHamlib_LIBRARY="C:/JTSDK64-Tools/tools/hamlib-4.7.2/lib/libhamlib.a" \
  -DCMAKE_DISABLE_FIND_PACKAGE_OpenMP=TRUE \
  -DWSJT_GENERATE_DOCS=OFF \
  -DWSJT_SKIP_MANPAGES=ON
```

Successful configuration ends with:

```text
-- Configuring done
-- Generating done
-- Build files have been written to: C:/Users/maxim/Desktop/wsjtx-autopilot-patch/build
```

---

## 10. Compile

```bash
cd /c/Users/maxim/Desktop/wsjtx-autopilot-patch

cmake --build build --parallel 8
```

Do not worry about the many existing Fortran warnings unless Ninja reports
`FAILED:`.

The final build should complete without a linker error.

---

## 11. Install / assemble Windows bundle

After a successful build:

```bash
cmake --install build
```

The successful packaging step reported:

```text
Verified 31 executable files
fixup_bundle: done
```

Result:

```text
C:\Users\maxim\Desktop\wsjtx-autopilot-patch\dist
```

with at least:

```text
dist\
├── bin\
├── plugins\
└── share\
```

---

## 12. First launch

Launch the custom build with an isolated rig profile:

```bash
cd /c/Users/maxim/Desktop/wsjtx-autopilot-patch/dist/bin

./wsjtx.exe --rig-name=AP1
```

Confirm the runtime revision/title contains:

```text
260818-AP1
```

Example:

```text
WSJT-X v3.2.0 260818-AP1 improved PLUS edition
```

---

## 13. AP1 runtime configuration

In WSJT-X AP1:

```text
Settings -> Reporting
```

Configure the same local UDP server used by FT8-AutoPilot, for example:

```text
UDP Server: 127.0.0.1
UDP Port:   2237
```

Enable:

```text
Accept UDP requests
```

The AP1 controls intentionally do not bypass this normal WSJT-X safety setting.

---

## 14. AP1 protocol validation

The custom build was tested successfully end-to-end.

Validated:

```text
18 retired          ignored
19 SetTxPeriod      OK
20 SetDialFrequency OK
21 SetTxAudioAttenuation OK
22 QueryTxAudioAttenuation OK
23 TxAudioAttenuationState OK
```

Expected behavior:

### SetTxPeriod

```text
SetTxPeriod(true)  -> Tx First / Even
SetTxPeriod(false) -> Tx Second / Odd
```

Standard Status does not contain a parity field, so parity is validated via
the WSJT-X checkbox and/or actual TX timing.

### SetDialFrequency

```text
AutoPilot/Test -> SetDialFrequency(...)
WSJT-X -> native setRig() path
CAT -> radio frequency changes
Status.DialFrequency -> requested frequency
```

No direct Hamlib/CAT bypass is used by the AP1 protocol patch.

### TX audio attenuation

```text
SetTxAudioAttenuation(125) -> outAttenuation slider -> -12.5 dB
QueryTxAudioAttenuation()  -> TxAudioAttenuationState(125)
```

The value is the actual `outAttenuation` slider position in tenths of a dB and
is accepted only in its live `0..450` range. The update calls `setValue()` on
the slider, preserving the normal audio/TCI and per-band-memory path; no GUI
automation is used.

---

## 15. Reproducible patch files

Keep protocol changes and build compatibility changes separate:

```text
patches\
├── wsjtx-improved-3.2.0-260818-autopilot.patch
├── wsjtx-improved-3.2.0-260818-build-compat-gcc16.patch
└── wsjtx-improved-3.2.0-260818-AP1-full.patch
```

Regenerate the complete source diff from a freshly extracted base archive:

```bash
mkdir -p /tmp/wsjtx-ap1-base
tar -xzf src/wsjtx.tgz -C /tmp/wsjtx-ap1-base
diff -ruN /tmp/wsjtx-ap1-base/wsjtx work/wsjtx-autopilot \
  > patches/wsjtx-improved-3.2.0-260818-AP1-full.patch
```

Apply only one complete patch to a clean extracted tree. The historical
`autopilot.patch` currently mirrors the complete AP1 source diff; do not
concatenate it with `AP1-full.patch`.

---

## 16. Archive the working Windows build

Create a ZIP:

```bash
powershell.exe -NoProfile -Command \
"Compress-Archive -Path 'C:\Users\maxim\Desktop\wsjtx-autopilot-patch\dist\*' -DestinationPath 'C:\Users\maxim\Desktop\wsjtx-autopilot-patch\WSJTX-3.2.0-260818-AP1-Windows.zip' -Force"
```

Create hashes:

```bash
cd /c/Users/maxim/Desktop/wsjtx-autopilot-patch

sha256sum \
  src/wsjtx.tgz \
  patches/wsjtx-improved-3.2.0-260818-autopilot.patch \
  patches/wsjtx-improved-3.2.0-260818-build-compat-gcc16.patch \
  patches/wsjtx-improved-3.2.0-260818-AP1-full.patch \
  WSJTX-3.2.0-260818-AP1-source.zip \
  > SHA256SUMS.txt
```

---

## 17. Minimum files to preserve

For future reproducibility, the critical set is:

```text
src/wsjtx.tgz
patches/wsjtx-improved-3.2.0-260818-AP1-full.patch
BUILD_AP1.md
AUTOPILOT_PATCH.md
```

For immediate reuse without rebuilding, also preserve:

```text
WSJTX-3.2.0-260818-AP1-source.zip (GitHub Release asset; not committed to Git)
SHA256SUMS.txt
```

---

## 18. Important notes

- Do not overwrite the stock WSJT-X / WSJT-X Improved installation while testing.
- Use `--rig-name=AP1` for an isolated configuration.
- AP1 is a custom build, not an official WSJT-X Improved binary.
- OpenMP is disabled in this GCC 16.2 build because of the MinGW/GFortran
  `.tls_common` assembler incompatibility encountered during compilation.
- `libgomp` is still linked to satisfy explicit OpenMP runtime calls present
  in the non-OpenMP Fortran code.
- Hamlib 4.7.2 is intentionally used instead of Hamlib master / 5.x.
