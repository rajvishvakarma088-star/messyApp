import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/attendance_provider.dart';

class AttendanceScannerScreen extends ConsumerStatefulWidget {
  const AttendanceScannerScreen({super.key});

  @override
  ConsumerState<AttendanceScannerScreen> createState() =>
      _AttendanceScannerScreenState();
}

class _AttendanceScannerScreenState
    extends ConsumerState<AttendanceScannerScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _isProcessing = false;
  late AnimationController _animController;
  late Animation<double> _laserAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _laserAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleQrCode(String qrData) async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
    });

    // QR format: mess_attendance_qr:<messId>:<date>:<meal>
    final parts = qrData.split(':');
    if (parts.length != 4 || parts[0] != 'mess_attendance_qr') {
      _showFeedbackDialog(
        title: 'Invalid QR Code ❌',
        message: 'This QR code is not recognized by Gharka Mess attendance system.',
        isSuccess: false,
      );
      return;
    }

    final scannedMessId = parts[1];
    final scannedDate = parts[2];
    final scannedMeal = parts[3];

    final userProfile = ref.read(userProfileProvider).value;
    final currentMember = ref.read(currentMemberProvider).value;

    if (userProfile == null || currentMember == null) {
      _showFeedbackDialog(
        title: 'Authentication Error 🔒',
        message: 'User details not found. Please log in again.',
        isSuccess: false,
      );
      return;
    }

    if (userProfile.messId != scannedMessId) {
      _showFeedbackDialog(
        title: 'Wrong Mess 🏪',
        message: 'This attendance QR code belongs to another mess. Please scan the QR code displayed by your own mess owner.',
        isSuccess: false,
      );
      return;
    }

    try {
      final attendanceService = ref.read(attendanceServiceProvider);
      await attendanceService.markAttendance(
        messId: scannedMessId,
        date: scannedDate,
        memberId: currentMember.id,
        meal: scannedMeal,
        status: 'ate',
        markedBy: userProfile.uid,
        memberName: currentMember.name,
      );

      // Invalidate today attendance provider to refresh UI immediately
      ref.invalidate(todayAttendanceProvider);

      _showFeedbackDialog(
        title: 'Attendance Marked! 🎉',
        message: 'Successfully marked as Present ("Ate") for ${scannedMeal[0].toUpperCase()}${scannedMeal.substring(1)} meal today.',
        isSuccess: true,
      );
    } catch (e) {
      _showFeedbackDialog(
        title: 'Marking Failed ⚠️',
        message: e.toString().replaceAll('Exception:', '').trim(),
        isSuccess: false,
      );
    }
  }

  void _showFeedbackDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    final colors = context.colors;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.headingMedium(context, color: colors.text),
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge(context, color: colors.text2),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isSuccess ? colors.green : colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss Dialog
                if (isSuccess) {
                  Navigator.of(this.context).pop(); // Exit scan screen
                } else {
                  setState(() {
                    _isProcessing = false;
                  });
                }
              },
              child: Text(
                isSuccess ? 'Awesome' : 'Try Again',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scanWindowSize = MediaQuery.of(context).size.width * 0.7;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          'Scan Attendance QR',
          style: AppTextStyles.headingMedium(context, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _scannerController,
              builder: (context, state, child) {
                final isTorchOn = state.torchState == TorchState.on;
                return Icon(
                  isTorchOn ? Icons.flash_on : Icons.flash_off,
                  color: isTorchOn ? Colors.yellow : Colors.grey,
                );
              },
            ),
            onPressed: () {
              try {
                _scannerController.toggleTorch();
              } catch (_) {}
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.flip_camera_ios_outlined,
              color: Colors.white,
            ),
            onPressed: () {
              try {
                _scannerController.switchCamera();
              } catch (_) {}
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. Mobile Scanner View
          MobileScanner(
            controller: _scannerController,
            onDetect: (capture) {
              if (_isProcessing) return;
              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                _handleQrCode(barcodes.first.rawValue!);
              }
            },
          ),

          // 2. Custom Scanning Overlay Mask
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;

              final double left = (width - scanWindowSize) / 2;
              final double top = (height - scanWindowSize) / 2;

              return Stack(
                children: [
                  // Semi-transparent overlay surrounding the scanner window
                  ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      Colors.black.withValues(alpha: 0.6),
                      BlendMode.srcOut,
                    ),
                    child: Stack(
                      children: [
                        Container(
                          color: Colors.black,
                        ),
                        Align(
                          alignment: Alignment.center,
                          child: Container(
                            width: scanWindowSize,
                            height: scanWindowSize,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Scanner Window Corners/Border
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: scanWindowSize,
                      height: scanWindowSize,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: colors.yellow,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),

                  // Moving laser animation inside the window
                  Positioned(
                    top: top + 4,
                    left: left + 12,
                    right: left + 12,
                    child: AnimatedBuilder(
                      animation: _laserAnimation,
                      builder: (context, child) {
                        final laserTopOffset =
                            _laserAnimation.value * (scanWindowSize - 8);
                        return Transform.translate(
                          offset: Offset(0, laserTopOffset),
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              color: colors.yellow,
                              borderRadius: BorderRadius.circular(2),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.yellow.withValues(alpha: 0.8),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Helper Guidance Caption
                  Positioned(
                    bottom: 80,
                    left: 24,
                    right: 24,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colors.cardBorder,
                        ),
                      ),
                      child: Text(
                        'Align the Mess QR code inside the box to check in for today\'s meal.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 13,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
