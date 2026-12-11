import '../../../../core/l10n/l10n.dart';

/// The transfer engine (packages/quickie_core) reports problems in English so
/// it stays free of Flutter. This turns the ones it can produce into the
/// app's language; anything unknown is shown as it is.
String? localizeEngineError(String? e) {
  if (e == null) return null;
  final exact = <String, String Function()>{
    'The other phone closed the connection': () => tr.errClosed,
    'This is not the phone you picked': () => tr.errWrongPhone,
    'A pairing code was used but none is active': () => tr.errNoCode,
    'Not a Quickie device': () => tr.errNotQuickie,
    'Not Quickie': () => tr.errNotQuickie,
    'Unsupported version': () => tr.errOldVersion,
    'Could not reach the group': () => tr.errGroupUnreachable,
    'The sender cancelled': () => tr.errSenderCancelled,
    'Connection lost': () => tr.errConnectionLost,
    'You cancelled': () => tr.errYouCancelled,
    'No address to connect to': () => tr.errNoAddress,
    'The other phone cancelled': () => tr.errOtherCancelled,
    'The other phone is not visible. Ask them to tap Receive.': () => tr.errNotVisible,
    'The other phone does not have enough space': () => tr.errNoSpace,
    'The other phone declined': () => tr.errDeclined,
    'The other phone is not receiving right now': () => tr.errNotReceiving,
    'Could not reach the other phone': () => tr.errUnreachable,
    'The other phone did not answer in time': () => tr.errTimeout,
  };
  final hit = exact[e];
  if (hit != null) return hit();
  final unverified = RegExp(r'^(\d+) file\(s\) could not be verified$').firstMatch(e);
  if (unverified != null) return tr.errNotVerified(int.parse(unverified.group(1)!));
  for (final (prefix, make) in <(String, String Function(String))>[
    ('Connection problem: ', tr.errConnectionProblem),
    ('Could not read ', tr.errCouldNotRead),
    ('Something went wrong: ', tr.errSomethingWrong),
  ]) {
    if (e.startsWith(prefix)) return make(e.substring(prefix.length));
  }
  return e;
}
