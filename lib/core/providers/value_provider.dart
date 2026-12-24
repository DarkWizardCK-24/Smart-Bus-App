import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A plain settable value held in Riverpod (replacement for the legacy
/// `StateProvider`).
class ValueHolder<T> extends Notifier<T> {
  ValueHolder(this._initial);
  final T _initial;

  @override
  T build() => _initial;

  void set(T value) => state = value;
  T get value => state;
}

NotifierProvider<ValueHolder<T>, T> valueProvider<T>(T initial) =>
    NotifierProvider<ValueHolder<T>, T>(() => ValueHolder<T>(initial));
