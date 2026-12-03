import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';

class PdfScreen extends StatelessWidget {
  final String assetPath;

  const PdfScreen({super.key, required this.assetPath});

  Future<String> _copyToTemp() async {
    final data = await rootBundle.load(assetPath);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${assetPath.split('/').last}');
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    return file.path;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(assetPath.split('/').last)),
      body: FutureBuilder<String>(
        future: _copyToTemp(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Could not open PDF: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return PDFView(filePath: snapshot.data!);
        },
      ),
    );
  }
}
