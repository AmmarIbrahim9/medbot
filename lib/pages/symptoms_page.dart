import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter/services.dart';
import '../consts.dart';
import '../models/Chat_users.dart';
import 'form_symptoms.dart';

class SymptomsPage extends StatefulWidget {
  const SymptomsPage({super.key});

  @override
  _SymptomsPageState createState() => _SymptomsPageState();
}

class _SymptomsPageState extends State<SymptomsPage> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  List<ChatMessage> _messages = [];
  bool _isChatting = false;
  bool _isLoading = false;
  List<String> _quickReplies = [];
  bool _showCopyDialog = false;
  String _copyText = '';

  @override
  void initState() {
    super.initState();
    _insertMessage(
      ChatMessage(
        text: '''
👋 **Hello! I'm Medbot, your advanced AI health assistant.**

- Please describe your symptoms or fill out the form below.
- I will provide a detailed, easy-to-understand, and well-structured medical response.
- If I need more information, I’ll ask you follow-up questions.
- You can copy my replies to share with your doctor.
- All conversations are strictly medical and confidential.

*How can I help you today?*
''',
        user: ChatUser(firstName: 'Medbot'),
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _insertMessage(ChatMessage message) {
    _messages.insert(0, message);
    _listKey.currentState?.insertItem(0);
    _scrollToBottom();
  }

  void _clearMessages() {
    for (int i = 0; i < _messages.length; i++) {
      _listKey.currentState?.removeItem(
        0,
            (context, animation) => SizeTransition(
          sizeFactor: animation,
          child: _buildMessageBubble(_messages[0]),
        ),
        duration: const Duration(milliseconds: 200),
      );
    }
    _messages.clear();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text(
          'Symptoms Assistant',
          style: TextStyle(color: Colors.white, fontSize: 24.0),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue[800]!, Colors.blue[900]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        shadowColor: Colors.black.withOpacity(0.5),
        actions: _isChatting
            ? [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              setState(() {
                _isChatting = false;
                _clearMessages();
                _insertMessage(
                  ChatMessage(
                    text: '''
👋 **Hello! I'm Medbot, your advanced AI health assistant.**

- Please describe your symptoms or fill out the form below.
- I will provide a detailed, easy-to-understand, and well-structured medical response.
- If I need more information, I’ll ask you follow-up questions.
- You can copy my replies to share with your doctor.
- All conversations are strictly medical and confidential.

*How can I help you today?*
''',
                    user: ChatUser(firstName: 'Medbot'),
                    timestamp: DateTime.now(),
                  ),
                );
              });
            },
          ),
        ]
            : null,
      ),
      body: SafeArea(
        child: _isChatting
            ? _buildChatInterface()
            : SymptomsForm(
          onSubmit: (symptomsList, selectedAge, selectedGender, selectedResidence) {
            String initialMessage = '''
**User Details**
- **Symptoms:** $symptomsList
- **Age:** $selectedAge
- **Gender:** $selectedGender
- **Residence:** $selectedResidence

---

**Request:**  
Please provide a structured, advanced, and easy-to-understand analysis with the following sections:
1. **Possible Medical Conditions** (with brief explanations)
2. **Recommended Next Steps** (including home care and when to see a doctor)
3. **General Health Advice**
4. **Questions for Me** (if you need more info)

Format your response in modern markdown with clear sections, bullet points, and highlights. If you need more information, ask follow-up questions. Suggest quick replies for further interaction.
''';
            sendMessage(initialMessage, displayMessage: false);
            setState(() {
              _isChatting = true;
            });
          },
        ),
      ),
      backgroundColor: Colors.grey[100],
    );
  }

  Widget _buildChatInterface() {
    return Stack(
      children: [
        Column(
          children: [
            Expanded(
              child: AnimatedList(
                key: _listKey,
                controller: _scrollController,
                reverse: true,
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                initialItemCount: _messages.length,
                itemBuilder: (context, index, animation) {
                  final message = _messages[index];
                  return SizeTransition(
                    sizeFactor: animation,
                    child: _buildMessageBubble(message),
                  );
                },
              ),
            ),
            if (_isLoading) _buildTypingIndicator(),
            if (_quickReplies.isNotEmpty) _buildQuickReplies(),
            _buildMessageInput(),
          ],
        ),
        if (_showCopyDialog) _buildCopyDialog(),
      ],
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 16),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue[800],
            child: const Icon(Icons.smart_toy, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text('Medbot is typing...', style: TextStyle(color: Colors.blue[800])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final bool isUser = message.user.firstName == 'User';
    final String formattedTime = DateFormat('hh:mm a').format(message.timestamp);
    bool isBotResponse = message.user.firstName == 'Medbot';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: CircleAvatar(
                backgroundColor: Colors.blue[800],
                child: const Icon(Icons.smart_toy, color: Colors.white),
              ),
            ),
          Flexible(
            child: GestureDetector(
              onLongPress: isBotResponse
                  ? () {
                setState(() {
                  _copyText = message.text;
                  _showCopyDialog = true;
                });
              }
                  : null,
              child: Container(
                decoration: BoxDecoration(
                  color: isUser ? Colors.blue[600] : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isUser ? 18 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    isBotResponse
                        ? MarkdownBody(
                      data: message.text,
                      styleSheet: MarkdownStyleSheet(
                        h2: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                        h3: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                        p: const TextStyle(
                          fontSize: 16.0,
                          color: Colors.black87,
                        ),
                        listBullet: const TextStyle(
                          fontSize: 16.0,
                          color: Colors.black87,
                        ),
                        strong: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        em: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: Colors.blue[900],
                        ),
                      ),
                    )
                        : Text(
                      message.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          formattedTime,
                          style: TextStyle(
                            color: isUser ? Colors.white70 : Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                        if (isBotResponse)
                          IconButton(
                            icon: Icon(Icons.copy, size: 18, color: Colors.blue[400]),
                            tooltip: 'Copy to clipboard',
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: message.text));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Copied to clipboard!')),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isUser)
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: const Icon(Icons.person, color: Colors.blue),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCopyDialog() {
    return GestureDetector(
      onTap: () => setState(() => _showCopyDialog = false),
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Material(
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Copy Message',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 300,
                    child: SingleChildScrollView(
                      child: SelectableText(_copyText),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        child: const Text('Cancel'),
                        onPressed: () => setState(() => _showCopyDialog = false),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.copy),
                        label: const Text('Copy'),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _copyText));
                          setState(() => _showCopyDialog = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copied to clipboard!')),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickReplies() {
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _quickReplies.map((reply) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: ActionChip(
              label: Text(reply),
              onPressed: () {
                sendMessage(reply);
                setState(() {
                  _quickReplies.clear();
                });
              },
              backgroundColor: Colors.blue[50],
              labelStyle: TextStyle(color: Colors.blue[800]),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMessageInput() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 8.0,
          right: 8.0,
          bottom: MediaQuery.of(context).viewInsets.bottom + 8.0,
        ),
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(30.0),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _textController,
                  style: const TextStyle(color: Colors.black),
                  decoration: InputDecoration(
                    hintText: 'Describe your symptoms or ask a medical question...',
                    hintStyle: TextStyle(color: Colors.grey[600]),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 20.0),
                  ),
                  onSubmitted: (_) => sendMessage(_textController.text),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Colors.blue),
                onPressed: () => sendMessage(_textController.text),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> sendMessage(String messageText, {bool displayMessage = true}) async {
    if (messageText.trim().isEmpty) return;

    if (displayMessage) {
      final newMessage = ChatMessage(
        text: messageText,
        user: ChatUser(firstName: 'User'),
        timestamp: DateTime.now(),
      );
      _insertMessage(newMessage);
    }

    setState(() {
      _isLoading = true;
      _quickReplies.clear();
    });

    try {
      final response = await getCohereChatResponse(messageText);
      final botMessage = ChatMessage(
        text: response['text'],
        user: ChatUser(firstName: 'Medbot'),
        timestamp: DateTime.now(),
      );
      _insertMessage(botMessage);

      // Set quick replies if available
      if (response['quickReplies'] != null && response['quickReplies'] is List) {
        setState(() {
          _quickReplies = List<String>.from(response['quickReplies']);
        });
      }
    } catch (e) {
      final errorMessage = ChatMessage(
        text: '⚠️ Sorry, something went wrong. Please try again.\n\n_Error: ',
        user: ChatUser(firstName: 'Medbot'),
        timestamp: DateTime.now(),
      );
      _insertMessage(errorMessage);
    } finally {
      setState(() => _isLoading = false);
      _textController.clear();
    }
  }

  Future<Map<String, dynamic>> getCohereChatResponse(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.cohere.ai/v1/chat'),
        headers: {
          'Authorization': 'Bearer $COHERE_API_KEY',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'message': prompt,
          'chat_history': _messages.reversed.map((message) {
            return {
              'role': message.user.firstName == 'User' ? 'User' : 'Chatbot',
              'message': message.text,
            };
          }).toList(),
          // System prompt for advanced, interactive, strictly medical, markdown reply
          'preamble': '''
You are Medbot, an advanced, interactive AI health assistant.
- Only answer medical questions and ignore any non-medical topics.
- Always reply in clear, modern markdown format.
- Use sections, bullet points, and bold/italic for clarity.
- If you need more information, ask follow-up questions to help the user.
- Provide structured, actionable, and easy-to-read information.
- Use simple language and explain medical terms.
- Suggest quick follow-up questions as a JSON array in a field called "quickReplies".
- Example quickReplies: ["What should I do next?", "Can you explain more about X?"]
- If the user asks to copy the conversation, provide the last answer in a format suitable for sharing with a doctor.
- Always include a "Questions for You" section if more info is needed.
- Always include "Recommended Next Steps" and "General Health Advice" sections.
''',
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        String cleanedText = _cleanResponseText(data['text'] ?? '');
        List<String> quickReplies = [];
        if (data['quickReplies'] != null && data['quickReplies'] is List) {
          quickReplies = List<String>.from(data['quickReplies']);
        } else {
          final quickReplyMatch = RegExp(r'```quickReplies\n(.+?)\n```', dotAll: true)
              .firstMatch(cleanedText);
          if (quickReplyMatch != null) {
            try {
              quickReplies = List<String>.from(json.decode(quickReplyMatch.group(1)!));
              cleanedText = cleanedText.replaceAll(quickReplyMatch.group(0)!, '');
            } catch (_) {}
          }
        }
        return {'text': cleanedText, 'quickReplies': quickReplies};
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key. Please check your credentials.');
      } else {
        throw Exception('Failed to fetch response. Status code: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  String _cleanResponseText(String text) {
    // Remove unwanted markdown artifacts, trim, etc.
    return text.replaceAll(RegExp(r'\*{1,2}'), '').trim();
  }
}
