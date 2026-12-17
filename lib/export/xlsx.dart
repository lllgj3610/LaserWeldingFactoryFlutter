import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:archive/archive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// 轻量 XLSX 生成器：直接写出符合 OOXML 规范的 .xlsx（真正的 Excel 文件），
/// 不依赖任何原生代码，Android / iOS 一致。
class XlsxSheet {
  final String name;
  final List<String> headers;
  final List<List<dynamic>> rows;
  XlsxSheet(this.name, this.headers, this.rows);
}

class XlsxExporter {
  static String timestamp() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${n.year}${two(n.month)}${two(n.day)}_${two(n.hour)}${two(n.minute)}${two(n.second)}';
  }

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static String _colName(int index) {
    var i = index;
    final sb = StringBuffer();
    while (i > 0) {
      final rem = (i - 1) % 26;
      sb.write(String.fromCharCode('A'.codeUnitAt(0) + rem));
      i = (i - 1) ~/ 26;
    }
    // 反转（单字母时无需处理，双字母需要）
    return sb.toString().split('').reversed.join();
  }

  static String _cellXml(String ref, dynamic value, int style) {
    final sAttr = style > 0 ? ' s="$style"' : '';
    if (value == null) return '<c r="$ref"$sAttr/>';
    if (value is num) return '<c r="$ref"$sAttr><v>$value</v></c>';
    final text = _esc(value.toString());
    return '<c r="$ref"$sAttr t="inlineStr"><is><t xml:space="preserve">$text</t></is></c>';
  }

  static String _sheetXml(XlsxSheet sheet) {
    final sb = StringBuffer();
    sb.write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>');
    sb.write(
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>',
    );
    sb.write('<row r="1">');
    for (var i = 0; i < sheet.headers.length; i++) {
      sb.write(_cellXml('${_colName(i + 1)}1', sheet.headers[i], 1));
    }
    sb.write('</row>');
    for (var r = 0; r < sheet.rows.length; r++) {
      final rowNum = r + 2;
      sb.write('<row r="$rowNum">');
      final row = sheet.rows[r];
      for (var c = 0; c < row.length; c++) {
        sb.write(_cellXml('${_colName(c + 1)}$rowNum', row[c], 0));
      }
      sb.write('</row>');
    }
    sb.write('</sheetData></worksheet>');
    return sb.toString();
  }

  static const String _stylesXml =
      '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts>
<fills count="1"><fill><patternFill patternType="none"/></fill></fills>
<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>
<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
<cellXfs count="2"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs>
</styleSheet>''';

  static Uint8List build(List<XlsxSheet> sheets) {
    final overrides = StringBuffer();
    final workbookSheets = StringBuffer();
    final rels = StringBuffer();
    for (var idx = 0; idx < sheets.length; idx++) {
      final n = idx + 1;
      overrides.write(
        '<Override PartName="/xl/worksheets/sheet$n.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>',
      );
      var name = sheets[idx].name.replaceAll(RegExp(r'[\\/*?\[\]:]'), '_');
      if (name.length > 31) name = name.substring(0, 31);
      if (name.isEmpty) name = 'Sheet$n';
      workbookSheets.write(
        '<sheet name="${_esc(name)}" sheetId="$n" r:id="rId$n"/>',
      );
      rels.write(
        '<Relationship Id="rId$n" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" '
        'Target="worksheets/sheet$n.xml"/>',
      );
    }
    final contentTypes =
        '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="xml" ContentType="application/xml"/>
<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
$overrides
</Types>''';
    final workbook = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
<sheets>$workbookSheets</sheets></workbook>''';
    final wbRels =
        '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
$rels
<Relationship Id="rId${sheets.length + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>''';
    const rootRels = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>''';

    final archive = Archive();
    void put(String path, String content) {
      final bytes = utf8.encode(content);
      archive.addFile(ArchiveFile(path, bytes.length, bytes));
    }

    put('[Content_Types].xml', contentTypes);
    put('_rels/.rels', rootRels);
    put('xl/workbook.xml', workbook);
    put('xl/_rels/workbook.xml.rels', wbRels);
    put('xl/styles.xml', _stylesXml);
    for (var i = 0; i < sheets.length; i++) {
      put('xl/worksheets/sheet${i + 1}.xml', _sheetXml(sheets[i]));
    }
    final encoded = ZipEncoder().encode(archive);
    return Uint8List.fromList(encoded ?? <int>[]);
  }

  static Future<File> generate(String fileName, List<XlsxSheet> sheets) async {
    final dir = await getTemporaryDirectory();
    final safe = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final name = safe.endsWith('.xlsx') ? safe : '$safe.xlsx';
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(build(sheets), flush: true);
    return file;
  }

  /// 调起系统分享（Android 分享面板 / iOS 分享表单），由用户选择保存或发送位置。
  static Future<bool> share(File file, {String? subject}) async {
    try {
      await Share.shareXFiles(
        [
          XFile(
            file.path,
            mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
        ],
        subject: subject ?? file.uri.pathSegments.last,
        sharePositionOrigin: const Rect.fromLTWH(0, 0, 1, 1),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
