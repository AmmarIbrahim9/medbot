import 'package:flutter/material.dart';

class GAD7Page extends StatefulWidget {
  const GAD7Page({super.key});

  @override
  _GAD7PageState createState() => _GAD7PageState();
}

class _GAD7PageState extends State<GAD7Page> {
  List<int?> answers = List.generate(7, (index) => null);

  final List<String> questions = [
    'Feeling nervous, anxious, or on edge?',
    'Not being able to stop or control worrying?',
    'Worrying too much about different things?',
    'Trouble relaxing?',
    'Being so restless that it is hard to sit still?',
    'Becoming easily annoyed or irritable?',
    'Feeling afraid as if something awful might happen?'
  ];

  Color _getResultColor(int score) {
    if (score <= 4) return Colors.teal;
    if (score <= 9) return Colors.lightBlue;
    if (score <= 14) return Colors.amber;
    if (score <= 19) return Colors.deepOrange;
    return Colors.red;
  }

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

    if (score <= 4) {
      resultText = 'Minimal anxiety.';
      adviceText = 'It\'s great that you are feeling okay. Keep an eye on your mental health and reach out for support if you ever feel anxious.';
    } else if (score <= 9) {
      resultText = 'Mild anxiety.';
      adviceText = 'You might be feeling anxious at times, but it\'s manageable. It could be helpful to talk to someone, whether it\'s a friend, family, or a professional.';
    } else if (score <= 14) {
      resultText = 'Moderate anxiety.';
      adviceText = 'You may be experiencing some anxiety. It might be a good time to seek support from a mental health professional or talk to someone you trust.';
    } else if (score <= 19) {
      resultText = 'Moderately severe anxiety.';
      adviceText = 'It\'s important to take these feelings seriously. Consider reaching out to a healthcare provider or counselor to discuss what you\'re experiencing.';
    } else {
      resultText = 'Severe anxiety.';
      adviceText = 'This is a challenging time. Please consider seeking help from a mental health professional immediately to get the support you need.';
    }

    Color resultColor = _getResultColor(score);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(Icons.assessment, color: resultColor),
              const SizedBox(width: 8),
              Text(
                "GAD-7 Result",
                style: TextStyle(color: resultColor),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your score: $score\n$resultText',
                  style: TextStyle(
                    color: resultColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  adviceText,
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(
                foregroundColor: resultColor,
              ),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  final Color? primaryColor = Colors.teal[700];
  final Color? accentColor = Colors.tealAccent[400];
  final Color? scaffoldBg = Colors.teal[50];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: const Text(
          "GAD-7: Anxiety Screening",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        elevation: 4.0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline, color: accentColor),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: Colors.white,
                  title: Text("What is GAD-7?", style: TextStyle(color: primaryColor)),
                  content: const Text(
                    "The GAD-7 is a screening tool for anxiety. It consists of 7 questions designed to assess the severity of your anxiety.",
                    style: TextStyle(color: Colors.black87),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: primaryColor,
                      ),
                      child: const Text("OK"),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          children: <Widget>[
            Text(
              "Answer the following questions based on how you've been feeling over the past two weeks.",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[800],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: 7,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20.0),
                    child: Card(
                      color: Colors.white,
                      elevation: 8.0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${index + 1}. ${questions[index]}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: primaryColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildRadioOption(0, index, 'Not at all'),
                            _buildRadioOption(1, index, 'Several days'),
                            _buildRadioOption(2, index, 'More than half the days'),
                            _buildRadioOption(3, index, 'Nearly every day'),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: FloatingActionButton.extended(
                onPressed: _calculateResults,
                backgroundColor: primaryColor,
                icon: const Icon(Icons.check, color: Colors.white),
                label: const Text('Submit', style: TextStyle(color: Colors.white)),
                elevation: 8.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioOption(int value, int index, String label) {
    return GestureDetector(
      onTap: () {
        setState(() {
          answers[index] = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14.0),
        margin: const EdgeInsets.only(bottom: 12.0),
        decoration: BoxDecoration(
          color: answers[index] == value ? accentColor!.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: answers[index] == value ? primaryColor! : Colors.grey[400]!,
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
              activeColor: primaryColor,
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  color: answers[index] == value ? primaryColor : Colors.black87,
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
