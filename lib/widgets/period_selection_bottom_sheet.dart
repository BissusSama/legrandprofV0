// Bottom sheet réutilisable pour la sélection de période
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class PeriodSelectionBottomSheet extends StatefulWidget {
  final String? selectedPeriod;

  const PeriodSelectionBottomSheet({
    Key? key,
    this.selectedPeriod,
  }) : super(key: key);

  @override
  State<PeriodSelectionBottomSheet> createState() =>
      _PeriodSelectionBottomSheetState();

  static Future<String?> show(BuildContext context, {String? selectedPeriod}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PeriodSelectionBottomSheet(
        selectedPeriod: selectedPeriod,
      ),
    );
  }
}

class _PeriodSelectionBottomSheetState extends State<PeriodSelectionBottomSheet> {
  String? _selectedPeriod;
  DateTime? _startDate;
  DateTime? _endDate;

  final List<String> _presetPeriods = [
    'Aujourd\'hui',
    'Cette semaine',
    'Ce mois',
    'Le mois dernier',
    'Ce trimestre',
    'Ce semestre',
    'Cette année',
    'Année dernière',
  ];

  @override
  void initState() {
    super.initState();
    _selectedPeriod = widget.selectedPeriod;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Title
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(
              children: [
                const Text(
                  'Période',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Missions commencées il y\'a :',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // Period options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Row 1
                Row(
                  children: [
                    Expanded(
                      child: _buildPeriodChip('Aujourd\'hui', _selectedPeriod == 'Aujourd\'hui'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPeriodChip('Cette semaine', _selectedPeriod == 'Cette semaine'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPeriodChip('Ce mois', _selectedPeriod == 'Ce mois'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Row 2
                Row(
                  children: [
                    Expanded(
                      child: _buildPeriodChip('Le mois dernier', _selectedPeriod == 'Le mois dernier'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPeriodChip('Ce trimestre', _selectedPeriod == 'Ce trimestre'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPeriodChip('Ce semestre', _selectedPeriod == 'Ce semestre'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Row 3
                Row(
                  children: [
                    Expanded(
                      child: _buildPeriodChip('Cette année', _selectedPeriod == 'Cette année'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPeriodChip('Année dernière', _selectedPeriod == 'Année dernière'),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(child: SizedBox()),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Manual selection
                GestureDetector(
                  onTap: _showDateRangePicker,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.greyMedium),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Sélection manuelle',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today,
                          color: AppColors.textLight,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Confirm button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, _selectedPeriod);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Filtrer',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(String period, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = period;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryPurple : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.primaryPurple : AppColors.greyMedium,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          period,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }

  Future<void> _showDateRangePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
        // Format: "Du 01/01/2024 au 31/01/2024"
        final startFormatted = '${picked.start.day.toString().padLeft(2, '0')}/${picked.start.month.toString().padLeft(2, '0')}/${picked.start.year}';
        final endFormatted = '${picked.end.day.toString().padLeft(2, '0')}/${picked.end.month.toString().padLeft(2, '0')}/${picked.end.year}';
        _selectedPeriod = 'Du $startFormatted au $endFormatted';
      });
    }
  }
}

