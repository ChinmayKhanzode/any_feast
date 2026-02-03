import 'package:any_feast/model/receipecategory.dart';
import 'package:any_feast/pages/modals/ai_kitchen_assistant.dart';
import 'package:any_feast/widgets/home/ai_magic_toggle.dart';
import 'package:any_feast/widgets/home/header_widget.dart';
import 'package:any_feast/widgets/home/recipe_card.dart';
import 'package:any_feast/widgets/navigation/bottom_navigation.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  bool aiMagicEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            HeaderWidget(
              userName: 'Chinmay',
              location: 'West Street, Delhi',
              onDropdownTap: () {
                // Handle dropdown tap
              },
            ),

            // AI Magic Toggle
            AIMagicToggle(
              isEnabled: aiMagicEnabled,
              onChanged: (value) {
                setState(() {
                  aiMagicEnabled = value;
                });
              },
            ),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),
                    const Text(
                      'Explore Recipe Kit crafted just for you.',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Recipe Categories Grid
                    _buildRecipeCategoriesGrid(),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),

      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showAIKitchenAssistant(context);
        },
        backgroundColor: const Color(0xFFD32F2F),
        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildRecipeCategoriesGrid() {
    final categories = [
      RecipeCategory(
        title: 'United Family',
        imagePath: 'assets/images/united_family.jpg',
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE082), Color(0xFFFFB74D)],
        ),
      ),
      RecipeCategory(
        title: 'Busy Professional',
        imagePath: 'assets/images/proff.jpg',
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF81D4FA), Color(0xFF4FC3F7)],
        ),
      ),
      RecipeCategory(
        title: 'Solution Seekers',
        imagePath: 'assets/images/solution.jpg',
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFAB91), Color(0xFFFF8A65)],
        ),
      ),
      RecipeCategory(
        title: 'Fitness Enthusiasts',
        imagePath: 'assets/images/busy.jpg',
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFA5D6A7), Color(0xFF81C784)],
        ),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        return RecipeCard(
          category: categories[index],
          onTap: () {
            // Navigate to category details
          },
        );
      },
    );
  }
}
