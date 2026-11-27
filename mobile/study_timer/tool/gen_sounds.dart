// Genere des ambiances sonores 100% originales (aucun droit d'auteur).
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const int sr = 22050;
final Random rnd = Random(42);
final int fade = (sr * 1.5).round();

double white() => rnd.nextDouble() * 2 - 1;

// rend le son bouclable: fondu entre la fin et le debut
List<double> loopify(List<double> raw, int n) {
  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    if (i < fade) {
      final w = i / fade;
      out[i] = raw[i] * w + raw[n + i] * (1 - w);
    } else {
      out[i] = raw[i];
    }
  }
  return out;
}

List<double> norm(List<double> x, double peak) {
  var m = 0.0;
  for (final v in x) {
    if (v.abs() > m) m = v.abs();
  }
  final g = m == 0 ? 1.0 : peak / m;
  return [for (final v in x) v * g];
}

void save(String name, List<double> s) {
  final data = ByteData(44 + s.length * 2);
  void str(int o, String t) {
    for (var i = 0; i < t.length; i++) {
      data.setUint8(o + i, t.codeUnitAt(i));
    }
  }

  str(0, 'RIFF');
  data.setUint32(4, 36 + s.length * 2, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 1, Endian.little);
  data.setUint32(24, sr, Endian.little);
  data.setUint32(28, sr * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  str(36, 'data');
  data.setUint32(40, s.length * 2, Endian.little);
  for (var i = 0; i < s.length; i++) {
    final c = max(-1.0, min(1.0, s[i]));
    data.setInt16(44 + i * 2, (c * 32767).round(), Endian.little);
  }
  File('assets/sounds/$name.wav').writeAsBytesSync(data.buffer.asUint8List());
  stdout.writeln('OK: $name.wav');
}

List<double> whiteNoise(int secs) {
  final n = sr * secs;
  final raw = [for (var i = 0; i < n + fade; i++) white()];
  return norm(loopify(raw, n), 0.5);
}

List<double> pinkNoise(int secs) {
  final n = sr * secs;
  var b0 = 0.0, b1 = 0.0, b2 = 0.0, b3 = 0.0, b4 = 0.0, b5 = 0.0, b6 = 0.0;
  final raw = <double>[];
  for (var i = 0; i < n + fade; i++) {
    final w = white();
    b0 = 0.99886 * b0 + w * 0.0555179;
    b1 = 0.99332 * b1 + w * 0.0750759;
    b2 = 0.96900 * b2 + w * 0.1538520;
    b3 = 0.86650 * b3 + w * 0.3104856;
    b4 = 0.55000 * b4 + w * 0.5329522;
    b5 = -0.7616 * b5 - w * 0.0168980;
    raw.add(b0 + b1 + b2 + b3 + b4 + b5 + b6 + w * 0.5362);
    b6 = w * 0.115926;
  }
  return norm(loopify(raw, n), 0.5);
}

List<double> brownNoise(int secs) {
  final n = sr * secs;
  var last = 0.0;
  final raw = <double>[];
  for (var i = 0; i < n + fade; i++) {
    last = (last + 0.02 * white()) / 1.02;
    raw.add(last);
  }
  return norm(loopify(raw, n), 0.6);
}

List<double> rain(int secs) {
  final n = sr * secs;
  var lpF = 0.0, lpS = 0.0, drop = 0.0;
  final raw = <double>[];
  for (var i = 0; i < n + fade; i++) {
    final w = white();
    lpF += 0.45 * (w - lpF);
    lpS += 0.03 * (w - lpS);
    var v = (lpF - lpS) * 0.9;
    if (rnd.nextDouble() < 0.0015) drop = 0.4 + rnd.nextDouble() * 0.6;
    v += drop * white() * 0.8;
    drop *= 0.992;
    raw.add(v);
  }
  return norm(loopify(raw, n), 0.6);
}

List<double> forest(int secs) {
  final n = sr * secs;
  final total = n + fade;
  final bed = List<double>.filled(total, 0);
  var lp = 0.0, lpF = 0.0, lpS = 0.0;
  for (var i = 0; i < total; i++) {
    final w = white();
    final t = i / sr;
    lp += 0.02 * (w - lp);
    lpF += 0.4 * (w - lpF);
    lpS += 0.05 * (w - lpS);
    final wind = lp *
        6 *
        (0.55 + 0.45 * sin(2 * pi * 0.09 * t) * sin(2 * pi * 0.05 * t + 1));
    final leaves = (lpF - lpS) * 0.12 * (0.5 + 0.5 * sin(2 * pi * 0.17 * t));
    bed[i] = wind + leaves;
  }
  final mix = norm(bed, 0.35);
  // chants d'oiseaux synthetiques
  for (var k = 0; k < secs ~/ 4; k++) {
    final start = rnd.nextInt(total - sr * 2);
    final base = 2400 + rnd.nextDouble() * 1800;
    final count = 2 + rnd.nextInt(3);
    for (var c = 0; c < count; c++) {
      final s0 = start + (c * 0.2 * sr).round();
      final len = (0.12 * sr).round();
      var phase = 0.0;
      for (var j = 0; j < len && s0 + j < total; j++) {
        final u = j / len;
        phase += 2 * pi * base * (1 + 0.4 * u) / sr;
        mix[s0 + j] += sin(phase) * sin(pi * u) * 0.12;
      }
    }
  }
  return norm(loopify(mix, n), 0.6);
}

List<double> fire(int secs) {
  final n = sr * secs;
  var lp = 0.0, lp2 = 0.0, pop = 0.0;
  final raw = <double>[];
  for (var i = 0; i < n + fade; i++) {
    final w = white();
    lp += 0.01 * (w - lp);
    lp2 += 0.3 * (w - lp2);
    final hp = w - lp2;
    final r = rnd.nextDouble();
    if (r < 0.0006) {
      pop = 0.3 + rnd.nextDouble() * 0.7;
    } else if (r > 0.99997) {
      pop = 1.0;
    }
    raw.add(lp * 9 + pop * hp * 0.8);
    pop *= 0.88;
  }
  return norm(loopify(raw, n), 0.6);
}

// boucle d'accords doux: Dm7 - G7 - Cmaj7 - Am7 (synthese simple)
List<double> lofi() {
  const chords = [
    [146.83, 174.61, 220.0, 261.63],
    [196.0, 246.94, 293.66, 349.23],
    [130.81, 164.81, 196.0, 246.94],
    [220.0, 261.63, 329.63, 392.0],
  ];
  const bass = [73.42, 98.0, 65.41, 110.0];
  const chordLen = sr * 3;
  const n = chordLen * 8;
  final out = List<double>.filled(n, 0);
  var lp = 0.0, click = 0.0;
  for (var i = 0; i < n; i++) {
    final c = (i ~/ chordLen) % 4;
    final t = (i % chordLen) / sr;
    final g = i / sr;
    final env = min(t / 0.04, 1.0) * exp(-t * 1.3);
    var v = 0.0;
    for (final f in chords[c]) {
      final ph = 2 * pi * f * g + 0.25 * sin(2 * pi * 0.6 * g);
      v += sin(ph) + 0.35 * sin(2 * ph) + 0.12 * sin(3 * ph);
    }
    v = v / 4 * 0.5 * env;
    v += sin(2 * pi * bass[c] * g) * 0.35 * min(t / 0.02, 1.0) * exp(-t * 1.0);
    lp += 0.35 * (v - lp);
    if (rnd.nextDouble() < 0.0004) click = (rnd.nextDouble() - 0.5) * 0.12;
    out[i] = lp + click;
    click *= 0.6;
  }
  return norm(out, 0.6);
}

void main() {
  Directory('assets/sounds').createSync(recursive: true);
  save('bruit_blanc', whiteNoise(12));
  save('bruit_rose', pinkNoise(12));
  save('bruit_brun', brownNoise(12));
  save('pluie', rain(30));
  save('foret', forest(40));
  save('cheminee', fire(30));
  save('lofi', lofi());
  stdout.writeln('Termine.');
}


