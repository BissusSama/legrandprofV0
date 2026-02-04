// Bottom sheet pour la sélection de période de début de mission
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'period_selection_bottom_sheet.dart';

class MissionStartPeriodBottomSheet extends StatefulWidget {
  final String? selectedPeriod;

  const MissionStartPeriodBottomSheet({
    Key? key,
    this.selectedPeriod,
  }) : super(key: key);

  @override
  State<MissionStartPeriodBottomSheet> createState() =>
      _MissionStartPeriodBottomSheetState();

  static Future<String?> show(BuildContext context, {String? selectedPeriod}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MissionStartPeriodBottomSheet(
        selectedPeriod: selectedPeriod,
      ),
    );
  }
}

class _MissionStartPeriodBottomSheetState
    extends State<MissionStartPeriodBottomSheet> {
  String? _selectedPeriod;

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
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Début de mission',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
          
          // Instruction
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Missions commencées il y\'a:',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textLight,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Period selection field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GestureDetector(
              onTap: () async {
                final period = await PeriodSelectionBottomSheet.show(
                  context,
                  selectedPeriod: _selectedPeriod,
                );
                if (period != null) {
                  setState(() {
                    _selectedPeriod = period;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.greyMedium),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _selectedPeriod ?? 'Choisir une période',
                        style: TextStyle(
                          fontSize: 16,
                          color: _selectedPeriod != null
                              ? AppColors.textDark
                              : AppColors.textLight,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.textLight,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Confirm button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_selectedPeriod != null) {
                    Navigator.pop(context, _selectedPeriod);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Confirmer',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

