import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() => _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  final List<CategoryItem> _allCategories = [
    CategoryItem('Food', Icons.restaurant, true),
    CategoryItem('Transport', Icons.directions_car, true),
    CategoryItem('Rent', Icons.home, false),
    CategoryItem('Internet & Data', Icons.phone_android, true),
    CategoryItem('Education', Icons.school, true),
    CategoryItem('Utilities', Icons.lightbulb, false),
    CategoryItem('Family Support', Icons.family_restroom, false),
    CategoryItem('Health', Icons.local_hospital, false),
    CategoryItem('Entertainment', Icons.movie, false),
    CategoryItem('Miscellaneous', Icons.inventory, true),
    CategoryItem('Shopping', Icons.shopping_cart, false),
    CategoryItem('Fitness', Icons.fitness_center, false),
    CategoryItem('Travel', Icons.flight, false),
    CategoryItem('Insurance', Icons.security, false),
    CategoryItem('Savings', Icons.savings, false),
  ];

  late List<bool> _selectedCategories;

  @override
  void initState() {
    super.initState();
    _selectedCategories = _allCategories.map((c) => c.isActive).toList();
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _selectedCategories.where((s) => s).length;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Manage Categories',
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select your spending categories',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$activeCount categories selected',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Category List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _allCategories.length,
              itemBuilder: (context, index) {
                final category = _allCategories[index];
                final isSelected = _selectedCategories[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected 
                          ? const Color(0xFF1E6FFF)
                          : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFF1E6FFF).withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : [],
                  ),
                  child: CheckboxListTile(
                    value: isSelected,
                    onChanged: (value) {
                      setState(() {
                        _selectedCategories[index] = value ?? false;
                      });
                    },
                    title: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? const Color(0xFF1E6FFF).withOpacity(0.1)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            category.icon,
                            color: isSelected 
                                ? const Color(0xFF1E6FFF)
                                : Colors.grey.shade600,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          category.name,
                          style: TextStyle(
                            fontWeight: isSelected 
                                ? FontWeight.bold 
                                : FontWeight.normal,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    activeColor: const Color(0xFF1E6FFF),
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
                );
              },
            ),
          ),

          // Save Button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: activeCount == 0 ? null : () {
                    // Save categories
                    final selectedNames = <String>[];
                    for (int i = 0; i < _allCategories.length; i++) {
                      if (_selectedCategories[i]) {
                        selectedNames.add(_allCategories[i].name);
                      }
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$activeCount categories saved!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E6FFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    disabledBackgroundColor: Colors.grey.shade300,
                  ),
                  child: Text(
                    'Save Categories ($activeCount)',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryItem {
  final String name;
  final IconData icon;
  final bool isActive;

  CategoryItem(this.name, this.icon, this.isActive);
}