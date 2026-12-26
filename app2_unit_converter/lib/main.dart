
import 'package:flutter/material.dart';

void main() {
  runApp(const SmartCalculatorApp());
}

class SmartCalculatorApp extends StatelessWidget {
  const SmartCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Calculator',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B5B),
        ),
      ),
      home: const CalculatorHomePage(),
    );
  }
}

// Stores information for each course.
class CourseEntry {
  final TextEditingController codeController =
      TextEditingController();

  final TextEditingController creditController =
      TextEditingController();

  String grade = 'A';

  void dispose() {
    codeController.dispose();
    creditController.dispose();
  }
}

class CalculatorHomePage extends StatefulWidget {
  const CalculatorHomePage({super.key});

  @override
  State<CalculatorHomePage> createState() =>
      _CalculatorHomePageState();
}

class _CalculatorHomePageState extends State<CalculatorHomePage> {
  int selectedIndex = 0;

  // Unit converter variables.
  String selectedCategory = 'Length';
  String fromUnit = 'Metres';
  String toUnit = 'Kilometres';

  final TextEditingController amountController =
      TextEditingController();

  String result = '0.00';

  final Map<String, List<String>> units = {
    'Length': ['Metres', 'Kilometres', 'Centimetres'],
    'Weight': ['Grams', 'Kilograms', 'Pounds'],
    'Temperature': ['Celsius', 'Fahrenheit', 'Kelvin'],
  };

  // CGPA variables.
  final List<CourseEntry> courses = [CourseEntry()];

  String cgpaResult = '--';

  final Map<String, double> gradePoints = {
    'A': 5,
    'B': 4,
    'C': 3,
    'D': 2,
    'E': 1,
    'F': 0,
  };

  @override
  void dispose() {
    amountController.dispose();

    for (final course in courses) {
      course.dispose();
    }

    super.dispose();
  }

  // UNIT CONVERTER

  double convertValue(double value) {
    double baseValue = value;

    if (selectedCategory == 'Length') {
      if (fromUnit == 'Kilometres') {
        baseValue = value * 1000;
      } else if (fromUnit == 'Centimetres') {
        baseValue = value / 100;
      }

      if (toUnit == 'Kilometres') {
        return baseValue / 1000;
      } else if (toUnit == 'Centimetres') {
        return baseValue * 100;
      }

      return baseValue;
    }

    if (selectedCategory == 'Weight') {
      if (fromUnit == 'Kilograms') {
        baseValue = value * 1000;
      } else if (fromUnit == 'Pounds') {
        baseValue = value * 453.59237;
      }

      if (toUnit == 'Kilograms') {
        return baseValue / 1000;
      } else if (toUnit == 'Pounds') {
        return baseValue / 453.59237;
      }

      return baseValue;
    }

    if (fromUnit == 'Fahrenheit') {
      baseValue = (value - 32) * 5 / 9;
    } else if (fromUnit == 'Kelvin') {
      baseValue = value - 273.15;
    }

    if (toUnit == 'Fahrenheit') {
      return (baseValue * 9 / 5) + 32;
    } else if (toUnit == 'Kelvin') {
      return baseValue + 273.15;
    }

    return baseValue;
  }

  void performConversion() {
    final input = double.tryParse(amountController.text.trim());

    if (input == null || !input.isFinite) {
      setState(() {
        result = 'Enter a valid number';
      });
      return;
    }

    if (selectedCategory == 'Temperature') {
      double celsius = input;

      if (fromUnit == 'Fahrenheit') {
        celsius = (input - 32) * 5 / 9;
      } else if (fromUnit == 'Kelvin') {
        celsius = input - 273.15;
      }

      if (celsius < -273.15) {
        setState(() {
          result = 'Invalid temperature';
        });
        return;
      }
    }

    final converted = convertValue(input);

    setState(() {
      result = converted.toStringAsFixed(2);
    });
  }

  void changeCategory(String category) {
    setState(() {
      selectedCategory = category;
      fromUnit = units[category]![0];
      toUnit = units[category]![1];
      result = '0.00';
    });
  }

  // CGPA CALCULATOR

  void addCourse() {
    setState(() {
      courses.add(CourseEntry());
      cgpaResult = '--';
    });
  }

  void removeCourse(int index) {
    final removedCourse = courses.removeAt(index);
    removedCourse.dispose();

    setState(() {
      cgpaResult = '--';
    });
  }

