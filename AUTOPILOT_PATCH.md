# FT8-AutoPilot WSJT-X Patch

## Source and identity

This patch targets WSJT-X Improved PLUS `v3.2.0 260818`.

- Source archive: `src/wsjtx.tgz`
- Source archive MD5: `b21eaa014e55b5a09fb6a9a468ce615f`
- Patched runtime revision: `260818-AP1`
- Runtime title: `WSJT-X v3.2.0 260818-AP1 improved PLUS edition`

The `-AP1` heartbeat revision suffix identifies this private build to
FT8-AutoPilot. It does not change the base WSJT-X version or network schema.

## Private UDP protocol

The following are FT8-AutoPilot private inbound extensions. They use the
standard WSJT-X NetworkMessage header: big-endian magic `0xadbccbda`, schema,
message type, then the target instance ID as a QDataStream `QByteArray`
containing UTF-8. The payload fields follow that header.

| Type | Name | Header ID type | Payload |
| ---: | --- | --- | --- |
| 18 | `SetTxDF` | `QByteArray` UTF-8 | `quint32 TxDF` |
| 19 | `SetTxPeriod` | `QByteArray` UTF-8 | `bool TxFirst` |
| 20 | `SetDialFrequency` | `QByteArray` UTF-8 | `quint64 FrequencyHz` |

No network schema increment is made. This follows the existing protocol rule
that new message types are ignored by implementations that do not recognize
them.

`SetTxDF` accepts only `200..5000` Hz, matching `TxFreqSpinBox`.
`SetDialFrequency` accepts `135700..250000000000` Hz, the frequency span of
the source tree's defined ADIF bands. Invalid values are logged and ignored.
Malformed or truncated private control messages are ignored. All three private
commands require an exact match to the active WSJT-X instance ID before a
signal is emitted.

## Internal control paths

- `SetTxDF` calls `TxFreqSpinBox->setValue(tx_df)`, which invokes
  `MainWindow::on_TxFreqSpinBox_valueChanged(int)`. This preserves the
  waterfall update, rig-tune reset, audio/TCI path, and normal outbound
  Status update.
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

FT8-AutoPilot confirms `SetTxDF` and `SetDialFrequency` from normal outbound
Status packets. `Status.TxDF` and `Status.DialFrequency` report the requested
logical state. Standard Status has no Tx-first/Tx-second field, so
`SetTxPeriod` uses no custom acknowledgement: FT8-AutoPilot treats a
successfully sent request as requested state and validates behavior from actual
transmit timing.

## Source-level checks

- Type 18 with TxDF `1640` reaches `TxFreqSpinBox->setValue(1640)`.
- Type 19 with `true` checks `txFirstCheckBox`; `false` unchecks it.
- Type 20 with a valid frequency reaches `monitor(true)` when needed,
  `setRig(frequency)`, and `setXIT(...)`.
- TxDF values `0`, `100`, and `99999` are rejected before they reach the spin
  box.
- Private messages are emitted only after complete `QDataStream` reads and an
  exact target-ID match, so truncated packets and packets for another instance
  do not invoke UI controls.

## Reverting

Use the unmodified `src/wsjtx.tgz` source archive, or remove the persistent
`work/wsjtx-autopilot` tree and re-extract the archive. To revert an applied
patch, apply `patches/wsjtx-improved-3.2.0-260818-autopilot.patch` with reverse
mode against an extracted copy of the original archive. No installed WSJT-X
program, configuration, log, or ADIF file is changed by this patch.
