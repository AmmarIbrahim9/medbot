import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MoodTrackerPage extends StatefulWidget {
  const MoodTrackerPage({super.key});

  @override
  _MoodTrackerPageState createState() => _MoodTrackerPageState();
}

class _MoodTrackerPageState extends State<MoodTrackerPage> {
  String selectedMood = 'Neutral';
  int moodRating = 5;
  String notes = '';
  String? selectedTag;
  List<Map<String, dynamic>> moodHistory = [];

  final List<String> moods = ['Happy', 'Neutral', 'Sad', 'Anxious', 'Angry'];
  final List<String> tags = ['Work', 'Family', 'Exercise', 'Relaxing', 'Other', 'None'];

  @override
  void initState() {
    super.initState();
    _loadMoodHistory();
  }

  _loadMoodHistory() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('moodHistory') ?? [];
    moodHistory = history.map((e) {
      var data = e.split('|');
      return {
        'mood': data[0],
        'rating': int.parse(data[1]),
        'notes': data[2],
        'tag': data[3],
        'date': data[4],
      };
    }).toList();
    setState(() {});
  }

  _saveMoodData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String date = DateTime.now().toString();
    var newEntry = {
      'mood': selectedMood,
      'rating': moodRating,
      'notes': notes,
      'tag': selectedTag ?? 'None',
      'date': date,
    };

    moodHistory.add(newEntry);

    List<String> moodStrings = moodHistory.map((entry) {
      return '${entry['mood']}|${entry['rating']}|${entry['notes']}|${entry['tag']}|${entry['date']}';
    }).toList();

    await prefs.setStringList('moodHistory', moodStrings);

    _loadMoodHistory();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Mood Saved"),
        content: Text("Mood: $selectedMood\nRating: $moodRating\nNotes: $notes"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );

    showReflectionDialog();
  }

  _updateMoodData(int index) async {
    var entry = moodHistory[index];
    entry['mood'] = selectedMood;
    entry['rating'] = moodRating;
    entry['notes'] = notes;
    entry['tag'] = selectedTag ?? 'None';

    SharedPreferences prefs = await SharedPreferences.getInstance();

    List<String> moodStrings = moodHistory.map((entry) {
      return '${entry['mood']}|${entry['rating']}|${entry['notes']}|${entry['tag']}|${entry['date']}';
    }).toList();

    await prefs.setStringList('moodHistory', moodStrings);
    _loadMoodHistory();
  }

  _deleteMoodData(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    moodHistory.removeAt(index);
    List<String> moodStrings = moodHistory.map((entry) {
      return '${entry['mood']}|${entry['rating']}|${entry['notes']}|${entry['tag']}|${entry['date']}';
    }).toList();
    await prefs.setStringList('moodHistory', moodStrings);
    _loadMoodHistory();
  }

  void showReflectionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Mood Reflection"),
        content: const Text("How do you feel about your mood today? Is there anything you can do to improve it?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  double calculateAverageMood() {
    if (moodHistory.isEmpty) return 0.0;
    double totalRating = 0;
    for (var entry in moodHistory) {
      totalRating += entry['rating'];
    }
    return totalRating / moodHistory.length;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text("Mood Tracker", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.indigo[900],
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How are you feeling today?',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              // Mood selection
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: moods.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (context, i) {
                    final mood = moods[i];
                    final isSelected = selectedMood == mood;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedMood = mood;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.indigo[100] : Colors.grey[100],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? Colors.indigo : Colors.transparent,
                            width: 2,
                          ),
                          boxShadow: isSelected
                              ? [
                            BoxShadow(
                              color: Colors.indigo.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                              : [],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getMoodIcon(mood),
                              color: isSelected ? Colors.indigo : Colors.grey,
                              size: 36,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              mood,
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? Colors.indigo : Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),
              // Mood Rating (Scale 1-10)
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: Colors.indigo,
                            thumbColor: Colors.indigo,
                            overlayColor: Colors.indigo.withOpacity(0.2),
                          ),
                          child: Slider(
                            value: moodRating.toDouble(),
                            min: 1,
                            max: 10,
                            divisions: 9,
                            label: '$moodRating',
                            onChanged: (double value) {
                              setState(() {
                                moodRating = value.toInt();
                              });
                            },
                          ),
                        ),
                      ),
                      Text(
                        '$moodRating',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Notes input
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextField(
                    onChanged: (text) {
                      setState(() {
                        notes = text;
                      });
                    },
                    decoration: const InputDecoration(
                      labelText: 'Add Notes (Optional)',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.notes),
                    ),
                    maxLines: 3,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Mood Tags
              Row(
                children: [
                  const Icon(Icons.label_outline, color: Colors.indigo),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedTag,
                      hint: const Text('Tag Your Mood (Optional)'),
                      items: tags.map((tag) {
                        return DropdownMenuItem<String>(
                          value: tag,
                          child: Text(tag),
                        );
                      }).toList(),
                      onChanged: (String? newTag) {
                        setState(() {
                          selectedTag = newTag;
                        });
                      },
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 4),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Center(
                child: ElevatedButton.icon(
                  onPressed: _saveMoodData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo[900],
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 36),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: const Text(
                    'Save Mood',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Average Mood Rating
              Card(
                color: Colors.indigo[50],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Icon(Icons.bar_chart, color: Colors.indigo),
                      const SizedBox(width: 12),
                      Text(
                        'Average Mood Rating: ',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        calculateAverageMood().toStringAsFixed(1),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo[900],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Mood History Section
              Text(
                'Mood History',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              moodHistory.isEmpty
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    "No mood history yet",
                    style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey),
                  ),
                ),
              )
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: moodHistory.length,
                itemBuilder: (context, index) {
                  var entry = moodHistory[index];
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.indigo[100],
                        child: Icon(
                          _getMoodIcon(entry['mood']),
                          color: Colors.indigo,
                        ),
                      ),
                      title: Text(
                        '${entry['mood']} - ${entry['rating']}/10',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date: ${entry['date'].substring(0, 16)}',
                            style: theme.textTheme.bodySmall,
                          ),
                          if (entry['notes'].isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text('Notes: ${entry['notes']}'),
                            ),
                          if (entry['tag'] != null && entry['tag'] != 'None')
                            Padding(
                              padding: const EdgeInsets.only(top: 2.0),
                              child: Chip(
                                label: Text(entry['tag']),
                                backgroundColor: Colors.indigo[50],
                                labelStyle: const TextStyle(color: Colors.indigo),
                              ),
                            ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.indigo),
                            onPressed: () {
                              setState(() {
                                selectedMood = entry['mood'];
                                moodRating = entry['rating'];
                                notes = entry['notes'];
                                selectedTag = entry['tag'];
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () {
                              _deleteMoodData(index);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getMoodIcon(String mood) {
    switch (mood) {
      case 'Happy':
        return Icons.sentiment_very_satisfied;
      case 'Neutral':
        return Icons.sentiment_neutral;
      case 'Sad':
        return Icons.sentiment_dissatisfied;
      case 'Anxious':
        return Icons.sentiment_very_dissatisfied;
      case 'Angry':
        return Icons.mood_bad;
      default:
        return Icons.sentiment_neutral;
    }
  }
}
