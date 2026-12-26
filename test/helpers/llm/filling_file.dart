import 'dart:io';

class FillingFile implements RandomAccessFile {
  final RandomAccessFile _file;
  int capacity;
  bool closed = false;

  FillingFile(this._file, this.capacity);

  @override
  Future<RandomAccessFile> writeFrom(
    List<int> buffer, [
    int start = 0,
    int? end,
  ]) async {
    final length = (end ?? buffer.length) - start;
    if (length > capacity) {
      throw const FileSystemException(
        'Write failed',
        'test-model.gguf.part',
        OSError('No space left on device', 28),
      );
    }
    capacity -= length;
    await _file.writeFrom(buffer, start, end);
    return this;
  }

  @override
  Future<void> close() async {
    closed = true;
    await _file.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
