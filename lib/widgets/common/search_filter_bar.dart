import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SearchFilterBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onSearchChanged;
  final List<String>? sortOptions;
  final String? selectedSort;
  final ValueChanged<String>? onSortChanged;

  const SearchFilterBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onSearchChanged,
    this.sortOptions,
    this.selectedSort,
    this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    const navyColor = Color(0xFF1A2B5E);
    const textLightColor = Color(0xFF9BA4BE);
    const borderColor = Color(0xFFDCDFE6);

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.search_rounded, color: textLightColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: GoogleFonts.poppins(color: textLightColor, fontSize: 12.5),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                fillColor: Colors.transparent,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (sortOptions != null && sortOptions!.isNotEmpty && onSortChanged != null) ...[
            PopupMenuButton<String>(
              onSelected: onSortChanged,
              itemBuilder: (context) {
                return sortOptions!.map((opt) {
                  final isSelected = opt == selectedSort;
                  return PopupMenuItem<String>(
                    value: opt,
                    child: Text(
                      opt,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? navyColor : const Color(0xFF0E1B40),
                      ),
                    ),
                  );
                }).toList();
              },
              icon: const Icon(Icons.tune_rounded, color: navyColor, size: 20),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}
