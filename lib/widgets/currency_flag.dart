import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

import '../core/models/currency.dart';
import 'app_theme.dart';

class CurrencyFlag extends StatefulWidget {
  const CurrencyFlag({
    super.key,
    required this.currency,
    required this.width,
    required this.height,
    required this.placeholderColor,
  });

  final Currency currency;
  final double width;
  final double height;
  final Color placeholderColor;

  @override
  State<CurrencyFlag> createState() => _CurrencyFlagState();
}

class _CurrencyFlagState extends State<CurrencyFlag> {
  Future<String?>? _storageUrl;

  @override
  void didUpdateWidget(CurrencyFlag oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currency.code != widget.currency.code ||
        oldWidget.currency.flagUrl != widget.currency.flagUrl) {
      _storageUrl = null;
    }
  }

  Future<String?> _getStorageUrl() async {
    final code = widget.currency.code.trim().toLowerCase();
    final url = widget.currency.flagUrl.trim();
    try {
      final storage = FirebaseStorage.instance;
      if (url.startsWith('gs://')) {
        return await storage.refFromURL(url).getDownloadURL();
      }
      if (url.startsWith('currency_flags/')) {
        return await storage.ref(url).getDownloadURL();
      }
      if (code.startsWith('x') || !RegExp(r'^[a-z]{3}$').hasMatch(code)) {
        return null;
      }
      return await storage
          .ref('currency_flags/${code.substring(0, 2)}.png')
          .getDownloadURL();
    } on FirebaseException catch (error) {
      debugPrint('Currency flag ($code): ${error.code}');
      return null;
    } on ArgumentError {
      debugPrint('Invalid Storage path for currency flag ($code)');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: widget.width,
      height: widget.height,
      color: context.colors.elevated,
      child: Icon(Icons.flag_outlined, color: widget.placeholderColor),
    );

    Widget storageImage() => FutureBuilder<String?>(
      future: _storageUrl ??= _getStorageUrl(),
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (snapshot.connectionState != ConnectionState.done || url == null) {
          return placeholder;
        }
        return _image(url, (context, error, stackTrace) => placeholder);
      },
    );

    final url = widget.currency.flagUrl.trim();
    final uri = Uri.tryParse(url);
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty) {
      return _image(url, (context, error, stackTrace) => storageImage());
    }
    return storageImage();
  }

  Widget _image(String url, ImageErrorWidgetBuilder errorBuilder) {
    return Image.network(
      url,
      width: widget.width,
      height: widget.height,
      fit: BoxFit.cover,
      errorBuilder: errorBuilder,
    );
  }
}
