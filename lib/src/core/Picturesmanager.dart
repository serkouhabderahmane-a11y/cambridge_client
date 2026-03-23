import 'dart:io';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:image_picker/image_picker.dart';

class UploadFieldWidget extends StatelessWidget {
  final String hintText;
  final VoidCallback onTap;
  final List<String>? selectedImages;
  final double borderRadius;
  final Color borderColor;
  final Color backgroundColor;
  final TextStyle? hintTextStyle;
  final double verticalPadding;
  final double horizontalPadding;
  final double imageSize;
  final bool withMargin; // NEW PARAMETER

  const UploadFieldWidget({
    super.key,
    required this.hintText,
    required this.onTap,
    this.selectedImages,
    this.borderRadius = 12,
    this.borderColor = const Color(0xFFBDBDBD),
    this.backgroundColor = Colors.white,
    this.hintTextStyle,
    this.verticalPadding = 20,
    this.horizontalPadding = 16,
    this.imageSize = 70,
    this.withMargin = true, // DEFAULT: show margin
  });

  @override
  Widget build(BuildContext context) {
    final images = selectedImages ?? [];

    return GestureDetector(
      onTap: onTap,
      child: images.isEmpty
          ? Container(
              margin: withMargin
                  ? const EdgeInsets.symmetric(horizontal: 16)
                  : EdgeInsets.zero,
              padding: EdgeInsets.symmetric(
                  vertical: verticalPadding, horizontal: horizontalPadding),
              decoration: BoxDecoration(
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(borderRadius),
                color: backgroundColor,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(Icons.add, color: Colors.grey.shade400, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    hintText,
                    style: hintTextStyle ??
                        TextStyle(
                          fontSize: responsiveFontSize13,
                          color: Colors.grey.shade400,
                        ),
                  ),
                ],
              ),
            )
          : Row(
              children: [
                if (withMargin) const SizedBox(width: 20),
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(images.first),
                        width: 168,
                        height: 108,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (images.length > 1)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${images.length}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: responsiveFontSize11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    width: 168,
                    height: 108,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Colors.grey.shade400),
                        const SizedBox(height: 4),
                        Text(
                          "Add more",
                          style: TextStyle(
                              fontSize: 10, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class MediaManagerPage extends StatefulWidget {
  final List<String> initialMedia;

  const MediaManagerPage({super.key, required this.initialMedia});

  @override
  _MediaManagerPageState createState() => _MediaManagerPageState();
}

class _MediaManagerPageState extends State<MediaManagerPage> {
  List<String> media = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    media = List<String>.from(widget.initialMedia);

    if (media.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => addImage());
    }
  }

  Future<void> addImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        media.add(pickedFile.path);
      });
    }
  }

  void removeImage(int index) {
    setState(() {
      media.removeAt(index);
    });
  }

  Widget _buildImage(String path) {
    final isNetwork = path.startsWith('http');
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: isNetwork
          ? Image.network(path, fit: BoxFit.cover, width: double.infinity)
          : Image.file(File(path), fit: BoxFit.cover, width: double.infinity),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Upload Photos",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: addImage,
            icon: const Icon(Icons.add, color: Colors.black),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: media.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          return Stack(
            children: [
              _buildImage(media[index]),
              Positioned(
                top: 6,
                right: 6,
                child: GestureDetector(
                  onTap: () => removeImage(index),
                  child: const CircleAvatar(
                    backgroundColor: Colors.black54,
                    radius: 16,
                    child: Icon(Icons.delete, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: 16,
        ),
        child: ElevatedButton(
          onPressed: () {
            Navigator.pop(context, media);
          },
          style: ElevatedButton.styleFrom(
            shape: const StadiumBorder(),
            minimumSize: const Size(double.infinity, 48),
            backgroundColor: Colors.blue,
            elevation: 4,
          ),
          child: const Text(
            "Save",
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
