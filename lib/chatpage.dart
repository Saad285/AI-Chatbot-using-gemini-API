import 'package:ai_app/chatmessage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:convert';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Alignment> _begin;
  late Animation<Alignment> _end;

  final TextEditingController _textController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _begin = TweenSequence<Alignment>([
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: Alignment.bottomLeft,
          end: Alignment.bottomRight,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: Alignment.bottomRight,
          end: Alignment.topRight,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: Alignment.topRight,
          end: Alignment.topLeft,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: Alignment.topLeft,
          end: Alignment.bottomLeft,
        ),
        weight: 1,
      ),
    ]).animate(_controller);

    _end = TweenSequence<Alignment>([
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: Alignment.topRight,
          end: Alignment.topLeft,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: Alignment.topLeft,
          end: Alignment.bottomLeft,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: Alignment.bottomLeft,
          end: Alignment.bottomRight,
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: Alignment.bottomRight,
          end: Alignment.topRight,
        ),
        weight: 1,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _processImage(XFile pickedFile) async {
    final Uint8List imageBytes = await pickedFile.readAsBytes();
    final String base64Image = base64Encode(imageBytes);

    final inlineData = InlineData(mimeType: 'image/png', data: base64Image);

    setState(() {
      _isTyping = true;
      _messages.add(ChatMessage(imagepath: pickedFile.path, isUser: true));
    });

    Gemini.instance
        .promptStream(
          parts: [
            Part.text(
              "Give me a short description of this image in 1-2 sentences.",
            ),
            Part.inline(inlineData),
          ],
        )
        .listen(
          (event) {
            final reply = event?.output ?? "No response received.";
            setState(() {
              _messages.add(ChatMessage(message: reply, isUser: false));
              _isTyping = false;
            });
          },
          onError: (e) {
            setState(() {
              _messages.add(ChatMessage(message: "Error: $e", isUser: false));
              _isTyping = false;
            });
          },
        );
  }

  Future<void> _pickImageGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );
      if (pickedFile != null) {
        await _processImage(pickedFile);
      }
    } catch (e) {
      setState(() {
        _messages.add(
          ChatMessage(message: "Unexpected error: $e", isUser: false),
        );
        _isTyping = false;
      });
    }
  }

  /// Choose image from camera
  Future<void> _pickImageCamera() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
      );
      if (pickedFile != null) {
        await _processImage(pickedFile);
      }
    } catch (e) {
      setState(() {
        _messages.add(
          ChatMessage(message: "Unexpected error: $e", isUser: false),
        );
        _isTyping = false;
      });
    }
  }

  /// Send a text-only message
  Future<void> _sendmessage(String text) async {
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(message: text, isUser: true));
    });
    _textController.clear();

    try {
      final response = await Gemini.instance.prompt(parts: [Part.text(text)]);
      final reply = response?.output ?? "UNABLE TO PROVIDE THE ANSWER";
      setState(() {
        _messages.add(ChatMessage(message: reply, isUser: false));
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(message: "Error: $e", isUser: false));
      });
    }
    setState(() {
      _isTyping = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: _begin.value,
                end: _end.value,
                colors: const [
                  Color.fromARGB(255, 233, 233, 234),
                  Color.fromARGB(255, 30, 70, 100),
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          return _messages[index];
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.6),
                            width: 3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _textController,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                                decoration: InputDecoration(
                                  hintText: "Type a message...",
                                  hintStyle: GoogleFonts.poppins(
                                    fontSize: 15,
                                    color: Colors.white70,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                ),
                                onSubmitted: (value) {
                                  _sendmessage(value);
                                  _textController.clear();
                                },
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                _sendmessage(_textController.text);
                                _textController.clear();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, color: Colors.white),
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  builder: (context) {
                                    return Wrap(
                                      children: [
                                        ListTile(
                                          leading: const Icon(Icons.image),
                                          title: const Text(
                                            "Pick from Gallery",
                                          ),
                                          onTap: () {
                                            Navigator.pop(context);
                                            _pickImageGallery();
                                          },
                                        ),
                                        ListTile(
                                          leading: const Icon(Icons.camera_alt),
                                          title: const Text("Take a Photo"),
                                          onTap: () {
                                            Navigator.pop(context);
                                            _pickImageCamera();
                                          },
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
