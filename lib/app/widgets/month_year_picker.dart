import 'package:flutter/material.dart';
import '../color.dart';

class MonthYearPicker extends StatelessWidget {
  final DateTime initialDate;
  final Function(int month, int year) onSelect;

  const MonthYearPicker({
    super.key,
    required this.initialDate,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    // We'll use local state for the temporary selection in the dialog if needed,
    // but here we can just pass back when clicked.
    
    final List<String> months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];

    final int currentYear = DateTime.now().year;
    final List<int> years = List.generate(11, (index) => (currentYear - 5) + index);

    return Dialog(
      backgroundColor: MainColor.primaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        width: 300,
        height: 350,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Pilih Bulan & Tahun',
                style: TextStyle(
                  color: MainColor.fourthColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Expanded(
              child: Row(
                children: [
                  // Month Column
                  Expanded(
                    child: ListView.builder(
                      itemCount: months.length,
                      itemBuilder: (context, index) {
                        final bool isSelected = (index + 1) == initialDate.month;
                        return InkWell(
                          onTap: () {
                            onSelect(index + 1, initialDate.year);
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            color: isSelected ? MainColor.secondaryColor : Colors.transparent,
                            alignment: Alignment.center,
                            child: Text(
                              months[index],
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.white70,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const VerticalDivider(color: Colors.white24, width: 1),
                  // Year Column
                  Expanded(
                    child: ListView.builder(
                      itemCount: years.length,
                      itemBuilder: (context, index) {
                        final bool isSelected = years[index] == initialDate.year;
                        return InkWell(
                          onTap: () {
                            onSelect(initialDate.month, years[index]);
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            color: isSelected ? MainColor.secondaryColor : Colors.transparent,
                            alignment: Alignment.center,
                            child: Text(
                              years[index].toString(),
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.white70,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
