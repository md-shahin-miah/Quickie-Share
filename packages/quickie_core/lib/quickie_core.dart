/// Quickie transfer core. Pure Dart, no Flutter and no platform code, so it
/// can be unit-tested, published as open source and reused elsewhere.
library;

export 'src/crypto/identity.dart';
export 'src/crypto/secure_channel.dart' show PeerInfo, RemotePeer, HandshakeException, SecureChannel;
export 'src/discovery/discovery.dart';
export 'src/pairing/pairing.dart';
export 'src/protocol/frames.dart' show kChunkSize, kProtocolVersion, ProtocolException;
export 'src/transfer/group.dart';
export 'src/transfer/models.dart';
export 'src/transfer/receive_session.dart';
export 'src/transfer/send_session.dart';
export 'src/web/web_share_server.dart';
export 'src/web/web_strings.dart' show kWebLanguages, pickWebLanguage;
