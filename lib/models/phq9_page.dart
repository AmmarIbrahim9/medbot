import 'package:flutter/material.dart';

class PHQ9Page extends StatefulWidget {
  const PHQ9Page({super.key});

  @override
  _PHQ9PageState createState() => _PHQ9PageState();
}

class _PHQ9PageState extends State<PHQ9Page> {
  List<int?> answers = List.generate(9, (index) => null);

  final List<String> questions = [
    'Little interest or pleasure in doing things?',
    'Feeling down, depressed, or hopeless?',
    'Trouble falling or staying asleep, or sleeping too much?',
    'Feeling tired or having little energy?',
    'Poor appetite or overeating?',
    'Feeling bad about yourself—or that you are a failure or have let yourself or your family down?',
    'Trouble concentrating on things, such as reading the newspaper or watching television?',
    'Moving or speaking so slowly that other people could have noticed? Or the opposite—being so fidgety or restless that you have been moving around a lot more than usual?',
    'Thoughts that you would be better off dead, or of hurting yourself in some way?',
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

    if (score <= 4) {
      resultText = 'Minimal depression.';
      adviceText = 'It\'s great that you are feeling okay. Keep an eye on your mental health and reach out for support if you ever feel down.';
      resultColor = Colors.teal;
    } else if (score <= 9) {
      resultText = 'Mild depression.';
      adviceText = 'You might be feeling down at times, but it\'s manageable. It could be helpful to talk to someone, whether it\'s a friend, family, or a professional.';
      resultColor = Colors.lightBlue;
    } else if (score <= 14) {
      resultText = 'Moderate depression.';
      adviceText = 'You may be experiencing some difficult emotions. It might be a good time to seek support from a mental health professional or talk to someone you trust.';
      resultColor = Colors.amber;
    } else if (score <= 19) {
      resultText = 'Moderately severe depression.';
      adviceText = 'It\'s important to take these feelings seriously. Consider reaching out to a healthcare provider or counselor to discuss what you\'re experiencing.';
      resultColor = Colors.deepOrange;
    } else {
      resultText = 'Severe depression.';
      adviceText = 'This is a challenging time. Please consider seeking help from a mental health professional immediately to get the support you need.';
      resultColor = Colors.red;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(Icons.assessment, color: resultColor),
              const SizedBox(width: 8),
              const Text("PHQ-9 Result"),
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
  final Color? backgroundColor = Colors.teal[50];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          "PHQ-9: Depression Screening",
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
                  title: Row(
                    children: [
                      Icon(Icons.info, color: primaryColor),
                      const SizedBox(width: 8),
                      const Text("What is PHQ-9?"),
                    ],
                  ),
                  content: const Text(
                    "The PHQ-9 is a screening tool for depression. It consists of 9 questions designed to assess the severity of your depression.",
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
                itemCount: 9,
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
          color: answers[index] == value ? accentColor!.withOpacity(0.2) : Colors.white,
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
