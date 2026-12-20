abstract interface class ScreenAwake {
  bool get available;

  Future<void> keepOn(bool on);
}
