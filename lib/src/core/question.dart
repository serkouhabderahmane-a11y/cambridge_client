import 'dart:async';

import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:video_player/video_player.dart';

class QuestionMarkFAB extends StatefulWidget {
  const QuestionMarkFAB({super.key});

  @override
  _QuestionMarkFABState createState() => _QuestionMarkFABState();
}

class _QuestionMarkFABState extends State<QuestionMarkFAB> {
  bool _isWhite = false; // Track the current color state
  late Timer _colorChangeTimer;

  @override
  void initState() {
    super.initState();
    _startColorChange();
  }

  // Start changing colors every 2 seconds
  void _startColorChange() {
    _colorChangeTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      setState(() {
        _isWhite = !_isWhite; // Toggle between true and false
      });
    });
  }

  @override
  void dispose() {
    _colorChangeTimer.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Open the dialog when the circle is tapped
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return const VideoDialog();
          },
        );
      },
      child: AnimatedContainer(
        duration: const Duration(seconds: 2), // 2-second transition
        curve: Curves.easeInOut, // Smooth easing curve
        width: 60.0, // Width of the circle
        height: 60.0, // Height of the circle
        decoration: BoxDecoration(
          color: _isWhite ? Colors.white : ColorConstants().primaryColor,
          shape: BoxShape.circle, // Make the container circular
        ),
        child: Icon(
          Icons.help_outline, // Question mark icon
          color: _isWhite ? ColorConstants().primaryColor : Colors.white,
          size: 30.0, // Icon size
        ),
      ),
    );
  }
}

class VideoDialog extends StatefulWidget {
  const VideoDialog({super.key});

  @override
  _VideoDialogState createState() => _VideoDialogState();
}

class _VideoDialogState extends State<VideoDialog> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    // Initialize the video controller with your video URL
    _controller = VideoPlayerController.network(
      'https://www.devarch.com/your-video.mp4', // Replace with your video URL
    )..initialize().then((_) {
        // Ensure the first frame is shown when the video is ready
        setState(() {});
      });
  }

  @override
  void dispose() {
    super.dispose();
    // Dispose of the video controller when the widget is destroyed
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Video Help'),
      content: _controller.value.isInitialized
          ? AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            )
          : const Center(child: CircularProgressIndicator()),
      actions: [
        TextButton(
          onPressed: () {
            // Play/Pause video when button is clicked
            setState(() {
              if (_controller.value.isPlaying) {
                _controller.pause();
              } else {
                _controller.play();
              }
            });
          },
          child: Icon(
            _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
          ),
        ),
        TextButton(
          onPressed: () {
            // Close the dialog when the user is done
            Navigator.of(context).pop();
          },
          child: const Text('Close'),
        ),
      ],
    );
  }
}
