# WSJTX-AutoPilot-AP1

Unofficial WSJT-X Improved PLUS build with additional UDP controls for **FT8-AutoPilot**.

## Installation

1. Open the **Releases** section of this repository.
2. Download:

   `WSJTX-3.2.0-260818-AP1-Windows.zip`

3. Extract the ZIP anywhere you want.
4. Launch:

   `bin\wsjtx.exe`

5. In WSJT-X, open:

   `Settings -> Reporting`

6. Configure the UDP server used by FT8-AutoPilot, typically:

   - UDP Server: `127.0.0.1`
   - UDP Port: `2237`

7. Enable:

   **Accept UDP requests**

8. Launch FT8-AutoPilot.

The WSJT-X revision should contain:

`260818-AP1`

## AP1 UDP extensions

This build adds three private UDP commands used by FT8-AutoPilot:

- **SetTxDF** — change TX audio frequency
- **SetTxPeriod** — switch First/Even or Second/Odd TX period
- **SetDialFrequency** — change the radio dial frequency through WSJT-X

The standard WSJT-X UDP protocol remains unchanged otherwise.

## Compatibility

Based on:

**WSJT-X v3.2.0 260818 improved PLUS edition**

AP1 protocol revision:

**260818-AP1**

## Source and build instructions

The repository contains:

- the AP1 protocol patch
- GCC 16 / OpenMP build compatibility patch
- complete AP1 patch
- `AUTOPILOT_PATCH.md`
- `BUILD_AP1.md`

The complete modified source used for each binary release is also available in the corresponding GitHub Release.

## Disclaimer

This is an **unofficial modified build** and is not an official WSJT-X or WSJT-X Improved release.

Use of FT8-AutoPilot and AP1 controls remains under the operator's responsibility.

## License

Distributed under the **GNU General Public License v3.0 (GPL-3.0)** in accordance with the upstream WSJT-X licensing terms.
