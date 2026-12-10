import 'dart:convert';

import 'package:nfc_manager/ndef_record.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';

import 'deep_link.dart';

/// Text of an NDEF "URI" record, or null for any other record.
String? uriFromRecord(NdefRecord record) {
  const prefixes = ['', 'http://www.', 'https://www.', 'http://', 'https://'];
  if (record.typeNameFormat != TypeNameFormat.wellKnown ||
      record.type.length != 1 ||
      record.type.single != 0x55 ||
      record.payload.isEmpty ||
      record.payload.first >= prefixes.length) {
    return null;
  }
  return prefixes[record.payload.first] +
      utf8.decode(record.payload.sublist(1), allowMalformed: true);
}

Future<bool> nfcAvailable() async {
  try {
    return await NfcManager.instance.checkAvailability() ==
        NfcAvailability.enabled;
  } catch (_) {
    return false;
  }
}

/// Waits for one tag. [onResult] gets the company id, or null for a foreign tag.
Future<void> startScan(void Function(String? companyId) onResult) =>
    NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443, NfcPollingOption.iso15693},
      onDiscovered: (tag) {
        final records = Ndef.from(tag)?.cachedMessage?.records ?? const [];
        String? id;
        for (final record in records) {
          id ??= companyIdFromLink(uriFromRecord(record));
        }
        onResult(id);
      },
    );

Future<void> stopScan() async {
  try {
    await NfcManager.instance.stopSession();
  } catch (_) {
    // No session is running.
  }
}
