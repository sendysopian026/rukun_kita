import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class BuktiImage extends StatelessWidget {
  final String data; // teks base64 dari Firestore
  const BuktiImage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final bytes = _decode();
    if (bytes == null) {
      return const Text('Foto bukti tidak dapat ditampilkan.');
    }

    return GestureDetector(
      onTap: () => showDialog(
        context: context,
        builder: (_) => Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  child: Image.memory(bytes),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          color: AppColors.ink.withValues(alpha: 0.05),
          constraints: const BoxConstraints(maxHeight: 280),
          width: double.infinity,
          child: Image.memory(bytes, fit: BoxFit.contain),
        ),
      ),
    );
  }

  Uint8List? _decode() {
    try {
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }
}