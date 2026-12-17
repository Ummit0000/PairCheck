# PairCheck

[日本語](README.md)

A small macOS BLE peripheral for comparing a plain GATT read with a read that requires encryption. Use it when your phone can discover a Mac but pairing stalls.

## Build and run

Install Xcode Command Line Tools with `xcode-select --install` if needed. Choose **Code → Download ZIP**, extract it, then run these commands in the extracted directory on your Mac.

```sh
sh build.sh
open build/PairCheck.app
```

Allow Bluetooth access and wait for **Advertising**. If access was denied, check System Settings → Privacy & Security → Bluetooth.

## Test with an iPhone

1. In nRF Connect for Mobile, scan and connect to **PairCheck**.
2. Under service `A7100000…`, tap **↓ Read** on `A7100001…` for a plain read.
3. Tap **↓ Read** on `A7100002…` for the encrypted read. No writes or codes are needed.
4. If prompted, confirm the devices are yours before approving pairing. Reconnect and repeat the encrypted read if necessary.
5. Check the result on the phone, disconnect and close the Mac window. PairCheck also quits after 15 minutes.

## Interpret the result

- If the plain read fails, check advertising, device selection and Bluetooth permissions on both devices.
- If only the encrypted read fails with `Encryption is insufficient`, the link did not meet the encryption requirement at that point.
- If both return `OK` (hex `4F 4B`), both reads worked. An already encrypted link may need no prompt.

The Mac indicators show requests received since launch. They persist across connections. Check the phone for the latest response.

## Field observation and limits

While troubleshooting MuseKnock, an encrypted read failed to trigger a prompt with Python and Swift command-line probes. The GUI prototype triggered a prompt. After approval and a disconnect, a later Muse Gadget pairing attempt succeeded. The execution environment, UUIDs and connection state changed, so the cause remains uncertain. PairCheck cannot force pairing, verify persistent bonding or guarantee another app will connect.

Nearby devices can discover and connect to this test peripheral. Use your own devices and reject unexpected requests. The OS may retain pairing records. PairCheck returns only a fixed value, writes no log files and makes no internet requests. No Muse account or Worker is required.

## License

[MIT License](LICENSE)
