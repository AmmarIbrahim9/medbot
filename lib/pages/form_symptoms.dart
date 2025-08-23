import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';

import '../models/symptoms_data.dart';

class SymptomsForm extends StatefulWidget {
  final Function(String, String?, String?, String?) onSubmit;

  const SymptomsForm({Key? key, required this.onSubmit}) : super(key: key);

  @override
  State<SymptomsForm> createState() => _SymptomsFormState();
}

class _SymptomsFormState extends State<SymptomsForm> with TickerProviderStateMixin {
  final List<String> selectedSymptoms = [];
  String? selectedAge;
  String? selectedGender;
  String? selectedResidence;
  String searchQuery = '';
  List<String> citySuggestions = [];
  bool showCityDropdown = false;
  Timer? _debounce;

  final TextEditingController residenceController = TextEditingController();
  final TextEditingController symptomsController = TextEditingController();

  int currentStep = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  List<String> _getFilteredSymptoms() {
    return symptoms
        .where((symptom) => symptom.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
  }

  Future<void> _fetchCitySuggestions(String query) async {
    final String apiKey = '010f331163bd4d22a10dabad1e59b5ad';
    final String apiUrl = 'https://api.opencagedata.com/geocode/v1/json?q=$query&key=$apiKey';

    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          citySuggestions = data['results']
              .map<String>((result) => result['formatted'] as String)
              .toList();
          showCityDropdown = citySuggestions.isNotEmpty;
        });
      }
    } catch (_) {}
  }

  void _toggleSymptom(String symptom) {
    setState(() {
      if (selectedSymptoms.contains(symptom)) {
        selectedSymptoms.remove(symptom);
      } else {
        selectedSymptoms.add(symptom);
      }
      searchQuery = '';
      symptomsController.clear();
    });
  }

  void _nextStep() {
    if (_validateStep()) {
      if (currentStep < 1) {
        setState(() {
          currentStep += 1;
        });
        _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
      } else {
        String symptomsList = selectedSymptoms.join(', ');
        widget.onSubmit(symptomsList, selectedAge, selectedGender, selectedResidence);
      }
    }
  }

  void _prevStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep -= 1;
      });
      _pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Gradient blue theme colors
    final Color gradientStart = const Color(0xFF2196F3); // Blue 500
    final Color gradientEnd = const Color(0xFF0D47A1); // Blue 900
    final Color background = const Color(0xFFF5F8FF);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Symptoms Form'),
        elevation: 0,
        backgroundColor: background,
        foregroundColor: Colors.black87,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStart.withOpacity(0.08), gradientEnd.withOpacity(0.04)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _ModernProgressIndicator(
                currentStep: currentStep,
                gradientStart: gradientStart,
                gradientEnd: gradientEnd,
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildSymptomsAndGenderStep(context, gradientStart, gradientEnd),
                    _buildResidenceAndAgeStep(context, gradientStart, gradientEnd),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    if (currentStep > 0)
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Back'),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            side: BorderSide(color: gradientStart, width: 2),
                            foregroundColor: gradientStart,
                          ),
                          onPressed: _prevStep,
                        ),
                      ),
                    if (currentStep > 0) const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: Icon(currentStep == 1 ? Icons.check : Icons.arrow_forward),
                        label: Text(currentStep == 1 ? 'Submit' : 'Next'),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          backgroundColor: gradientStart,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        onPressed: _nextStep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSymptomsAndGenderStep(BuildContext context, Color gradientStart, Color gradientEnd) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Symptoms', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8.0,
                    children: selectedSymptoms.map((symptom) {
                      return Chip(
                        label: Text(symptom),
                        onDeleted: () => _toggleSymptom(symptom),
                        deleteIcon: const Icon(Icons.cancel, size: 18),
                        backgroundColor: gradientStart.withOpacity(0.15),
                        labelStyle: TextStyle(color: gradientEnd),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: symptomsController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      labelText: 'Search for symptoms',
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: searchQuery.isNotEmpty && _getFilteredSymptoms().isNotEmpty
                        ? Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: gradientStart.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListView(
                        shrinkWrap: true,
                        children: _getFilteredSymptoms().map((symptom) {
                          return ListTile(
                            title: Text(symptom),
                            trailing: Checkbox(
                              value: selectedSymptoms.contains(symptom),
                              activeColor: gradientStart,
                              onChanged: (_) => _toggleSymptom(symptom),
                            ),
                            onTap: () => _toggleSymptom(symptom),
                          );
                        }).toList(),
                      ),
                    )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Gender', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _GenderCard(
                        icon: Icons.male,
                        label: "Male",
                        selected: selectedGender == "Male",
                        onTap: () => setState(() => selectedGender = "Male"),
                        color: gradientStart,
                      ),
                      const SizedBox(width: 16),
                      _GenderCard(
                        icon: Icons.female,
                        label: "Female",
                        selected: selectedGender == "Female",
                        onTap: () => setState(() => selectedGender = "Female"),
                        color: gradientEnd,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResidenceAndAgeStep(BuildContext context, Color gradientStart, Color gradientEnd) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Age', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedAge,
                    hint: const Text('Select Age'),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Under 18', child: Text('Under 18')),
                      DropdownMenuItem(value: '18-35', child: Text('18-35')),
                      DropdownMenuItem(value: '36-50', child: Text('36-50')),
                      DropdownMenuItem(value: '51 and above', child: Text('51 and above')),
                    ],
                    onChanged: (value) => setState(() => selectedAge = value),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Place of Residence', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: residenceController,
                    onChanged: (value) {
                      if (value.isNotEmpty) {
                        if (_debounce?.isActive ?? false) _debounce?.cancel();
                        _debounce = Timer(const Duration(milliseconds: 500), () {
                          _fetchCitySuggestions(value);
                        });
                      } else {
                        setState(() {
                          citySuggestions.clear();
                          showCityDropdown = false;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      labelText: 'Enter your city',
                      prefixIcon: const Icon(Icons.location_city),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: showCityDropdown && citySuggestions.isNotEmpty
                        ? Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: gradientStart.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: citySuggestions.length,
                        itemBuilder: (context, index) {
                          final city = citySuggestions[index];
                          return ListTile(
                            title: Text(city),
                            onTap: () {
                              setState(() {
                                selectedResidence = city;
                                residenceController.text = city;
                                citySuggestions.clear();
                                showCityDropdown = false;
                              });
                            },
                          );
                        },
                      ),
                    )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _validateStep() {
    if (currentStep == 0) {
      if (selectedSymptoms.isEmpty) {
        _showErrorSnackBar('Please select at least one symptom.');
        return false;
      }
      if (selectedGender == null) {
        _showErrorSnackBar('Please select your gender.');
        return false;
      }
    } else if (currentStep == 1) {
      if (selectedResidence == null || selectedResidence!.isEmpty) {
        _showErrorSnackBar('Please enter your place of residence.');
        return false;
      }
      if (selectedAge == null) {
        _showErrorSnackBar('Please select your age.');
        return false;
      }
    }
    return true;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ModernProgressIndicator extends StatelessWidget {
  final int currentStep;
  final Color gradientStart;
  final Color gradientEnd;

  const _ModernProgressIndicator({
    required this.currentStep,
    required this.gradientStart,
    required this.gradientEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Row(
        children: [
          _StepCircle(
            isActive: currentStep == 0,
            isCompleted: currentStep > 0,
            label: "1",
            gradientStart: gradientStart,
            gradientEnd: gradientEnd,
          ),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    currentStep > 0 ? gradientStart : Colors.grey[300]!,
                    currentStep > 0 ? gradientEnd : Colors.grey[300]!,
                  ],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          _StepCircle(
            isActive: currentStep == 1,
            isCompleted: false,
            label: "2",
            gradientStart: gradientStart,
            gradientEnd: gradientEnd,
          ),
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  final bool isActive;
  final bool isCompleted;
  final String label;
  final Color gradientStart;
  final Color gradientEnd;

  const _StepCircle({
    required this.isActive,
    required this.isCompleted,
    required this.label,
    required this.gradientStart,
    required this.gradientEnd,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: isActive
            ? LinearGradient(colors: [gradientStart, gradientEnd])
            : null,
        color: !isActive
            ? (isCompleted
            ? gradientStart.withOpacity(0.5)
            : Colors.grey[200])
            : null,
        shape: BoxShape.circle,
        border: Border.all(
          color: isActive ? gradientStart : Colors.grey[300]!,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : gradientEnd,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _GenderCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
            colors: [
              color.withOpacity(0.9),
              color.withOpacity(0.7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : null,
          color: selected ? null : Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icon, size: 32, color: selected ? Colors.white : Colors.grey[600]),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.grey[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
