import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final ScrollController _scrollController = ScrollController();

  final Map<String, String> _qa = {
    "hello": "Hello! How can I help you with your travel today? 🌍",
    "hi": "Hi there! Need any travel tips or translations? ✈️",
    "travel tip": "Always carry a water bottle, wear comfortable shoes, and keep your documents safe. 🥾",
    "packing tip": "Pack light and include essential medicines and chargers. 🎒",
    "safety tip": "Avoid walking alone at night and always keep your valuables secure. 🔒",
    "best place to visit": "Popular places include Paris, Tokyo, New York, and Rome. 🗼",
    "famous landmark": "Some famous landmarks are the Eiffel Tower, Statue of Liberty, and Colosseum. 🏛️",
    "how to get around": "Use public transport, local taxis, or rent a bike to explore cities. 🚴",
    "ticket booking": "You can book tickets online via official websites or apps. 🎟️",
    "local food": "Try local specialties in every city you visit for the best experience. 🍽️",
    "hello in spanish": "Hola! 🇪🇸",
    "thank you in french": "Merci 🇫🇷",
    "good morning in german": "Guten Morgen 🇩🇪",
    "default": "Sorry, I don't have an answer for that. Try asking a general travel question! 🤔"
  };

  void _sendMessage() {
    final input = _controller.text.trim().toLowerCase();
    if (input.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'content': _controller.text});
    });

    _controller.clear();

    String reply = _qa.containsKey(input) ? _qa[input]! : _qa['default']!;
    setState(() {
      _messages.add({'role': 'assistant', 'content': reply});
    });

    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    // Haptic feedback
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.explore, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Solo Travel Buddy",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/travel_background.jpg'), // Add a blurred travel-themed background image
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.1),
              BlendMode.darken,
            ),
          ),
        ),
        child: Column(
          children: [
            // Welcome message or quick actions
            Container(
              padding: EdgeInsets.all(16),
              color: Colors.white.withOpacity(0.9),
              child: Text(
                "Welcome, Solo Traveler! Ask me anything about your journey! 🌏",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.teal,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                separatorBuilder: (context, index) => SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['role'] == 'user';
                  return AnimatedOpacity(
                    opacity: 1.0,
                    duration: Duration(milliseconds: 300),
                    child: Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isUser ? Colors.teal[100] : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!isUser)
                              Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.teal,
                                  child: Icon(Icons.assistant, size: 20, color: Colors.white),
                                ),
                              ),
                            Flexible(
                              child: Text(
                                msg['content']!,
                                style: TextStyle(
                                  color: isUser ? Colors.black87 : Colors.black,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: "Ask a travel question...",
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  SizedBox(width: 8),
                  FloatingActionButton(
                    onPressed: _sendMessage,
                    backgroundColor: Colors.teal,
                    mini: true,
                    child: Icon(Icons.send, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}