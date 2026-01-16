import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../services/firebase_service.dart';
import 'home_screen.dart';

class BudgetSetupScreen extends StatefulWidget {
  const BudgetSetupScreen({super.key});

  @override
  State<BudgetSetupScreen> createState() => _BudgetSetupScreenState();
}

class _BudgetSetupScreenState extends State<BudgetSetupScreen> {
  final TextEditingController _budgetController = TextEditingController(text: '100000');
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 31));
  double _savingsPercentage = 10;
  final List<String> _selectedCategories = [];

  final List<CategoryItem> _categories = [
    CategoryItem('Food', Icons.restaurant, true),
    CategoryItem('Transport', Icons.directions_car, true),
    CategoryItem('Rent', Icons.home),
    CategoryItem('Internet & Data', Icons.phone_android, true),
    CategoryItem('Education', Icons.school, true),
    CategoryItem('Utilities', Icons.lightbulb),
    CategoryItem('Family Support', Icons.family_restroom),
    CategoryItem('Health', Icons.local_hospital),
    CategoryItem('Entertainment', Icons.movie),
    CategoryItem('Miscellaneous', Icons.inventory, true),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategories.addAll(
      _categories.where((c) => c.preSelected).map((c) => c.name),
    );
  }

  Future<void> _saveBudget() async {
    final service = Provider.of<FirebaseService>(context, listen: false);
    
    final budget = Budget(
      id: service.currentUserId!,
      userId: service.currentUserId!,
      totalBudget: double.parse(_budgetController.text),
      savingsPercentage: _savingsPercentage,
      startDate: _startDate,
      endDate: _endDate,
      selectedCategories: _selectedCategories,
    );

    await service.saveBudget(budget);
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final budget = double.tryParse(_budgetController.text) ?? 0;
    final spendingLimit = budget * (1 - _savingsPercentage / 100);
    final savings = budget * (_savingsPercentage / 100);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E6FFF), Color(0xFF0D47A1)],
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Set Your Budget',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'Define how much you can spend and save',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              
              // White Form Container
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Budget Amount
                        _buildSectionHeader('Budget Amount (XAF)', Icons.wallet),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _budgetController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E6FFF),
                          ),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (value) => setState(() {}),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Budget Period
                        _buildSectionHeader('Budget Period', Icons.calendar_today),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateCard(
                                'Start Date',
                                _startDate,
                                () => _selectDate(true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDateCard(
                                'End Date',
                                _endDate,
                                () => _selectDate(false),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 12),
                        
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Budget duration: ${DateFormat('d MMM').format(_startDate)} – ${DateFormat('d MMM').format(_endDate)} (${_endDate.difference(_startDate).inDays} days)',
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Savings Goal
                        _buildSectionHeader('Savings Goal', Icons.savings),
                        const SizedBox(height: 12),
                        Row(
                          children: [5, 10, 15, 20].map((percent) {
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: _buildPercentageChip(percent),
                              ),
                            );
                          }).toList(),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info, color: Colors.blue.shade700),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    text: 'How it works\n',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade900,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: "We'll keep ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.normal,
                                          color: Colors.blue.shade700,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '${_savingsPercentage.toInt()}%',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF00C853),
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' of your budget safe as savings. You can spend the remaining ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.normal,
                                          color: Colors.blue.shade700,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '${(100 - _savingsPercentage).toInt()}%',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1E6FFF),
                                        ),
                                      ),
                                      const TextSpan(text: '.'),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Budget Summary
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              _buildSummaryRow('Total Budget', budget, Colors.black),
                              const Divider(height: 24),
                              _buildSummaryRow('Spending Limit (${(100 - _savingsPercentage).toInt()}%)', spendingLimit, const Color(0xFF1E6FFF)),
                              const Divider(height: 24),
                              _buildSummaryRow('Savings (${_savingsPercentage.toInt()}%)', savings, const Color(0xFF00C853)),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Categories Section
                        _buildSectionHeader('Your Categories', Icons.folder),
                        const Text(
                          'Select categories that match your spending habits',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        
                        Text(
                          'Selected: ${_selectedCategories.length} categories',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _categories.map((cat) {
                            final isSelected = _selectedCategories.contains(cat.name);
                            return _buildCategoryChip(cat, isSelected);
                          }).toList(),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Budget Overview
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Budget Overview',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildOverviewRow('Spending Limit', '${spendingLimit.toStringAsFixed(0)} XAF'),
                              _buildOverviewRow('Categories', '${_selectedCategories.length} selected'),
                              _buildOverviewRow('Avg. per Category', '~${(spendingLimit / (_selectedCategories.length > 0 ? _selectedCategories.length : 1)).toStringAsFixed(0)} XAF'),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Start Tracking Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _selectedCategories.isEmpty ? null : _saveBudget,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E6FFF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Start Tracking',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, color: Colors.white),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1E6FFF)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDateCard(String label, DateTime date, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM d, yyyy').format(date),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPercentageChip(int percent) {
    final isSelected = _savingsPercentage == percent;
    return GestureDetector(
      onTap: () => setState(() => _savingsPercentage = percent.toDouble()),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.grey.shade100,
          border: Border.all(
            color: isSelected ? const Color(0xFF00C853) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            '$percent%',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isSelected ? const Color(0xFF00C853) : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        Text(
          '${amount.toStringAsFixed(0)} XAF',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(CategoryItem cat, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedCategories.remove(cat.name);
          } else {
            _selectedCategories.add(cat.name);
          }
        });
      },
      child: Container(
        width: (MediaQuery.of(context).size.width - 56) / 2,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.grey.shade100,
          border: Border.all(
            color: isSelected ? const Color(0xFF1E6FFF) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              cat.icon,
              size: 32,
              color: isSelected ? const Color(0xFF1E6FFF) : Colors.grey,
            ),
            const SizedBox(height: 8),
            Text(
              cat.name,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? const Color(0xFF1E6FFF) : Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF1E6FFF),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        if (isStart) {
          _startDate = date;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 31));
          }
        } else {
          _endDate = date;
        }
      });
    }
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }
}

class CategoryItem {
  final String name;
  final IconData icon;
  final bool preSelected;

  CategoryItem(this.name, this.icon, [this.preSelected = false]);
}