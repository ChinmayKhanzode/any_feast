import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;




class HealthProfileSetupPage extends StatefulWidget {
  const HealthProfileSetupPage({Key? key}) : super(key: key);

  @override
  State<HealthProfileSetupPage> createState() => _HealthProfileSetupPageState();
}

class _HealthProfileSetupPageState extends State<HealthProfileSetupPage>
    with SingleTickerProviderStateMixin {
  int currentStep = 0;
  final int totalSteps = 7;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Form Data
  String? gender;
  int? age;
  double? heightCm;
  double? weightKg;
  bool isMetricHeight = true;
  bool isMetricWeight = true;
  String? fitnessGoal;
  double? targetWeight;
  String? paceOfChange;
  String? activityLevel;
  String? dietType;
  List<String> allergies = [];
  String foodDislikes = '';

  // Controllers
  final TextEditingController ageController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController targetWeightController = TextEditingController();
  final TextEditingController allergyController = TextEditingController();
  final TextEditingController dislikesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    targetWeightController.dispose();
    allergyController.dispose();
    dislikesController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_validateCurrentStep()) {
      setState(() {
        if (currentStep < totalSteps - 1) {
          currentStep++;
          _animationController.reset();
          _animationController.forward();
        }
      });
    }
  }

  void _previousStep() {
    setState(() {
      if (currentStep > 0) {
        currentStep--;
        _animationController.reset();
        _animationController.forward();
      }
    });
  }

  bool _validateCurrentStep() {
    switch (currentStep) {
      case 0: // Basic Details
        if (gender == null) {
          _showError('Please select your gender');
          return false;
        }
        if (age == null || age! < 10 || age! > 120) {
          _showError('Please enter a valid age (10-120)');
          return false;
        }
        return true;
      case 1: // Body Metrics
        if (heightCm == null || heightCm! < 50 || heightCm! > 300) {
          _showError('Please enter a valid height');
          return false;
        }
        if (weightKg == null || weightKg! < 20 || weightKg! > 300) {
          _showError('Please enter a valid weight');
          return false;
        }
        return true;
      case 2: // Fitness Goal
        if (fitnessGoal == null) {
          _showError('Please select your fitness goal');
          return false;
        }
        if (fitnessGoal != 'Maintain weight' &&
            (targetWeight == null || targetWeight! <= 0)) {
          _showError('Please enter your target weight');
          return false;
        }
        return true;
      case 3: // Pace of Change
        if (paceOfChange == null && fitnessGoal != 'Maintain weight') {
          _showError('Please select your preferred pace');
          return false;
        }
        return true;
      case 4: // Activity Level
        if (activityLevel == null) {
          _showError('Please select your activity level');
          return false;
        }
        return true;
      case 5: // Diet Preferences
        if (dietType == null) {
          _showError('Please select your diet type');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE53935),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFF8F8F8),
              const Color(0xFFE8F5E9).withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildProgressBar(),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: _buildCurrentStep(),
                  ),
                ),
              ),
              _buildNavigationButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          if (currentStep > 0)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 20),
              onPressed: _previousStep,
              color: const Color(0xFF1A1A1A),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Health Profile Setup',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1A1A1A),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Step ${currentStep + 1} of $totalSteps',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B6B6B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 8,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            tween: Tween<double>(
              begin: 0,
              end: (currentStep + 1) / totalSteps,
            ),
            builder: (context, value, child) {
              return Container(
                width: MediaQuery.of(context).size.width * value - 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFD32F2F),
                      const Color(0xFFFF5722),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD32F2F).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (currentStep) {
      case 0:
        return _buildBasicDetailsStep();
      case 1:
        return _buildBodyMetricsStep();
      case 2:
        return _buildFitnessGoalStep();
      case 3:
        return _buildPaceOfChangeStep();
      case 4:
        return _buildActivityLevelStep();
      case 5:
        return _buildDietPreferencesStep();
      case 6:
        return _buildPersonalizedPlanStep();
      default:
        return Container();
    }
  }

  Widget _buildBasicDetailsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepTitle(
            'Let\'s start with the basics',
            'Tell us a bit about yourself',
          ),
          const SizedBox(height: 32),
          _buildSectionLabel('Gender'),
          const SizedBox(height: 12),
          _buildGenderSelector(),
          const SizedBox(height: 28),
          _buildSectionLabel('Age'),
          const SizedBox(height: 12),
          _buildAgeInput(),
        ],
      ),
    );
  }

  Widget _buildBodyMetricsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepTitle(
            'Your body metrics',
            'Help us understand your current physical stats',
          ),
          const SizedBox(height: 32),
          _buildSectionLabel('Height'),
          const SizedBox(height: 12),
          _buildHeightInput(),
          const SizedBox(height: 28),
          _buildSectionLabel('Weight'),
          const SizedBox(height: 12),
          _buildWeightInput(),
        ],
      ),
    );
  }

  Widget _buildFitnessGoalStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepTitle(
            'What\'s your goal?',
            'Choose what you want to achieve',
          ),
          const SizedBox(height: 32),
          _buildGoalCard(
            'Reduce weight',
            Icons.trending_down,
            'Lose weight gradually and sustainably',
            const Color.fromARGB(255, 118, 234, 100),
          ),
          const SizedBox(height: 16),
          _buildGoalCard(
            'Increase weight',
            Icons.trending_up,
            'Build muscle and gain healthy weight',
            const Color(0xFF3B82F6),
          ),
          const SizedBox(height: 16),
          _buildGoalCard(
            'Maintain weight',
            Icons.trending_flat,
            'Stay fit and maintain current weight',
            const Color(0xFFD32F2F),
          ),
          if (fitnessGoal != null && fitnessGoal != 'Maintain weight') ...[
            const SizedBox(height: 28),
            _buildSectionLabel('Target Weight'),
            const SizedBox(height: 12),
            _buildTargetWeightInput(),
          ],
        ],
      ),
    );
  }

  Widget _buildPaceOfChangeStep() {
    if (fitnessGoal == 'Maintain weight') {
      // Skip this step
      WidgetsBinding.instance.addPostFrameCallback((_) => _nextStep());
      return Container();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepTitle(
            'Choose your pace',
            'How fast do you want to ${fitnessGoal == "Reduce weight" ? "lose" : "gain"} weight?',
          ),
          const SizedBox(height: 32),
          _buildPaceCard(
            'Slow',
            '0.25-0.5 kg/week',
            'Healthy & sustainable approach',
            Icons.eco_outlined,
            const Color(0xFF10B981),
          ),
          const SizedBox(height: 16),
          _buildPaceCard(
            'Moderate',
            '0.5-1 kg/week',
            'Balanced progress with good results',
            Icons.speed_outlined,
            const Color(0xFFF59E0B),
          ),
          const SizedBox(height: 16),
          _buildPaceCard(
            'Aggressive',
            '1+ kg/week',
            'Fast results, requires dedication',
            Icons.flash_on_outlined,
            const Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityLevelStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepTitle(
            'How active are you?',
            'This helps us calculate your daily calorie needs',
          ),
          const SizedBox(height: 32),
          _buildActivityCard(
            'Sedentary',
            'Little to no exercise',
            Icons.weekend_outlined,
          ),
          const SizedBox(height: 12),
          _buildActivityCard(
            'Lightly active',
            'Light exercise 1-3 days/week',
            Icons.directions_walk_outlined,
          ),
          const SizedBox(height: 12),
          _buildActivityCard(
            'Moderately active',
            'Moderate exercise 3-5 days/week',
            Icons.directions_run_outlined,
          ),
          const SizedBox(height: 12),
          _buildActivityCard(
            'Very active',
            'Hard exercise 6-7 days/week',
            Icons.fitness_center_outlined,
          ),
          const SizedBox(height: 12),
          _buildActivityCard(
            'Athlete',
            'Very hard exercise & physical job',
            Icons.sports_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildDietPreferencesStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepTitle(
            'Your diet preferences',
            'Let us know your dietary choices',
          ),
          const SizedBox(height: 32),
          _buildSectionLabel('Diet Type'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildDietChip('Vegetarian', Icons.eco),
              _buildDietChip('Vegan', Icons.spa),
              _buildDietChip('Eggetarian', Icons.egg_outlined),
              _buildDietChip('Non-vegetarian', Icons.restaurant),
            ],
          ),
          const SizedBox(height: 28),
          _buildSectionLabel('Allergies (Optional)'),
          const SizedBox(height: 12),
          _buildAllergyInput(),
          const SizedBox(height: 28),
          _buildSectionLabel('Food Dislikes (Optional)'),
          const SizedBox(height: 12),
          _buildDislikesInput(),
        ],
      ),
    );
  }

  Widget _buildPersonalizedPlanStep() {
    // Calculate BMI and calorie needs
    final bmi = _calculateBMI();
    final calories = _calculateCalories();
    final macros = _calculateMacros(calories);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepTitle(
            '🎉 Your Personalized Plan',
            'Based on your profile, here\'s what we recommend',
          ),
          const SizedBox(height: 32),
          _buildProfileOverviewCard(bmi),
          const SizedBox(height: 20),
          _buildCalorieCard(calories),
          const SizedBox(height: 20),
          _buildMacroCard(macros),
          const SizedBox(height: 20),
          _buildRecommendationsCard(),
        ],
      ),
    );
  }

  // Continue in next part...
  Widget _buildStepTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1A1A),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF6B6B6B),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF4A5568),
        letterSpacing: 0.5,
      ),
    );
  }

  // Gender Selector
  Widget _buildGenderSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildGenderOption('Male', Icons.male),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildGenderOption('Female', Icons.female),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildGenderOption('Other', Icons.transgender),
        ),
      ],
    );
  }

  Widget _buildGenderOption(String value, IconData icon) {
    final isSelected = gender == value;
    return GestureDetector(
      onTap: () => setState(() => gender = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD32F2F) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFD32F2F)
                : const Color(0xFFE2E8F0),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFD32F2F).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFF6B6B6B),
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF4A5568),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // More widgets in next part...

  // Part 2: Continuing from health_profile_setup.dart
