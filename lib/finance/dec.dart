/// 定点十进制数：用 BigInt 按 1e8 缩放存储，模拟 Java BigDecimal 的精确计算，
/// 避免 Dart double 的浮点误差影响财务金额（8 位小数内部精度，展示四舍五入到 2 位）。
library;

class Dec implements Comparable<Dec> {
  static final BigInt _f = BigInt.from(100000000); // 1e8
  static final BigInt _ten = BigInt.from(10);
  final BigInt v;

  const Dec._(this.v);

  static final Dec zero = Dec._(BigInt.zero);
  static final Dec one = Dec._(_f);

  static BigInt _roundDiv(BigInt a, BigInt b) {
    // b 必须为正
    final neg = a.isNegative;
    final aa = a.abs();
    var q = aa ~/ b;
    final r = aa.remainder(b);
    if (r * BigInt.two >= b) q += BigInt.one;
    return neg ? -q : q;
  }

  static Dec? tryParse(String? input) {
    if (input == null) return null;
    var s = input.trim();
    if (s.isEmpty) return null;
    var neg = false;
    if (s.startsWith('-')) {
      neg = true;
      s = s.substring(1);
    } else if (s.startsWith('+')) {
      s = s.substring(1);
    }
    var intPart = s;
    var frac = '';
    final dot = s.indexOf('.');
    if (dot >= 0) {
      intPart = s.substring(0, dot);
      frac = s.substring(dot + 1);
    }
    if (intPart.isEmpty) intPart = '0';
    if (!RegExp(r'^\d*$').hasMatch(intPart) || !RegExp(r'^\d*$').hasMatch(frac))
      return null;
    frac = frac.padRight(8, '0').substring(0, 8);
    final n = BigInt.parse(intPart + frac);
    return Dec._(neg ? -n : n);
  }

  factory Dec.parse(String input) => tryParse(input) ?? zero;
  factory Dec.of(num n) => Dec.parse(n.toString());

  static Dec fromNullable(num? n) => n == null ? zero : Dec.of(n);

  Dec operator +(Dec o) => Dec._(v + o.v);
  Dec operator -(Dec o) => Dec._(v - o.v);
  Dec operator -() => Dec._(-v);
  Dec operator *(Dec o) => Dec._(_roundDiv(v * o.v, _f));
  Dec operator /(Dec o) {
    if (o.v == BigInt.zero) return zero;
    return Dec._(_roundDiv(v * _f, o.v));
  }

  Dec abs() => Dec._(v.abs());
  bool get isNegative => v.isNegative;
  bool get isPositive => v > BigInt.zero;
  bool get isZero => v == BigInt.zero;

  /// 四舍五入到指定小数位（HALF_UP，与 Java BigDecimal 一致）。
  Dec roundTo(int scale) {
    if (scale >= 8) return this;
    var div = BigInt.one;
    for (var i = 0; i < 8 - scale; i++) {
      div *= _ten;
    }
    return Dec._(_roundDiv(v, div) * div);
  }

  Dec round2() => roundTo(2);

  @override
  int compareTo(Dec other) => v.compareTo(other.v);

  @override
  bool operator ==(Object other) => other is Dec && other.v == v;

  @override
  int get hashCode => v.hashCode;

  bool operator >(Dec o) => v > o.v;
  bool operator <(Dec o) => v < o.v;
  bool operator >=(Dec o) => v >= o.v;
  bool operator <=(Dec o) => v <= o.v;

  double toDouble() => double.parse(toStringAsFixed(8));

  String toStringAsFixed(int scale) {
    if (scale <= 0) {
      final r = roundTo(0);
      return (r.v ~/ _f).toString();
    }
    final neg = v.isNegative;
    final a = v.abs();
    final intPart = a ~/ _f;
    final fracPart = a.remainder(_f);
    var frac = fracPart.toString().padLeft(8, '0');
    if (scale <= 8) frac = frac.substring(0, scale);
    // 四舍五入处理
    final rounded = roundTo(scale);
    if (rounded.v != v) return rounded.toStringAsFixed(scale);
    return '${neg ? '-' : ''}$intPart${scale > 0 ? '.$frac' : ''}';
  }

  /// 去掉多余尾零的普通表示（对应 BigDecimal.stripTrailingZeros().toPlainString()）。
  String plain() {
    var s = toStringAsFixed(8);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    }
    return s;
  }

  @override
  String toString() => plain();
}
