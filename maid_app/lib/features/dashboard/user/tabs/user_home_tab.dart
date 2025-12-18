import 'package:flutter/material.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Text('ສະບາຍດີ! ນີ້ແມ່ນໜ້າຫຼັກ'),
        SizedBox(height: 12),
        Text('ເລືອກບໍລິການ ຫຼື ເບິ່ງແມ່ບ້ານໄດ້ຈາກແຖບດ້ານລຸ່ມ'),
      ],
    );
  }
}