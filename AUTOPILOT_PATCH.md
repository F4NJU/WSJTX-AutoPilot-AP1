# FT8-AutoPilot WSJT-X Patch

## Source and identity

This patch targets WSJT-X Improved PLUS `v3.2.0 260818`.

- Source archive: `src/wsjtx.tgz`
- Source archive MD5: `b21eaa014e55b5a09fb6a9a468ce615f`
- Complete modified source: `WSJTX-3.2.0-260818-AP1-source.zip` Release asset
- Complete modified source SHA-256: recorded in `SHA256SUMS.txt`
- Patched runtime revision: `260818-AP1`
- Runtime title: `WSJT-X v3.2.0 260818-AP1 improved PLUS edition`

The `-AP1` heartbeat revision suffix identifies this private build to
FT8-AutoPilot. It does not change the base WSJT-X version or network schema.
The complete source ZIP is retained locally for release publication and is not
committed to the Git repository.

## Private UDP protocol

The following are FT8-AutoPilot private inbound extensions. They use the
standard WSJT-X NetworkMessage header: big-endian magic `0xadbccbda`, schema,
message type, then the target instance ID as a QDataStream `QByteArray`
containing UTF-8. The payload fields follow that header.

| Type | Name | Header ID type | Payload |
| ---: | --- | --- | --- |
| 18 | retired | n/a | reserved; ignored |
| 19 | `SetTxPeriod` | `QByteArray` UTF-8 | `bool TxFirst` |
| 20 | `SetDialFrequency` | `QByteArray` UTF-8 | `quint64 FrequencyHz` |
| 21 | `SetTxAudioAttenuation` | `QByteArray` UTF-8 | `quint16 AttenuationTenthsDb` |
| 22 | `QueryTxAudioAttenuation` | `QByteArray` UTF-8 | none |
| 23 | `TxAudioAttenuationState` | `QByteArray` UTF-8 | `quint16 AttenuationTenthsDb` |

No network schema increment is made. This follows the existing protocol rule
that new message types are ignored by implementations that do not recognize
them.

`SetDialFrequency` accepts `135700..250000000000` Hz, the frequency span of
the source tree's defined ADIF bands. Invalid values are logged and ignored.
Malformed or truncated private control messages are ignored. All private
commands require an exact match to the active WSJT-X instance ID before a
signal is emitted.

`SetTxAudioAttenuation` accepts only the live `outAttenuation` slider range,
currently `0..450`, in 0.1 dB attenuation steps. It calls
`outAttenuation->setValue()` directly, preserving the existing audio-output,
TCI, and per-band memory signal path; it does not automate the GUI. A valid
set and a query both send `TxAudioAttenuationState` with the slider's current
value. The reference `MessageServer` implements the matching set/query
methods and emits the state packet as `tx_audio_attenuation_state`.

## Internal control paths

- `SetTxPeriod` calls `txFirstCheckBox->setChecked(tx_first)`, which invokes
  `MainWindow::on_txFirstCheckBox_stateChanged(int)` and keeps `m_txFirst`
  synchronized through the normal GUI path.
- `SetDialFrequency` calls `monitor(true)` when not already transmitting,
  then `MainWindow::setRig(frequency)` and
  `MainWindow::setXIT(TxFreqSpinBox->value())`, matching the existing band
  change ordering. The command does not access Hamlib, Configuration internals,
  or transceiver state directly. It sends the normal outbound Status packet
  after the request.

## Safety and confirmation

The existing **Accept UDP requests** setting remains mandatory and is not
enabled by this patch. The MessageClient request gate runs before any private
command is parsed. The source's Reply handling is unchanged.

FT8-AutoPilot confirms `SetDialFrequency` from normal outbound Status packets.
Standard Status has no Tx-first/Tx-second field, so
`SetTxPeriod` uses no custom acknowledgement: FT8-AutoPilot treats a
successfully sent request as requested state and validates behavior from actual
transmit timing.

## Source-level checks

- Type 18 is reserved and ignored; type IDs 19 through 23 remain unchanged.
- Type 19 with `true` checks `txFirstCheckBox`; `false` unchecks it.
- Type 20 with a valid frequency reaches `monitor(true)` when needed,
  `setRig(frequency)`, and `setXIT(...)`.
- Type 21 accepts `0` and `450`, rejects `451`, and updates the live
  `outAttenuation` slider through `setValue()`.
- Type 22 returns type 23 with the current `outAttenuation` value.
- Private messages are emitted only after complete `QDataStream` reads and an
  exact target-ID match, so truncated packets and packets for another instance
  do not invoke UI controls.

## Reverting

Use the unmodified `src/wsjtx.tgz` source archive, or remove the persistent
`work/wsjtx-autopilot` tree and re-extract the archive. To revert an applied
patch, apply `patches/wsjtx-improved-3.2.0-260818-autopilot.patch` with reverse
mode against an extracted copy of the original archive. No installed WSJT-X
program, configuration, log, or ADIF file is changed by this patch.
