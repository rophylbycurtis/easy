import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'home_screen.dart';
import 'package:iconsax/iconsax.dart';

class OtpPage extends StatefulWidget {
  final String phoneNumber;

  const OtpPage({super.key, required this.phoneNumber});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage>
    with SingleTickerProviderStateMixin {
  final List<TextEditingController> _controllers =
  List.generate(4, (_) => TextEditingController());

  final List<FocusNode> _focusNodes =
  List.generate(4, (_) => FocusNode());

  late AnimationController _animationController;

  bool _isVerifying = false;
  String? _errorText;
  bool _isSuccess = false;

  int _resendSeconds = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );

    _startResendTimer();

    // Auto-focus first OTP box
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes.first.requestFocus();
    });
  }

  void _startResendTimer() {
    _resendSeconds = 30;
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds == 0) {
        timer.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  String get _enteredOtp =>
      _controllers.map((c) => c.text).join();

  void _verifyOtp() async {
    FocusScope.of(context).unfocus();

    if (_enteredOtp.length < 4) {
      setState(() => _errorText = 'Enter the 4-digit code');
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorText = null;
      _isSuccess = false;
    });

    await Future.delayed(const Duration(seconds: 1));

    if (_enteredOtp == '1234') {
      setState(() {
        _isSuccess = true;
        _isVerifying = false;
      });

      await Future.delayed(const Duration(milliseconds: 600));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
      );
    } else {
      setState(() {
        _errorText = 'Invalid code. Please try again.';
        _isVerifying = false;
      });
    }
  }


  Widget _otpBox(int index) {
    return AnimatedBuilder(
      animation: _focusNodes[index],
      builder: (context, child) {
        final isFocused = _focusNodes[index].hasFocus;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 60,
          height: 60,
          transform: Matrix4.identity()
            ..scaleByDouble(
                isFocused ? 1.05 : 1.0,
                isFocused ? 1.05 : 1.0,
                1.0,
                1.0,
            ),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isFocused
                  ? Colors.red
                  : Colors.grey.shade400,
              width: isFocused ? 2 : 1,
            ),
            boxShadow: isFocused
                ? [
              BoxShadow(
                color: Colors.red.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ]
                : [],
          ),
          child: TextField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            keyboardType: TextInputType.number,
            maxLength: 1,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            decoration: const InputDecoration(
              counterText: '',
              border: InputBorder.none,
            ),
            onChanged: (value) {
              if (value.isNotEmpty && index < 3) {
                _focusNodes[index + 1].requestFocus();
              } else if (value.isEmpty && index > 0) {
                _focusNodes[index - 1].requestFocus();
              }
            },
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();

    for (final c in _controllers) {
      c.dispose();
    }

    for (final f in _focusNodes) {
      f.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF1F1),
              Colors.white,
            ],
          ),
        ),
      child:SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Phone icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Iconsax.mobile,
                    size: 70,
                    color: Colors.red,
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Verify OTP',
                  style: TextStyle(
                    fontSize: 25,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),


                const SizedBox(height: 10),

                const Text(
                  'Enter the 4-digit code sent to',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  widget.phoneNumber,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 32),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children:
                  List.generate(4, (i) => _otpBox(i)),
                ),

                const SizedBox(height: 12),

                if (_errorText != null)
                  Text(
                    _errorText!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                if (_isSuccess)
                  const Text(
                    '✔ Code verified successfully',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed:
                    _isVerifying ? null : _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: _isVerifying
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    )
                        : const Text(
                      'VERIFY OTP',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                TextButton(
                  onPressed: _resendSeconds == 0
                      ? _startResendTimer
                      : null,
                  child: Text(
                    _resendSeconds == 0
                        ? 'Resend code'
                        : 'Resend in $_resendSeconds s',
                    style: TextStyle(
                      color: _resendSeconds == 0
                          ? Colors.red
                          : Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(height: 50),

                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                    children: [
                      const TextSpan(text: 'Having trouble? '),
                      TextSpan(
                        text: 'Contact customer support',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            // support action later
                          },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 50,), //distance from top

                Center(
                  child: Image.asset(
                    'assets/images/easylogo.png',
                    height: 70,
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
