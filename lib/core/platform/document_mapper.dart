import '../entities/picked_file.dart';
import 'platform_bridge.dart';

PickedFile pickedFromDocument(DocumentMeta d) => PickedFile(
  key: 'uri:${d.uri}',
  name: d.name,
  path: d.uri,
  size: d.size,
  modified: d.modifiedMs > 0 ? DateTime.fromMillisecondsSinceEpoch(d.modifiedMs) : null,
  category: categoryForName(d.name),
  relativePath: d.relativePath,
);
