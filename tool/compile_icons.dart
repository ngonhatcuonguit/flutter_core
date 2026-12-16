import 'dart:io';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart';

/// Compile in one Dart process, including when all the icons have changed.
/// Commit both the SVG sources and the outputs so a second Mac can build as-is.
void main(List<String> arguments) {
  final verify = arguments.contains('--check');
  final input = Directory('assets/icons');
  final output = Directory('assets/compiled_icons');
  final drawings = input.listSync().whereType<File>().where(
    (f) => f.path.endsWith('.svg'),
  );
  final compiled = <String, List<int>>{};
  for (final drawing in drawings) {
    final file = drawing.uri.pathSegments.last;
    final name = file.substring(0, file.length - 4);
    compiled['$name.vec'] = encodeSvg(
      xml: drawing.readAsStringSync(),
      debugName: file,
      // These drawings use paths, fills and gradients only. Skip native PathOps
      // so no platform-specific shared library is required on either Mac.
      enableMaskingOptimizer: false,
      enableClippingOptimizer: false,
      enableOverdrawOptimizer: false,
      warningsAsErrors: true,
    );
  }
  if (compiled.isEmpty) throw StateError('No SVGs found');
  if (!verify) output.createSync(recursive: true);
  final stale = <String>[];
  for (final entry in compiled.entries) {
    final file = File('${output.path}/${entry.key}');
    if (file.existsSync()) {
      final old = file.readAsBytesSync();
      if (old.length == entry.value.length &&
          old.asMap().entries.every((e) => entry.value[e.key] == e.value)) {
        continue;
      }
    }
    if (verify) {
      stale.add(entry.key);
    } else {
      file.writeAsBytesSync(entry.value);
    }
  }
  for (final f in output.listSync().whereType<File>()) {
    if (f.path.endsWith('.vec') &&
        !compiled.containsKey(f.uri.pathSegments.last)) {
      stale.add(f.path);
    }
  }
  if (stale.isNotEmpty) {
    throw StateError('Check generated artwork against assets/icons. $stale');
  }
  stdout.writeln(
    '${compiled.length} icons ${verify ? "verified" : "compiled"}',
  );
}
