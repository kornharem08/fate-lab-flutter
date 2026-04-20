import 'dart:async';

import 'package:flutter/material.dart';
import 'package:modern_divination_hub/app/theme/app_theme.dart';
import 'package:modern_divination_hub/features/home/domain/models/bazi_profile.dart';
import 'package:modern_divination_hub/features/home/domain/models/place_suggestion.dart';
import 'package:modern_divination_hub/features/home/presentation/viewmodels/home_view_model.dart';

class BaziFirstTimeModal extends StatefulWidget {
  const BaziFirstTimeModal({
    super.key,
    required this.viewModel,
  });

  final HomeViewModel viewModel;

  @override
  State<BaziFirstTimeModal> createState() => _BaziFirstTimeModalState();
}

class _BaziFirstTimeModalState extends State<BaziFirstTimeModal> {
  final _birthPlaceController = TextEditingController();
  DateTime? _birthDate;
  TimeOfDay? _birthTime;
  BaziGender? _selectedGender;
  PlaceSuggestion? _selectedSuggestion;
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _birthPlaceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 32),
                        const Text(
                          'กรุณาระบุข้อมูลของคุณ',
                          style: TextStyle(
                            fontFamily: 'Kanit',
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textColor,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'ข้อมูลที่ถูกต้องช่วยให้การวิเคราะห์ดวงชะตาแม่นยำยิ่งขึ้น',
                          style: TextStyle(
                            fontFamily: 'Kanit',
                            fontSize: 14,
                            color: AppTheme.subtleTextColor,
                          ),
                        ),
                        const SizedBox(height: 40),
                        _buildDateField(context),
                        const SizedBox(height: 24),
                        _buildTimeField(context),
                        const SizedBox(height: 24),
                        _buildBirthPlaceField(context),
                        const SizedBox(height: 24),
                        _buildGenderField(),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: 'Kanit',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: _onConfirm,
                    child: const Text('ยืนยันข้อมูล'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField(BuildContext context) {
    final dateLabel = _birthDate == null
        ? 'เลือกวันเกิด'
        : '${_birthDate!.day.toString().padLeft(2, '0')}/'
            '${_birthDate!.month.toString().padLeft(2, '0')}/'
            '${_birthDate!.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'วันเกิด',
          style: TextStyle(
            fontFamily: 'Kanit',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppTheme.textColor,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final today = DateTime.now();
            final selected = await showDatePicker(
              context: context,
              initialDate: _birthDate ?? DateTime(today.year - 25),
              firstDate: DateTime(1900),
              lastDate: today,
            );
            if (selected != null) {
              setState(() {
                _birthDate = selected;
              });
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F3F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              dateLabel,
              style: const TextStyle(
                fontFamily: 'Kanit',
                fontSize: 16,
                color: AppTheme.textColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeField(BuildContext context) {
    final timeLabel = _birthTime == null
        ? 'เลือกเวลาเกิด'
        : '${_birthTime!.hour.toString().padLeft(2, '0')}'
            ':${_birthTime!.minute.toString().padLeft(2, '0')}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'เวลาเกิด',
          style: TextStyle(
            fontFamily: 'Kanit',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppTheme.textColor,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final selected = await showTimePicker(
              context: context,
              initialTime: _birthTime ?? const TimeOfDay(hour: 12, minute: 0),
            );
            if (selected != null) {
              setState(() {
                _birthTime = selected;
              });
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F3F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              timeLabel,
              style: const TextStyle(
                fontFamily: 'Kanit',
                fontSize: 16,
                color: AppTheme.textColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBirthPlaceField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'สถานที่เกิด',
          style: TextStyle(
            fontFamily: 'Kanit',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppTheme.textColor,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _birthPlaceController,
          onChanged: _onBirthPlaceChanged,
          decoration: InputDecoration(
            hintText: 'ค้นหาจังหวัดหรือเมืองทั่วโลก',
            hintStyle: const TextStyle(fontFamily: 'Kanit'),
            filled: true,
            fillColor: const Color(0xFFF3F3F4),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            prefixIcon: const Icon(Icons.search, color: AppTheme.subtleTextColor),
          ),
          style: const TextStyle(fontFamily: 'Kanit'),
        ),
        const SizedBox(height: 8),
        ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, child) {
            final state = widget.viewModel.state;

            if (state.isSearchingPlaces) {
              return const Padding(
                padding: EdgeInsets.only(top: 4),
                child: LinearProgressIndicator(minHeight: 2),
              );
            }

            if (state.placeSearchError != null) {
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'ค้นหาสถานที่ไม่สำเร็จ: ${state.placeSearchError}',
                  style: const TextStyle(
                    fontFamily: 'Kanit',
                    fontSize: 11,
                    color: Colors.red,
                  ),
                ),
              );
            }

            if (state.placeSuggestions.isEmpty) {
              return const SizedBox.shrink();
            }

            final itemHeight = 52.0;
            final visibleHeight = (state.placeSuggestions.length * itemHeight)
                .clamp(itemHeight, 220.0);

            return Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E2E2)),
              ),
              child: SizedBox(
                height: visibleHeight,
                child: ListView.separated(
                  itemCount: state.placeSuggestions.length,
                  itemBuilder: (context, index) {
                    final suggestion = state.placeSuggestions[index];
                    return ListTile(
                      dense: true,
                      leading: const Icon(
                        Icons.location_on,
                        color: AppTheme.subtleTextColor,
                      ),
                      title: Text(
                        suggestion.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'Kanit', fontSize: 14),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedSuggestion = suggestion;
                          _birthPlaceController.text = suggestion.description;
                        });
                        widget.viewModel.clearPlaceSuggestions();
                      },
                    );
                  },
                  separatorBuilder: (context, index) => const Divider(height: 1),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        const Row(
          children: [
            Icon(Icons.location_on, size: 14, color: AppTheme.subtleTextColor),
            SizedBox(width: 4),
            Expanded(
              child: Text(
                'ระบบจะดึงพิกัดเพื่อความแม่นยำในการคำนวณ',
                style: TextStyle(
                  fontFamily: 'Kanit',
                  fontSize: 11,
                  color: AppTheme.subtleTextColor,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGenderField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'เพศ',
          style: TextStyle(
            fontFamily: 'Kanit',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppTheme.textColor,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _GenderOptionButton(
                label: 'ชาย',
                isSelected: _selectedGender == BaziGender.male,
                onTap: () => setState(() => _selectedGender = BaziGender.male),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _GenderOptionButton(
                label: 'หญิง',
                isSelected: _selectedGender == BaziGender.female,
                onTap: () => setState(() => _selectedGender = BaziGender.female),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _GenderOptionButton(
                label: 'ไม่ระบุ',
                isSelected: _selectedGender == BaziGender.unspecified,
                onTap: () =>
                    setState(() => _selectedGender = BaziGender.unspecified),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _onBirthPlaceChanged(String query) {
    _selectedSuggestion = null;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      widget.viewModel.searchBirthPlaces(query);
    });
  }

  void _onConfirm() {
    final birthDate = _birthDate;
    final birthTime = _birthTime;
    final birthPlace = _birthPlaceController.text.trim();
    final selectedSuggestion = _selectedSuggestion;
    final selectedGender = _selectedGender;
    if (birthDate == null || birthTime == null || birthPlace.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณากรอกข้อมูลให้ครบถ้วน'),
        ),
      );
      return;
    }
    if (selectedSuggestion == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('โปรดเลือกสถานที่จากรายการแนะนำ'),
        ),
      );
      return;
    }
    if (selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('โปรดเลือกเพศ'),
        ),
      );
      return;
    }

    Navigator.of(context).pop(
      BaziProfile(
        birthDate: birthDate,
        birthTime: TimeOfDayValue(
          hour: birthTime.hour,
          minute: birthTime.minute,
        ),
        birthPlace: selectedSuggestion.description,
        latitude: selectedSuggestion.latitude,
        longitude: selectedSuggestion.longitude,
        gender: selectedGender,
      ),
    );
  }
}

class _GenderOptionButton extends StatelessWidget {
  const _GenderOptionButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected ? Colors.black : const Color(0xFFF3F3F4);
    final backgroundColor = isSelected ? const Color(0xFFEFEFEF) : const Color(0xFFF3F3F4);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Kanit',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.textColor,
          ),
        ),
      ),
    );
  }
}