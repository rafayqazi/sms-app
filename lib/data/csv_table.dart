class CsvTable {
  CsvTable(this.headers, this.rows);

  final List<String> headers;
  final List<Map<String, String>> rows;

  static const secretColumns = {
    'password_hash',
    'admin_password_hash',
  };

  static CsvTable parse(String input) {
    final matrix = _parseMatrix(input);
    if (matrix.isEmpty) return CsvTable(const [], const []);
    final headers = matrix.first.map((header) => header.trim()).toList();
    final rows = <Map<String, String>>[];
    for (final line in matrix.skip(1)) {
      if (line.every((cell) => cell.trim().isEmpty)) continue;
      final row = <String, String>{};
      for (var index = 0; index < headers.length; index++) {
        final header = headers[index];
        if (header.isEmpty || secretColumns.contains(header)) continue;
        row[header] = index < line.length ? line[index] : '';
      }
      rows.add(row);
    }
    return CsvTable(
      headers.where((header) => !secretColumns.contains(header)).toList(),
      rows,
    );
  }

  String encode() {
    final buffer = StringBuffer()..write(_encodeRow(headers));
    for (final row in rows) {
      buffer
        ..write('\n')
        ..write(_encodeRow([
          for (final header in headers) row[header] ?? '',
        ]));
    }
    buffer.write('\n');
    return buffer.toString();
  }

  static List<List<String>> _parseMatrix(String input) {
    final rows = <List<String>>[];
    final current = <String>[];
    final cell = StringBuffer();
    var inQuotes = false;

    for (var index = 0; index < input.length; index++) {
      final char = input[index];
      if (inQuotes) {
        if (char == '"') {
          if (index + 1 < input.length && input[index + 1] == '"') {
            cell.write('"');
            index++;
          } else {
            inQuotes = false;
          }
        } else {
          cell.write(char);
        }
        continue;
      }
      if (char == '"') {
        inQuotes = true;
      } else if (char == ',') {
        current.add(cell.toString());
        cell.clear();
      } else if (char == '\n') {
        current.add(cell.toString());
        cell.clear();
        rows.add(List<String>.of(current));
        current.clear();
      } else if (char != '\r') {
        cell.write(char);
      }
    }
    if (cell.isNotEmpty || current.isNotEmpty) {
      current.add(cell.toString());
      rows.add(List<String>.of(current));
    }
    return rows;
  }

  static String _encodeRow(List<String> cells) =>
      cells.map(_encodeCell).join(',');

  static String _encodeCell(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
