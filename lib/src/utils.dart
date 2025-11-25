// ignore_for_file: unused_element

part of '../entao_modbus.dart';

//[start, end)
int crcModbus(List<int> bytes, {int start = 0, int end = 0}) {
  int crc = 0xffff;
  int poly = 0xa001;
  if (end <= 0) end = bytes.length;
  for (int i = start; i < end; ++i) {
    int byte = bytes[i];
    crc = crc ^ byte;
    for (int n = 0; n <= 7; n++) {
      int carry = crc & 0x01;
      crc = crc >> 1;
      if (carry == 0x1) {
        crc = crc ^ poly;
      }
    }
  }
  return crc & 0xFFFF;
}

bool crcModbusCheck(List<int> bytes) {
  if (bytes.length < 3) return false;
  int v = crcModbus(bytes, start: 0, end: bytes.length - 2);
  return v.low0 == bytes.lastValue(1) && v.low1 == bytes.last;
  // return v == makeShort(low: bytes[bytes.length - 2], hight: bytes[bytes.length - 1]);
}

/// lower first.
/// bitPack([1,1,0,0, 0,0,0,0]) => [0x03]
List<int> _packBits(List<int> values) {
  List<int> results = [];
  int a = 0;
  for (int i = 0; i < values.length; ++i) {
    int m = i % 8;
    if (m == 0) {
      a = values[i];
    } else {
      a = a | (values[i] << m);
    }
    if (m == 7 || i == values.length - 1) {
      results.add(a);
    }
  }
  return results;
}

//bitValues([0x03]) => [1100 0000]
List<int> _expandBits(List<int> bytes, {bool lowFirst = true}) {
  List<int> results = List<int>.filled(bytes.length * 8, 0);
  for (int i = 0; i < bytes.length; ++i) {
    for (int k = 0; k < 8; ++k) {
      if (lowFirst) {
        results[i * 8 + k] = ((bytes[i] >> k) & 0x01);
      } else {
        results[i * 8 + k] = ((bytes[i] >> (7 - k)) & 0x01);
      }
    }
  }
  return results;
}

Never _raise(Object msg) {
  throw Exception(msg);
}

extension _IntExts on int {
  // 返回 0 或 1
  int bitGet(int bit) {
    return ((1 << bit) & this) == 0 ? 0 : 1;
  }

  int bitSet1(int bit) {
    return this | (1 << bit);
  }

  int bitSet0(int bit) {
    return this & ~(1 << bit);
  }

  int bitSet(int bit, int value) {
    assert(value == 0 || value == 1);
    if (value == 0) {
      return bitSet0(bit);
    } else {
      return bitSet1(bit);
    }
  }

  int get low0 => this & 0xff;

  int get low1 => (this >> 8) & 0xff;

  int get low2 => (this >> 16) & 0xff;

  int get low3 => (this >> 24) & 0xff;

  bool hasAllBit(int b) {
    return this & b == b;
  }

  bool hasAnyBit(int b) {
    return this & b != 0;
  }
}

int _makeShort({required int low, required int hight}) {
  return ((hight & 0xFF) << 8) | (low & 0xFF);
}

class _Hex {
  _Hex._();

  /// '0' + x  or  'a' + x - 10
  static int _hex4(int v) {
    int x = v & 0x0F;
    return x < 10 ? 48 + x : 87 + x;
  }

  static String encodeByte(int value) {
    return String.fromCharCodes([_hex4(value >> 4), _hex4(value)]);
  }

  static String encodeShort(int value) {
    return String.fromCharCodes([_hex4(value >> 12), _hex4(value >> 8), _hex4(value >> 4), _hex4(value)]);
  }

  static String encodeInt(int value, {int bytes = 8}) {
    List<int> codes = [];
    if (bytes <= 0) bytes = 8;
    for (int i = bytes; i > 0; --i) {
      codes.add(_hex4(value >> (i * 8 - 4)));
      codes.add(_hex4(value >> (i * 8 - 8)));
    }
    return String.fromCharCodes(codes);
  }

  static String encodeBytes(List<int> data) {
    List<int> codes = [];
    for (int n in data) {
      codes.add(_hex4(n >> 4));
      codes.add(_hex4(n));
    }
    return String.fromCharCodes(codes);
  }

  static String encode(int value, {int bytes = 0}) {
    return encodeInt(value, bytes: bytes);
  }
}

extension _ListExtensions<E> on List<E> {
  List<E> operator <<(E e) {
    add(e);
    return this;
  }

  E? getOr(int index) {
    if (index >= 0 && index < length) return elementAt(index);
    return null;
  }

  /// 0,1,2,3
  E? lastValue([int index = 0]) {
    return getOr(length - 1 - index);
  }
}
