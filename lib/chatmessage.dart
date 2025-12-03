import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gpt_markdown/gpt_markdown.dart';

class ChatMessage extends StatelessWidget {
  final String? message;
  final String? imagepath;
  final bool isUser;

  const ChatMessage({
    super.key,
    this.message,
    this.imagepath,
    required this.isUser,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser ? Colors.blueAccent : Colors.grey[800],
          borderRadius: BorderRadius.circular(16),
        ),
        child: imagepath != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(imagepath!),
                  width: 200,
                  fit: BoxFit.cover,
                ),
              )
            : GptMarkdown(
                message ?? "",
                style: GoogleFonts.poppins(fontSize: 15, color: Colors.white),
              ),
      ),
    );
  }
}
