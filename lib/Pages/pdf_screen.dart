import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';

class PdfScreen extends StatelessWidget {
  final String assetPath;

  const PdfScreen({super.key, required this.assetPath});

  // the pdf viewer needs a real file path, so copy the asset into temp first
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
        // future runs the copy, builder shows error / spinner / pdf depending on how it went
        future: _copyToTemp(),
        builder: (context, snapshot) {
          // bad or missing pdf ends up here instead of crashing
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Sorry, this document could not be opened. '
                  'It may be missing or not a valid PDF.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          // still copying so show the spinner
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return PDFView(filePath: snapshot.data!);
        },
      ),
    );
  }
}
