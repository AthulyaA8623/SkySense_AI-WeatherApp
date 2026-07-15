import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skysense_ai/providers/app_state_providers.dart';
import 'package:skysense_ai/services/chat_service.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'package:skysense_ai/theme/typography/app_typography.dart';
import 'package:skysense_ai/providers/chat_provider.dart';
import 'package:skysense_ai/models/chat_message.dart';
import 'shared_ai_bot_painter.dart';

import 'dart:async';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class AiBotChatDialog extends ConsumerStatefulWidget {
  const AiBotChatDialog({super.key});

  @override
  ConsumerState<AiBotChatDialog> createState() => _AiBotChatDialogState();
}

class _AiBotChatDialogState extends ConsumerState<AiBotChatDialog>
    with SingleTickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _animationController;
  final _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  bool _isTranscribing = false;
  Timer? _recordingTimer;
  int _recordDuration = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
    // Scroll to bottom when initially opened if there's history
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    _animationController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  bool _isLoading = false;

  Future<void> _startRecording() async {
    debugPrint('Starting recording...');
    try {
      final hasPermission = await _audioRecorder.hasPermission();
      if (hasPermission) {
        String? path;
        if (!kIsWeb) {
          final dir = await getTemporaryDirectory();
          path = '${dir.path}/skysense_audio.m4a';
        }
        
        await _audioRecorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc, // aacLc is more universally supported for file recording
            sampleRate: 16000,
          ),
          path: path ?? '', // Web doesn't need path, but start requires non-null
        );

        setState(() {
          _isRecording = true;
          _recordDuration = 0;
          _recordingTimer?.cancel();
          _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
            setState(() => _recordDuration++);
          });
        });
      }
    } catch (e) {
      debugPrint('Error starting record: $e');
    }
  }

  Future<void> _cancelRecording() async {
    debugPrint('Cancelling recording...');
    _recordingTimer?.cancel();
    try {
      await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _recordDuration = 0;
      });
    } catch (e) {
      debugPrint('Error cancelling record: $e');
    }
  }

  Future<void> _stopRecording() async {
    debugPrint('Stopping recording...');
    _recordingTimer?.cancel();

    // Safety: If the user just tapped the button (recording < 1 second), discard and guide them
    if (_isRecording && _recordDuration < 1) {
      debugPrint('Recording too short.');
      try {
        await _audioRecorder.stop();
      } catch (_) {}
      setState(() {
        _isRecording = false;
        _recordDuration = 0;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please hold the microphone button to record your voice.'),
            duration: Duration(seconds: 2),
            backgroundColor: Color(0xFF1E293B),
          ),
        );
      }
      return;
    }

    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _isTranscribing = true;
      });

      if (path != null && path.isNotEmpty) {
        Uint8List bytes;
        if (kIsWeb) {
          final response = await http.get(Uri.parse(path));
          bytes = response.bodyBytes;
        } else {
          bytes = await File(path).readAsBytes();
        }

        final transcription = await ChatService().transcribeAudioBytes(
          bytes,
          'audio/mp4', // aac is usually in mp4 container
        );
        if (transcription != null && transcription.isNotEmpty && mounted) {
          setState(() => _messageController.text = transcription);
        }
      }
    } catch (e) {
      debugPrint('Error stopping record: $e');
    } finally {
      if (mounted) setState(() => _isTranscribing = false);
    }
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isLoading) return;

    final chatNotifier = ref.read(chatProvider.notifier);

    setState(() {
      _messageController.clear();
      _isLoading = true;
    });
    chatNotifier.addMessage(ChatMessage(text: text, isUser: true, timestamp: DateTime.now()));

    _scrollToBottom();

    // Get the current location from Riverpod weatherProvider
    final weatherState = ref.read(weatherProvider);
    final currentLocation = (weatherState.location == '...' || weatherState.location.isEmpty) 
        ? null 
        : weatherState.location;

    // Get the sessionId from chatProvider
    final sessionId = ref.read(chatProvider).sessionId;

    // Call the real backend API with sessionId
    final reply = await ChatService().sendMessage(text, location: currentLocation, sessionId: sessionId);

    if (mounted) {
      chatNotifier.addMessage(ChatMessage(text: reply, isUser: false, timestamp: DateTime.now()));
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 600;
    final keyboardHeight = mediaQuery.viewInsets.bottom;

    // Remove Dialog wrapper. Return a Padding that adjusts for keyboard,
    // containing the static-height chat interface.
    return Padding(
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: FadeTransition(
        opacity: _animationController,
        child: Container(
          // On mobile, take full width. On desktop, constrain width.
          width: isMobile ? double.infinity : 600,
          // Give it a fixed height or let it expand to available space?
          // The user wants it "static not scrollabe dalog outer box, inside as usauky scroll".
          // We can use a fixed height like the old dialog, or let it take available height.
          // Since it's inside a SingleChildScrollView in home_screen (for non-forecast tabs),
          // we need a fixed height so the ListView inside it can expand.
          height: isMobile ? 700 : 800,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: AppRadius.cardLarge,
            border: Border.all(
              color: AppColors.primaryBlue.withValues(alpha: 0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header
              _buildHeader(),
              // Messages - scrollable internally
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  itemCount: ref.watch(chatProvider).messages.length + (_isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    final chatState = ref.watch(chatProvider);
                    // Show typing indicator as the last item when loading
                    if (_isLoading && index == chatState.messages.length) {
                      return const _TypingIndicator();
                    }
                    final message = chatState.messages[index];
                    return _MessageBubble(message: message);
                  },
                ),
              ),
              // Input - fixed at the bottom of the box.
              _buildInputArea(isMobile),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withValues(alpha: 0.08),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        border: Border(
          bottom: BorderSide(
            color: AppColors.primaryBlue.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // AI Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppRadius.cardLarge,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: CustomPaint(
              size: const Size(34, 34),
              painter: AiBotPainter(),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Title and subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Weather Assistant',
                  style: AppTypography.heading3.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Powered by SkySense AI',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }



  Widget _buildInputArea(bool isMobile) {
    final double inputHeight = _isRecording ? 140.0 : 80.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: inputHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.black.withValues(alpha: 0.05),
            width: 1,
          ),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. STANDARD TEXT INPUT AREA (fades out when recording)
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _isRecording ? 0.0 : 1.0,
            child: IgnorePointer(
              ignoring: _isRecording,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.05),
                        borderRadius: AppRadius.cardLarge,
                        border: Border.all(
                          color: AppColors.primaryBlue.withValues(alpha: 0.15),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _messageController,
                        maxLines: 1,
                        textInputAction: TextInputAction.send,
                        decoration: InputDecoration(
                          hintText: _isTranscribing ? 'Transcribing...' : 'Ask anything about today\'s weather...',
                          hintStyle: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                        ),
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48 + AppSpacing.md + AppSpacing.sm + 48), // Leave space for Mic and Send buttons
                ],
              ),
            ),
          ),

          // 2. RECORDING AREA: WAVEFORM & TIMER (fades in when recording)
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _isRecording ? 1.0 : 0.0,
            child: IgnorePointer(
              ignoring: !_isRecording,
              child: Align(
                alignment: Alignment.topCenter,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Simple Fake Waveform
                    SizedBox(
                      height: 24,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: List.generate(20, (index) {
                          final isTall = (index % 3 == 0) || (index % 5 == 0);
                          final isMid = index % 2 == 0;
                          return Container(
                            width: 3,
                            height: isTall ? 20 : (isMid ? 12 : 6),
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    // Timer Text
                    Text(
                      _formatDuration(_recordDuration),
                      style: AppTypography.heading3.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. RECORDING CONTROLS: CANCEL BUTTON (fades in when recording)
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _isRecording ? 1.0 : 0.0,
            child: IgnorePointer(
              ignoring: !_isRecording,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: SizedBox(
                  height: 48,
                  child: TextButton.icon(
                    onPressed: _cancelRecording,
                    icon: const Icon(Icons.close_rounded, color: Colors.redAccent, size: 20),
                    label: Text(
                      'Cancel',
                      style: AppTypography.bodyMedium.copyWith(color: Colors.redAccent, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 4. RECORDING CONTROLS: SEND AUDIO BUTTON (fades in when recording)
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _isRecording ? 1.0 : 0.0,
            child: IgnorePointer(
              ignoring: !_isRecording,
              child: Align(
                alignment: Alignment.bottomRight,
                child: SizedBox(
                  height: 48,
                  child: TextButton.icon(
                    onPressed: _stopRecording,
                    icon: const Text(''), // Workaround to put icon on right
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Send',
                          style: AppTypography.bodyMedium.copyWith(color: const Color(0xFF1E293B), fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.send_rounded, color: Color(0xFF1E293B), size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 5. STANDARD SEND BUTTON (aligned to right, hidden when recording)
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _isRecording ? 0.0 : 1.0,
            child: IgnorePointer(
              ignoring: _isRecording,
              child: Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryBlue, AppColors.c_ff4466dd],
                    ),
                    borderRadius: AppRadius.cardLarge,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: AppRadius.cardLarge,
                      onTap: _sendMessage,
                      splashColor: Colors.white.withValues(alpha: 0.2),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 6. THE PERSISTENT MIC BUTTON (Animates position, size, and style!)
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: _isRecording ? Alignment.bottomCenter : Alignment.bottomRight,
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              padding: EdgeInsets.only(right: _isRecording ? 0.0 : 48 + AppSpacing.md),
            child: Listener(
              onPointerDown: isMobile ? (_) => _startRecording() : null,
              onPointerUp: isMobile ? (_) => _stopRecording() : null,
              child: GestureDetector(
                onTap: !isMobile ? () {
                  if (_isRecording) {
                    _stopRecording();
                  } else {
                    _startRecording();
                  }
                } : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: _isRecording ? 56 : 48,
                  height: _isRecording ? 56 : 48,
                  decoration: BoxDecoration(
                    color: _isRecording ? const Color(0xFF1E293B) : Colors.grey.withValues(alpha: 0.1),
                    shape: BoxShape.rectangle,
                    borderRadius: _isRecording ? BorderRadius.circular(28) : AppRadius.cardLarge,
                    boxShadow: _isRecording ? [
                      BoxShadow(
                        color: const Color(0xFF1E293B).withValues(alpha: 0.3),
                        blurRadius: 15,
                        spreadRadius: 2,
                      )
                    ] : [],
                  ),
                  child: Icon(
                    Icons.mic_rounded,
                    color: _isRecording ? Colors.white : AppColors.primaryBlue,
                    size: _isRecording ? 28 : 24,
                  ),
                ),
              ),
            ),
          ),
        ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: message.isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: message.isUser
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!message.isUser) ...[
                // AI Avatar
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppRadius.card,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.1),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: CustomPaint(
                    size: const Size(28, 28),
                    painter: AiBotPainter(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              // Message bubble
              Flexible(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 320),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    gradient: message.isUser
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primaryBlue,
                              AppColors.c_ff4466dd,
                            ],
                          )
                        : null,
                    color: message.isUser
                        ? null
                        : Colors.grey.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  // Use MarkdownBody for AI replies so **bold** and bullet points render properly
                  child: message.isUser
                      ? Text(
                          message.text,
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        )
                      : MarkdownBody(
                          data: message.text,
                          styleSheet: MarkdownStyleSheet(
                            p: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              height: 1.5,
                            ),
                            strong: AppTypography.bodyMedium.copyWith(
                              color: AppColors.primaryBlue,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                            listBullet: AppTypography.bodyMedium.copyWith(
                              color: AppColors.primaryBlue,
                              fontSize: 15,
                            ),
                            h1: AppTypography.heading3.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            h2: AppTypography.heading3.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            h3: AppTypography.heading3.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            blockSpacing: 8,
                            listIndent: 16,
                          ),
                        ),
                ),
              ),
              if (message.isUser) const SizedBox(width: AppSpacing.sm),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          // Timestamp
          Padding(
            padding: EdgeInsets.only(
              left: message.isUser ? 0 : 40,
              right: message.isUser ? 40 : 0,
            ),
            child: Text(
              _formatTimestamp(message.timestamp),
              style: AppTypography.bodySmall.copyWith(
                fontSize: 11,
                color: AppColors.textSecondary.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return '0m ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}



class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI Avatar
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppRadius.card,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: CustomPaint(
              size: const Size(28, 28),
              painter: AiBotPainter(),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Typing dots
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md + 4,
            ),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (index) {
                    final delay = index * 0.2;
                    final t = (_controller.value - delay).clamp(0.0, 1.0);
                    final bounce = (t < 0.5)
                        ? (t * 2)
                        : (2 - t * 2);
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Transform.translate(
                        offset: Offset(0, -4 * bounce),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withValues(
                              alpha: 0.4 + 0.4 * bounce,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
