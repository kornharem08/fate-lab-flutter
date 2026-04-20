import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.displayName,
    required this.email,
    required this.birthDateText,
    required this.birthTimeText,
    required this.birthPlaceText,
    required this.onSignOut,
  });

  final String displayName;
  final String email;
  final String birthDateText;
  final String birthTimeText;
  final String birthPlaceText;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ProfileHeader(displayName: displayName, email: email),
        const SizedBox(height: 28),
        _PersonalInfoCard(
          birthDateText: birthDateText,
          birthTimeText: birthTimeText,
          birthPlaceText: birthPlaceText,
        ),
        const SizedBox(height: 36),
        _SignOutArea(onSignOut: onSignOut),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.displayName,
    required this.email,
  });

  final String displayName;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 2),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/stitch/modern_divination_hub/profile_avatar.jpg',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: const TextStyle(
                  fontFamily: 'Kanit',
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: const TextStyle(
                  fontFamily: 'Kanit',
                  fontSize: 18,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF5F5E5E),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PersonalInfoCard extends StatelessWidget {
  const _PersonalInfoCard({
    required this.birthDateText,
    required this.birthTimeText,
    required this.birthPlaceText,
  });

  final String birthDateText;
  final String birthTimeText;
  final String birthPlaceText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1A1C1C),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              _CardIcon(),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'ข้อมูลส่วนตัว',
                  style: TextStyle(
                    fontFamily: 'Kanit',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Color(0xFF777777),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _InfoRow(label: 'วันเกิด', value: birthDateText),
          const SizedBox(height: 12),
          _InfoRow(label: 'เวลาเกิด', value: birthTimeText),
          const SizedBox(height: 12),
          _InfoRow(label: 'สถานที่เกิด', value: birthPlaceText),
        ],
      ),
    );
  }
}

class _CardIcon extends StatelessWidget {
  const _CardIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.person_outline,
        color: Colors.black,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 84,
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Kanit',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF777777),
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Kanit',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A1C1C),
            ),
          ),
        ),
      ],
    );
  }
}

class _SignOutArea extends StatelessWidget {
  const _SignOutArea({required this.onSignOut});

  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onSignOut,
            icon: const Icon(Icons.logout),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(
                fontFamily: 'Kanit',
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            label: const Text('ออกจากระบบ'),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'เวอร์ชัน 2.4.0 (เฟท คอร์)',
          style: TextStyle(
            fontFamily: 'Kanit',
            fontSize: 11,
            fontWeight: FontWeight.w300,
            color: Color(0xFF777777),
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}