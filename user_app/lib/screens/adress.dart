import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../user_profiles_controller.dart';

class UserEditAddressPage extends StatefulWidget {
  final Map<String, dynamic>? address; // null = create

  const UserEditAddressPage({super.key, this.address});

  @override
  State<UserEditAddressPage> createState() => _UserEditAddressPageState();
}

class _UserEditAddressPageState extends State<UserEditAddressPage> {
  final _nameCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _detailCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  final MapController _mapController = MapController();
  LatLng? _selectedLatLng;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.address != null) {
      final a = widget.address!;
      _nameCtrl.text = a['label'] ?? '';
      _placeCtrl.text = a['address_text'] ?? '';
      _phoneCtrl.text = (a['phone'] ?? '').replaceFirst('+85620', '');
      _detailCtrl.text = a['details'] ?? '';
      _noteCtrl.text = a['note'] ?? '';
      if (a['latitude'] != null && a['longitude'] != null) {
        _selectedLatLng = LatLng(a['latitude'], a['longitude']);
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _placeCtrl.dispose();
    _phoneCtrl.dispose();
    _detailCtrl.dispose();
    _noteCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // =========================
  // SAVE
  // =========================
  Future<void> _save() async {
    if (_saving) return;

    if (_nameCtrl.text.trim().isEmpty ||
        _placeCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.length != 8 ||
        _selectedLatLng == null) {
      _toast('ກະລຸນາປ້ອນຂໍ້ມູນໃຫ້ຄົບ');
      return;
    }

    setState(() => _saving = true);

    final data = {
      'label': _nameCtrl.text.trim(),
      'address_text': _placeCtrl.text.trim(),
      'phone': '+85620${_phoneCtrl.text.trim()}',
      'details': _detailCtrl.text.trim(),
      'note': _noteCtrl.text.trim(),
      'latitude': _selectedLatLng!.latitude,
      'longitude': _selectedLatLng!.longitude,
    };

    final ctrl = context.read<UserProfilesController>();
    bool ok;

    if (widget.address == null) {
      ok = await ctrl.addAddress(data);
    } else {
      ok = await ctrl.updateAddress(
        widget.address!['address_id'],
        data,
      );
    }

    setState(() => _saving = false);

    if (ok && mounted) {
      Navigator.pop(context, true); // บอกหน้าก่อนหน้าให้ reload
    }
  }

  // =========================
  // LOCATION
  // =========================
  Future<void> _pickMyLocation() async {
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    setState(() {
      _selectedLatLng = LatLng(pos.latitude, pos.longitude);
    });
    _mapController.move(_selectedLatLng!, 16);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;
    final center = _selectedLatLng ?? const LatLng(17.9667, 102.6000);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.address == null ? 'ເພີ່ມທີ່ຢູ່' : 'ແກ້ໄຂທີ່ຢູ່'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _input('ຊື່ຜູ້ຕິດຕໍ່', _nameCtrl),
            _input('ຊື່ສະຖານທີ່', _placeCtrl),
            _phoneInput(),
            _input('ລາຍລະອຽດ', _detailCtrl),
            _input('ໝາຍເຫດ', _noteCtrl, max: 4),

            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 14,
                  onTap: (_, p) {
                    setState(() => _selectedLatLng = p);
                    _mapController.move(p, 16);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  ),
                  if (_selectedLatLng != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _selectedLatLng!,
                          child: const Icon(Icons.location_on,
                              color: Colors.red, size: 40),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: const Icon(Icons.my_location),
              label: const Text('ໃຊ້ຕຳແໜ່ງຂ້ອຍ'),
              onPressed: _pickMyLocation,
              style: ElevatedButton.styleFrom(backgroundColor: teal),
            ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: teal,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _save,
                child: _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('ບັນທຶກ'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(String label, TextEditingController c,
      {int max = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        maxLines: max,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _phoneInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: _phoneCtrl,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          LengthLimitingTextInputFormatter(8),
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: const InputDecoration(
          labelText: 'ເບີໂທ',
          prefixText: '+85620 ',
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}