// Add these methods to the _HealthProfileSetupPageState class

  // Age Input
  Widget _buildAgeInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: ageController,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) {
          setState(() {
            age = int.tryParse(value);
          });
        },
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1A1A1A),
        ),
        decoration: InputDecoration(
          hintText: 'Enter your age',
          hintStyle: TextStyle(
            color: const Color(0xFF6B6B6B).withOpacity(0.5),
          ),
          prefixIcon: const Icon(Icons.cake_outlined, color: Color(0xFFD32F2F)),
          suffixText: 'years',
          suffixStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6B6B6B),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }

  // Height Input
  Widget _buildHeightInput() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: heightController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      final val = double.tryParse(value);
                      if (val != null) {
                        heightCm = isMetricHeight ? val : val * 30.48;
                      }
                    });
                  },
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                  decoration: InputDecoration(
                    hintText: isMetricHeight ? 'e.g., 175' : 'e.g., 5.9',
                    hintStyle: TextStyle(
                      color: const Color(0xFF6B6B6B).withOpacity(0.5),
                    ),
                    prefixIcon: const Icon(Icons.height, color: Color(0xFFD32F2F)),
                    suffixText: isMetricHeight ? 'cm' : 'ft',
                    suffixStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF6B6B6B),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(20),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _buildUnitToggle(
              isMetric: isMetricHeight,
              metric: 'cm',
              imperial: 'ft',
              onToggle: () {
                setState(() {
                  isMetricHeight = !isMetricHeight;
                  heightController.clear();
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  // Weight Input
  Widget _buildWeightInput() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: weightController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              onChanged: (value) {
                setState(() {
                  final val = double.tryParse(value);
                  if (val != null) {
                    weightKg = isMetricWeight ? val : val * 0.453592;
                  }
                });
              },
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
              decoration: InputDecoration(
                hintText: isMetricWeight ? 'e.g., 70' : 'e.g., 154',
                hintStyle: TextStyle(
                  color: const Color(0xFF6B6B6B).withOpacity(0.5),
                ),
                prefixIcon: const Icon(Icons.monitor_weight_outlined,
                    color: Color(0xFFD32F2F)),
                suffixText: isMetricWeight ? 'kg' : 'lbs',
                suffixStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6B6B6B),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(20),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _buildUnitToggle(
          isMetric: isMetricWeight,
          metric: 'kg',
          imperial: 'lbs',
          onToggle: () {
            setState(() {
              isMetricWeight = !isMetricWeight;
              weightController.clear();
            });
          },
        ),
      ],
    );
  }

  // Target Weight Input
  Widget _buildTargetWeightInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: targetWeightController,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
        ],
        onChanged: (value) {
          setState(() {
            targetWeight = double.tryParse(value);
          });
        },
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1A1A1A),
        ),
        decoration: InputDecoration(
          hintText: 'Enter target weight',
          hintStyle: TextStyle(
            color: const Color(0xFF6B6B6B).withOpacity(0.5),
          ),
          prefixIcon: const Icon(Icons.flag_outlined, color: Color(0xFFD32F2F)),
          suffixText: 'kg',
          suffixStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6B6B6B),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }

  // Unit Toggle
  Widget _buildUnitToggle({
    required bool isMetric,
    required String metric,
    required String imperial,
    required VoidCallback onToggle,
  }) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFD32F2F),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD32F2F).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          isMetric ? metric : imperial,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // Goal Card
  Widget _buildGoalCard(String goal, IconData icon, String description, Color color) {
    final isSelected = fitnessGoal == goal;
    return GestureDetector(
      onTap: () => setState(() => fitnessGoal = goal),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE2E8F0),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? color : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : color,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goal,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? color : const Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFF6B6B6B),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: color,
                size: 28,
              ),
          ],
        ),
      ),
    );
  }

  // Pace Card
  Widget _buildPaceCard(
    String pace,
    String rate,
    String description,
    IconData icon,
    Color color,
  ) {
    final isSelected = paceOfChange == pace;
    return GestureDetector(
      onTap: () => setState(() => paceOfChange = pace),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE2E8F0),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? color : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        pace,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? color : const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          rate,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B6B6B),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: color,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  // Activity Card
  Widget _buildActivityCard(String level, String description, IconData icon) {
    final isSelected = activityLevel == level;
    return GestureDetector(
      onTap: () => setState(() => activityLevel = level),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFD32F2F).withOpacity(0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFD32F2F) : const Color(0xFFE2E8F0),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFD32F2F).withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFFD32F2F) : const Color(0xFF6B6B6B),
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    level,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? const Color(0xFFD32F2F)
                          : const Color(0xFF1A1A1A),
                    ),
                  ),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B6B6B),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFFD32F2F),
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  // Diet Chip
  Widget _buildDietChip(String diet, IconData icon) {
    final isSelected = dietType == diet;
    return GestureDetector(
      onTap: () => setState(() => dietType = diet),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD32F2F) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFD32F2F) : const Color(0xFFE2E8F0),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFD32F2F).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFF6B6B6B),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              diet,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Allergy Input
  Widget _buildAllergyInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: allergyController,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A1A1A),
            ),
            decoration: InputDecoration(
              hintText: 'e.g., Peanuts, Shellfish',
              hintStyle: TextStyle(
                color: const Color(0xFF6B6B6B).withOpacity(0.5),
              ),
              prefixIcon:
                  const Icon(Icons.warning_amber_outlined, color: Color(0xFFF59E0B)),
              suffixIcon: IconButton(
                icon: const Icon(Icons.add_circle, color: Color(0xFFD32F2F)),
                onPressed: () {
                  if (allergyController.text.isNotEmpty) {
                    setState(() {
                      allergies.add(allergyController.text);
                      allergyController.clear();
                    });
                  }
                },
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(20),
            ),
          ),
          if (allergies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: allergies.map((allergy) {
                  return Chip(
                    label: Text(allergy),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () {
                      setState(() {
                        allergies.remove(allergy);
                      });
                    },
                    backgroundColor: const Color(0xFFFEF3C7),
                    labelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF92400E),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  // Dislikes Input
  Widget _buildDislikesInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: dislikesController,
        maxLines: 3,
        onChanged: (value) {
          setState(() {
            foodDislikes = value;
          });
        },
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF1A1A1A),
        ),
        decoration: InputDecoration(
          hintText: 'List foods you don\'t like...',
          hintStyle: TextStyle(
            color: const Color(0xFF6B6B6B).withOpacity(0.5),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }

  // Continue to Part 3 for calculation methods and final cards...
  // Part 3: Calculation methods and result cards
// Add these methods to the _HealthProfileSetupPageState class

  // BMI Calculation
  double _calculateBMI() {
    if (heightCm == null || weightKg == null) return 0.0;
    final heightM = heightCm! / 100;
    return weightKg! / (heightM * heightM);
  }

  String _getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal weight';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  // Calorie Calculation (Mifflin-St Jeor Equation)
  double _calculateCalories() {
    if (weightKg == null || heightCm == null || age == null) return 0.0;

    // BMR calculation
    double bmr;
    if (gender == 'Male') {
      bmr = (10 * weightKg!) + (6.25 * heightCm!) - (5 * age!) + 5;
    } else {
      bmr = (10 * weightKg!) + (6.25 * heightCm!) - (5 * age!) - 161;
    }

    // Activity multiplier
    double activityMultiplier = 1.2;
    switch (activityLevel) {
      case 'Sedentary':
        activityMultiplier = 1.2;
        break;
      case 'Lightly active':
        activityMultiplier = 1.375;
        break;
      case 'Moderately active':
        activityMultiplier = 1.55;
        break;
      case 'Very active':
        activityMultiplier = 1.725;
        break;
      case 'Athlete':
        activityMultiplier = 1.9;
        break;
    }

    double tdee = bmr * activityMultiplier;

    // Adjust for goal
    if (fitnessGoal == 'Reduce weight') {
      if (paceOfChange == 'Slow') {
        tdee -= 250; // ~0.25kg/week
      } else if (paceOfChange == 'Moderate') {
        tdee -= 500; // ~0.5kg/week
      } else if (paceOfChange == 'Aggressive') {
        tdee -= 750; // ~0.75kg/week
      }
    } else if (fitnessGoal == 'Increase weight') {
      if (paceOfChange == 'Slow') {
        tdee += 250;
      } else if (paceOfChange == 'Moderate') {
        tdee += 500;
      } else if (paceOfChange == 'Aggressive') {
        tdee += 750;
      }
    }

    return tdee;
  }

  // Macro Calculation
  Map<String, double> _calculateMacros(double calories) {
    double protein, carbs, fats;

    if (fitnessGoal == 'Reduce weight') {
      // Higher protein for weight loss
      protein = weightKg! * 2.2; // 2.2g per kg
      fats = calories * 0.25 / 9; // 25% of calories from fats
      carbs = (calories - (protein * 4) - (fats * 9)) / 4;
    } else if (fitnessGoal == 'Increase weight') {
      // Balanced for muscle gain
      protein = weightKg! * 2.0;
      fats = calories * 0.25 / 9;
      carbs = (calories - (protein * 4) - (fats * 9)) / 4;
    } else {
      // Balanced maintenance
      protein = weightKg! * 1.8;
      fats = calories * 0.30 / 9;
      carbs = (calories - (protein * 4) - (fats * 9)) / 4;
    }

    return {
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
    };
  }

  // Profile Overview Card
  Widget _buildProfileOverviewCard(double bmi) {
    final bmiCategory = _getBMICategory(bmi);
    final Color bmiColor = bmi < 18.5
        ? const Color(0xFF3B82F6)
        : bmi < 25
            ? const Color(0xFFD32F2F)
            : bmi < 30
                ? const Color(0xFFF59E0B)
                : const Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFD32F2F),
            const Color(0xFFFF5722),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD32F2F).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Your Profile',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildProfileRow('Gender', gender ?? 'N/A'),
          _buildProfileRow('Age', '$age years'),
          _buildProfileRow(
              'Height', '${heightCm?.toStringAsFixed(1)} cm'),
          _buildProfileRow(
              'Weight', '${weightKg?.toStringAsFixed(1)} kg'),
          _buildProfileRow('Goal', fitnessGoal ?? 'N/A'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your BMI',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bmi.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    bmiCategory,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: bmiColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // Calorie Card
  Widget _buildCalorieCard(double calories) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_fire_department,
                  color: Color(0xFFEF4444),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Daily Calorie Target',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                calories.toStringAsFixed(0),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFEF4444),
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'kcal/day',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B6B6B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: Color(0xFF6B7280),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This is your personalized daily calorie target to ${fitnessGoal?.toLowerCase() ?? "maintain your weight"}.',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF4B5563),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Macro Card
  Widget _buildMacroCard(Map<String, double> macros) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.pie_chart_outline,
                  color: Color(0xFF8B5CF6),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Macro Breakdown',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildMacroRow(
            'Protein',
            macros['protein']!,
            const Color(0xFF3B82F6),
            Icons.fitness_center,
          ),
          const SizedBox(height: 16),
          _buildMacroRow(
            'Carbs',
            macros['carbs']!,
            const Color(0xFFF59E0B),
            Icons.grain,
          ),
          const SizedBox(height: 16),
          _buildMacroRow(
            'Fats',
            macros['fats']!,
            const Color(0xFFD32F2F),
            Icons.opacity,
          ),
        ],
      ),
    );
  }

  Widget _buildMacroRow(String name, double grams, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4A5568),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${grams.toStringAsFixed(0)}g per day',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Recommendations Card
  Widget _buildRecommendationsCard() {
    final recommendations = _getRecommendations();
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF5722).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lightbulb_outline,
                  color: Color(0xFFFF5722),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Recommendations',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...recommendations.map((rec) => _buildRecommendationItem(rec)).toList(),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getRecommendations() {
    List<Map<String, dynamic>> recs = [];

    // Diet recommendations
    if (dietType == 'Vegetarian' || dietType == 'Vegan') {
      recs.add({
        'icon': Icons.eco,
        'color': const Color(0xFFD32F2F),
        'text': 'Focus on plant-based protein sources like lentils, chickpeas, and tofu',
      });
    }

    // Activity recommendations
    if (activityLevel == 'Sedentary') {
      recs.add({
        'icon': Icons.directions_walk,
        'color': const Color(0xFF3B82F6),
        'text': 'Start with 30 minutes of walking daily to boost your metabolism',
      });
    } else if (activityLevel == 'Very active' || activityLevel == 'Athlete') {
      recs.add({
        'icon': Icons.favorite,
        'color': const Color(0xFFEF4444),
        'text': 'Ensure adequate rest and recovery between intense workouts',
      });
    }

    // Goal-specific recommendations
    if (fitnessGoal == 'Reduce weight') {
      recs.add({
        'icon': Icons.water_drop,
        'color': const Color(0xFFFF5722),
        'text': 'Drink at least 8-10 glasses of water daily to support fat loss',
      });
    } else if (fitnessGoal == 'Increase weight') {
      recs.add({
        'icon': Icons.restaurant_menu,
        'color': const Color(0xFFF59E0B),
        'text': 'Eat 5-6 smaller meals throughout the day for consistent nutrition',
      });
    }

    // General recommendation
    recs.add({
      'icon': Icons.bedtime,
      'color': const Color(0xFF8B5CF6),
      'text': 'Aim for 7-9 hours of quality sleep for optimal recovery',
    });

    return recs;
  }

  Widget _buildRecommendationItem(Map<String, dynamic> rec) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (rec['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              rec['icon'] as IconData,
              color: rec['color'] as Color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              rec['text'] as String,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF4A5568),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Navigation Buttons
  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFFE2E8F0), width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Back',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4A5568),
                  ),
                ),
              ),
            ),
          if (currentStep > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: currentStep < totalSteps - 1
                  ? _nextStep
                  : () {
                      // Finish and navigate
                      _showCompletionDialog();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                currentStep < totalSteps - 1 ? 'Next' : 'Finish',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Color(0xFF10B981),
                size: 64,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Profile Complete!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Your personalized health plan is ready. Let\'s start your fitness journey!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF6B6B6B),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Navigate to main app
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD32F2F),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Get Started',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}