  void calculateCgpa() {
    double totalCreditUnits = 0;
    double totalGradePoints = 0;

    if (courses.isEmpty) {
      showMessage('Please add at least one course.');
      return;
    }

    for (int i = 0; i < courses.length; i++) {
      final course = courses[i];

      final courseCode = course.codeController.text.trim();
      final creditUnits = double.tryParse(
        course.creditController.text.trim(),
      );

      if (courseCode.isEmpty) {
        showMessage('Enter the course code for Course ${i + 1}.');
        return;
      }

      if (creditUnits == null ||
          !creditUnits.isFinite ||
          creditUnits <= 0) {
        showMessage(
          'Enter valid credit units for Course ${i + 1}.',
        );
        return;
      }

      final points = gradePoints[course.grade]!;

      totalCreditUnits += creditUnits;
      totalGradePoints += creditUnits * points;
    }

    if (totalCreditUnits <= 0) {
      showMessage('Please enter valid course information.');
      return;
    }

    final cgpa = totalGradePoints / totalCreditUnits;

    setState(() {
      cgpaResult = cgpa.toStringAsFixed(2);
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // MAIN SCREEN

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Calculator',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  label: Text('Unit Converter'),
                  icon: Icon(Icons.swap_horiz),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text('CGPA Calculator'),
                  icon: Icon(Icons.school),
                ),
              ],
              selected: {selectedIndex},
              onSelectionChanged: (selection) {
                setState(() {
                  selectedIndex = selection.first;
                });
              },
            ),
          ),
          Expanded(
            child: selectedIndex == 0
                ? buildUnitConverter()
                : buildCgpaCalculator(),
          ),
        ],
      ),
    );
  }

  // UNIT CONVERTER SCREEN

  Widget buildUnitConverter() {
    final availableUnits = units[selectedCategory]!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Unit Converter',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Convert measurements quickly and easily.',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),

              const Text(
                'Select Category',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: units.keys.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    changeCategory(value);
                  }
                },
              ),

              const SizedBox(height: 22),

              const Text(
                'Enter Amount',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  hintText: 'Enter a value',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Convert From',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: fromUnit,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: availableUnits.map((unit) {
                  return DropdownMenuItem(
                    value: unit,
                    child: Text(unit),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      fromUnit = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 18),

              const Text(
                'Convert To',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: toUnit,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: availableUnits.map((unit) {
                  return DropdownMenuItem(
                    value: unit,
                    child: Text(unit),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      toUnit = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: performConversion,
                icon: const Icon(Icons.calculate),
                label: const Text('Convert'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),

              const SizedBox(height: 24),

              Card(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      const Text('Conversion Result'),
                      const SizedBox(height: 10),
                      Text(
                        result,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(toUnit),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // CGPA CALCULATOR SCREEN

  Widget buildCgpaCalculator() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'CGPA Calculator',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Calculate your CGPA using your courses and grades.',
                style: TextStyle(color: Colors.grey[600]),
              ),

              const SizedBox(height: 24),

              ...List.generate(
                courses.length,
                (index) => buildCourseCard(index),
              ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: addCourse,
                icon: const Icon(Icons.add),
                label: const Text('Add Course'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(15),
                ),
              ),

              const SizedBox(height: 20),

              FilledButton.icon(
                onPressed: calculateCgpa,
                icon: const Icon(Icons.calculate),
                label: const Text('Calculate CGPA'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),

              const SizedBox(height: 24),

              Card(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      const Text(
                        'Your CGPA',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        cgpaResult,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Based on a 5-point grading system.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // INDIVIDUAL COURSE CARD

  Widget buildCourseCard(int index) {
    final course = courses[index];

    return Card(
      key: ObjectKey(course),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Course ${index + 1}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => removeCourse(index),
                  tooltip: 'Remove course',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            TextField(
              controller: course.codeController,
              decoration: const InputDecoration(
                labelText: 'Course Code',
                hintText: 'e.g. CSC201',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
              onChanged: (_) {
                setState(() {
                  cgpaResult = '--';
                });
              },
            ),

            const SizedBox(height: 16),

            TextField(
              controller: course.creditController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Credit Units',
                hintText: 'e.g. 3',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.numbers),
              ),
              onChanged: (_) {
                setState(() {
                  cgpaResult = '--';
                });
              },
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: course.grade,
              decoration: const InputDecoration(
                labelText: 'Grade',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.grade),
              ),
              items: ['A', 'B', 'C', 'D', 'E', 'F']
                  .map((grade) {
                return DropdownMenuItem<String>(
                  value: grade,
                  child: Text(grade),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    course.grade = value;
                    cgpaResult = '--';
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
