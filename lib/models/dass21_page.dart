import 'package:flutter/material.dart';

class DASS21Page extends StatefulWidget {
  const DASS21Page({super.key});

  @override
  _DASS21PageState createState() => _DASS21PageState();
}

class _DASS21PageState extends State<DASS21Page> {
  List<int?> answers = List.generate(21, (index) => null);

  final List<String> questions = [
    'I found myself getting upset by quite trivial things.',
    'I was aware of dryness of my mouth.',
    'I couldn’t seem to experience any positive feeling at all.',
    'I experienced breathing difficulty (e.g. excessively rapid breathing, breathlessness).',
    'I found it difficult to work up the initiative to do things.',
    'I tended to over-react to situations.',
    'I experienced trembling (e.g. in the hands).',
    'I felt that I was using a lot of nervous energy.',
    'I was unable to become enthusiastic about anything.',
    'I felt I wasn’t worth much as a person.',
    'I felt that I was rather touchy.',
    'I felt scared without any good reason.',
    'I felt that life was meaningless.',
    'I found it hard to wind down.',
    'I had difficulty in swallowing.',
    'I felt that I was close to panic.',
    'I was unable to relax.',
    'I felt I was rather restless.',
    'I felt that I was being punished.',
    'I felt that I was going to be trapped in a situation from which I couldn’t escape.',
    'I felt that I was not able to cope with things.'
  ];

  void _calculateResults() {
    if (answers.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please answer all questions before submitting.')),
      );
      return;
    }

    int score = answers.where((element) => element != null).fold(0, (previousValue, element) => previousValue + element!);
    String resultText = '';
    String adviceText = '';
    Color resultColor = Colors.teal;

    if (score <= 21) {
      resultText = 'Normal';
      adviceText = 'You seem to be managing stress, anxiety, and depression well. Continue to maintain a healthy lifestyle and monitor your mental health regularly.';
      resultColor = Colors.teal;
    } else if (score <= 42) {
      resultText = 'Mild';
      adviceText = 'You may be experiencing some stress, anxiety, or depression. It might be helpful to talk to a friend, family member, or counselor to manage these feelings.';
      resultColor = Colors.lightBlue;
    } else if (score <= 63) {
      resultText = 'Moderate';
      adviceText = 'It seems that you are experiencing significant levels of stress, anxiety, or depression. Seeking support from a healthcare professional could help you cope better.';
      resultColor = Colors.amber;
    } else if (score <= 84) {
      resultText = 'Severe';
      adviceText = 'The severity of your symptoms indicates the need for professional support. Please consider reaching out to a mental health professional to discuss your feelings.';
      resultColor = Colors.deepOrange;
    } else {
      resultText = 'Extremely Severe';
      adviceText = 'This is a critical level of stress, anxiety, and depression. It is highly recommended that you seek immediate support from a mental health professional.';
      resultColor = Colors.red;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [resultColor.withOpacity(0.1), Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.health_and_safety, color: resultColor, size: 56),
                const SizedBox(height: 16),
                Text(
                  "DASS-21 Result",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: resultColor,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Your score: $score\n$resultText',
                  style: TextStyle(
                    fontSize: 19,
                    color: Colors.grey[800],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                Text(
                  adviceText,
                  style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 17),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: resultColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check_circle, color: Colors.white),
                  label: const Text("OK", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Colors.teal[700]!;
    final Color accentColor = Colors.tealAccent[400]!;

    return Scaffold(
      backgroundColor: Colors.teal[50],
      appBar: AppBar(
        title: const Text(
          "DASS-21: Stress, Anxiety & Depression",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: 0.5),
        ),
        backgroundColor: primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => Dialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.medical_services, color: primaryColor, size: 44),
                        const SizedBox(height: 14),
                        const Text(
                          "What is DASS-21?",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          "The DASS-21 is a screening tool used to assess the severity of stress, anxiety, and depression. It contains 21 questions.",
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text("OK", style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [accentColor.withOpacity(0.18), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            left: -40,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [primaryColor.withOpacity(0.12), Colors.transparent],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 18.0),
              child: Column(
                children: <Widget>[
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(8),
                            child: Icon(Icons.health_and_safety, color: primaryColor, size: 32),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              "Answer the following questions based on how you've been feeling over the past week.",
                              style: TextStyle(
                                fontSize: 17,
                                color: Colors.grey[800],
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.left,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 21,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 18.0),
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(18.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: accentColor.withOpacity(0.18),
                                        shape: BoxShape.circle,
                                      ),
                                      padding: const EdgeInsets.all(10),
                                      child: Text(
                                        '${index + 1}',
                                        style: TextStyle(
                                          color: primaryColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        questions[index],
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                          color: primaryColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                _buildRadioOption(0, index, 'Did not apply to me at all', accentColor, primaryColor),
                                _buildRadioOption(1, index, 'Applied to me to some degree, or some of the time', accentColor, primaryColor),
                                _buildRadioOption(2, index, 'Applied to me to a considerable degree, or a good part of the time', accentColor, primaryColor),
                                _buildRadioOption(3, index, 'Applied to me very much, or most of the time', accentColor, primaryColor),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _calculateResults,
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 2.0,
                        ),
                        icon: const Icon(Icons.check, color: Colors.white),
                        label: const Text('Submit', style: TextStyle(color: Colors.white, fontSize: 18)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption(int value, int index, String label, Color accentColor, Color primaryColor) {
    return GestureDetector(
      onTap: () {
        setState(() {
          answers[index] = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        margin: const EdgeInsets.only(bottom: 10.0),
        decoration: BoxDecoration(
          color: answers[index] == value ? accentColor.withOpacity(0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: answers[index] == value ? accentColor : Colors.grey[300]!,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Radio<int>(
              value: value,
              groupValue: answers[index],
              onChanged: (int? newValue) {
                setState(() {
                  answers[index] = newValue;
                });
              },
              activeColor: accentColor,
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  color: answers[index] == value ? primaryColor : Colors.black87,
                  fontWeight: answers[index] == value ? FontWeight.w600 : FontWeight.normal,
                ),
                softWrap: true,
                overflow: TextOverflow.visible,
                textAlign: TextAlign.start,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
