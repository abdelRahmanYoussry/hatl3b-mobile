extension SafeList<E> on List<E> {
  E? safeElementAt(int index) => (index >= 0 && index < length) ? this[index] : null;

  E? get safeFirst => isNotEmpty ? first : null;

  E? get safeLast => isNotEmpty ? last : null;

  E? safeFirstWhere(bool Function(E e) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}

extension EnumByName<E extends Enum> on Iterable<E> {
  E? safeByName(String? name) {
    for (final e in this) {
      if (e.name == name) return e;
    }
    return null;
  }
}
