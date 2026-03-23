import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/presentation/bookings/detailsorder.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:custom_rating_bar/custom_rating_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewScreen extends StatefulWidget {
  final int orderId;
  final VoidCallback? onReviewSubmitted; // ✅ callback

  const ReviewScreen({
    super.key,
    required this.orderId,
    this.onReviewSubmitted,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final TextEditingController _commentController = TextEditingController();

  double _rating = 3;
  bool _isLoading = false;

  static const String baseUrl = 'https://YOUR_REAL_API_URL';
  Future<void> _submitReview() async {
    if (_commentController.text.trim().isEmpty) {
      _showMessage('Please write a comment', isError: true);
      return;
    }

    // 🔥 SHOW LOADER
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: BeautifulLoader(),
      ),
    );

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://canbridge.devarch-digital.com/api/customer/feedback'),
      );

      // 📦 BODY
      request.fields['order'] = widget.orderId.toString();
      request.fields['rating'] = _rating.toInt().toString();
      request.fields['content'] = _commentController.text.trim();

      // 🔐 ADD BEARER TOKEN
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('tokenClient');

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      final response = await request.send();

      // ❌ CLOSE LOADER FIRST
      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showMessage('Thank you for your feedback 💙');

        // 🔹 Notify previous page to refresh
        if (widget.onReviewSubmitted != null) {
          widget.onReviewSubmitted!();
        }

        Navigator.pop(context); // close review screen
      } else {
        final body = await response.stream.bytesToString();
        debugPrint('❌ Review error: $body');
        _showMessage('Failed to submit review', isError: true);
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint('❌ Exception: $e');
      _showMessage('Something went wrong', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? ColorConstants().secondaryColor
            : ColorConstants().primaryColor,
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants().thirdColor,
      body: Stack(
        children: [
          Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 80),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildCard(),
                ),
              ),
            ],
          ),
          if (_isLoading) _buildLoadingOverlay(),
        ],
      ),
    );
  }

  // ───────────────── HEADER ─────────────────
  Widget _buildHeader() {
    return Container(
      height: 220,
      width: double.infinity,
      padding: const EdgeInsets.only(top: 50, left: 20, right: 20),
      decoration: BoxDecoration(
        color: ColorConstants().primaryColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBackButton(),
          const SizedBox(height: 20),
          Text(
            'Leave a review',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: ColorConstants().white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Your feedback matters to us',
            style: TextStyle(
              color: ColorConstants().white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────── BACK BUTTON ─────────────────
  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: ColorConstants().white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          Icons.arrow_back_ios_new,
          size: 18,
          color: ColorConstants().white,
        ),
      ),
    );
  }

  // ───────────────── CARD ─────────────────
  Widget _buildCard() {
    return Transform.translate(
      offset: const Offset(0, -60),
      child: Container(
        padding: const EdgeInsets.all(22),
        margin: const EdgeInsets.only(bottom: 30),
        decoration: BoxDecoration(
          color: ColorConstants().white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              offset: const Offset(0, 10),
              color: ColorConstants().secondaryColor.withOpacity(0.15),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              'Rate your experience',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: ColorConstants().secondaryColor,
              ),
            ),
            const SizedBox(height: 16),
            RatingBar(
              filledIcon: Icons.star_rounded,
              emptyIcon: Icons.star_outline_rounded,
              filledColor: ColorConstants().primaryColor,
              emptyColor: ColorConstants().secondaryColor.withOpacity(0.3),
              initialRating: _rating,
              alignment: Alignment.center,
              size: 34,
              onRatingChanged: (value) {
                setState(() => _rating = value);
              },
            ),
            const SizedBox(height: 30),
            _buildCommentField(),
            const SizedBox(height: 30),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  // ───────────────── COMMENT ─────────────────
  Widget _buildCommentField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your comment',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: ColorConstants().secondaryColor,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _commentController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Share your experience',
            filled: true,
            fillColor: ColorConstants().thirdColor,
            contentPadding: const EdgeInsets.all(16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  // ───────────────── SUBMIT ─────────────────
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitReview,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: ColorConstants().primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
        ),
        child: const Text(
          'Submit Review',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ───────────────── LOADING ─────────────────
  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.25),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
