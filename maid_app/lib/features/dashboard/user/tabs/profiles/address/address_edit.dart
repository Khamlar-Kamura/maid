import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import 'package:maid_app/features/dashboard/user/tabs/profiles/user_profiles_service.dart';
import 'package:maid_app/features/dashboard/user/tabs/profiles/address/location/location_controller.dart';

class UserEditAddressPage extends StatefulWidget {
  final Map<String, dynamic>? existingAddress;

  const UserEditAddressPage({
    super.key,
    this.existingAddress,
  });

  @override
  State<UserEditAddressPage> createState() => _UserEditAddressPageState();
}

class _UserEditAddressPageState extends State<UserEditAddressPage> {
  final _formKey = GlobalKey<FormState>();
  static const int maxImages = 5;

  final _labelCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  int? _selectedProvinceId;
  int? _selectedDristicId;
  int? _selectedVillageId;

  LatLng? _latLng;
  bool _saving = false;
  String? _addressId;

  final MapController _mapController = MapController();
  List<Map<String, dynamic>> _images = [];

  // ===================== INIT =====================
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final locationCtrl = context.read<LocationController>();
      await locationCtrl.loadProvinces();

      if (widget.existingAddress != null) {
        final a = widget.existingAddress!;
        _addressId = a['address_id'];
        _labelCtrl.text = a['label'] ?? '';
        _addressCtrl.text = a['address_text'] ?? '';

        _selectedProvinceId = a['province_id'];
        _selectedDristicId = a['dristic_id'];
        _selectedVillageId = a['village_id'];

        if (_selectedProvinceId != null) {
          await locationCtrl.loadDristics(_selectedProvinceId!);
        }
        if (_selectedDristicId != null) {
          await locationCtrl.loadVillages(_selectedDristicId!);
        }

        if (a['latitude'] != null && a['longitude'] != null) {
          _latLng = LatLng(
            double.parse(a['latitude'].toString()),
            double.parse(a['longitude'].toString()),
          );
        }

        _images = List<Map<String, dynamic>>.from(a['images'] ?? []);
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _addressCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // ===================== IMAGE =====================
  Future<File> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath =
        p.join(dir.path, 'addr_${DateTime.now().millisecondsSinceEpoch}.jpg');

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 65,
      minWidth: 800,
      minHeight: 500,
      format: CompressFormat.jpeg,
    );

    if (result == null) throw Exception('Compress failed');
    return File(result.path);
  }

  // ===================== LOCATION =====================
  Future<void> _pickCurrentLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      _snack('ກະລຸນາເປີດ Location');
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _snack('ບໍ່ມີສິດເຂົ້າເຖິງ Location');
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    setState(() {
      _latLng = LatLng(pos.latitude, pos.longitude);
    });
    _mapController.move(_latLng!, 16);
  }

  // ===================== SAVE =====================
  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) return;
    if (_latLng == null) {
      _snack('ກະລຸນາເລືອກຕຳແໜ່ງ');
      return;
    }

    setState(() => _saving = true);

    try {
      final data = {
        'label': _labelCtrl.text.trim(),
        'address_text': _addressCtrl.text.trim(),
        'province_id': _selectedProvinceId,
        'dristic_id': _selectedDristicId,
        'village_id': _selectedVillageId,
        'latitude': _latLng!.latitude,
        'longitude': _latLng!.longitude,
      };

      if (_addressId == null) {
        final created = await UserProfileService.createAddress(data);
        _addressId = created['address_id'];
        _snack('ບັນທຶກທີ່ຢູ່ແລ້ວ');
      } else {
        await UserProfileService.updateAddress(_addressId!, data);
        _snack('ອັບເດດທີ່ຢູ່ແລ້ວ');
      }
    } catch (e) {
      _snack('ບັນທຶກບໍ່ສຳເລັດ');
    } finally {
      setState(() => _saving = false);
    }
  }

  // ===================== IMAGES =====================
  Future<void> _addAddressImage() async {
    if (_addressId == null) {
      _snack('ກະລຸນາບັນທຶກທີ່ຢູ່ກ່ອນ');
      return;
    }

    if (_images.length >= maxImages) {
      _snack('ເພີ່ມຮູບໄດ້ສູງສຸດ $maxImages ຮູບ');
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    try {
      final compressed = await _compressImage(File(picked.path));
      final img = await UserProfileService.uploadAddressImage(
        _addressId!,
        compressed,
      );
      setState(() => _images.add(img));
    } catch (_) {
      _snack('ອັບໂຫຼດຮູບບໍ່ສຳເລັດ');
    }
  }

  Future<void> _deleteImage(String imageId) async {
    await UserProfileService.deleteAddressImage(imageId);
    setState(() {
      _images.removeWhere((i) => i['image_id'] == imageId);
    });
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;
    final center = _latLng ?? const LatLng(17.9667, 102.6000);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingAddress == null
            ? 'ເພີ່ມທີ່ຢູ່'
            : 'ແກ້ໄຂທີ່ຢູ່'),
        backgroundColor: teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _text('ປ້າຍຊື່', _labelCtrl, required: true),
              _text('ທີ່ຢູ່', _addressCtrl, required: true),

              _provinceDropdown(),
              _dristicDropdown(),
              _villageDropdown(),

              const SizedBox(height: 12),
              _map(center),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.my_location),
                label: const Text('ໃຊ້ຕຳແໜ່ງປັດຈຸບັນ'),
                onPressed: _pickCurrentLocation,
              ),

              const SizedBox(height: 20),
              _imagesUI(),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: teal,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _saving ? null : _saveAddress,
                  child: Text(_saving ? 'ກຳລັງບັນທຶກ...' : 'ບັນທຶກ'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // ===================== COMPONENTS =====================
 Widget _provinceDropdown() {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Consumer<LocationController>(
      builder: (_, lc, __) {
        final hasValue = lc.provinces
            .any((p) => p['pr_id'] == _selectedProvinceId);

        return DropdownButtonFormField<int>(
          value: hasValue ? _selectedProvinceId : null,
          decoration: const InputDecoration(
            labelText: 'ແຂວງ',
            border: OutlineInputBorder(),
          ),
          items: lc.provinces.map<DropdownMenuItem<int>>((p) {
            return DropdownMenuItem<int>(
              value: p['pr_id'],
              child: Text(p['pr_name']),
            );
          }).toList(),
          onChanged: (v) {
            setState(() {
              _selectedProvinceId = v;
              _selectedDristicId = null;
              _selectedVillageId = null;
            });
            if (v != null) {
              context.read<LocationController>().loadDristics(v);
            }
          },
          validator: (v) => v == null ? 'ກະລຸນາເລືອກແຂວງ' : null,
        );
      },
    ),
  );
}


 Widget _dristicDropdown() {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Consumer<LocationController>(
      builder: (_, lc, __) {
        final hasValue = lc.dristics
            .any((d) => d['dr_id'] == _selectedDristicId);

        return DropdownButtonFormField<int>(
          value: hasValue ? _selectedDristicId : null,
          decoration: const InputDecoration(
            labelText: 'ເມືອງ',
            border: OutlineInputBorder(),
          ),
          items: lc.dristics.map<DropdownMenuItem<int>>((d) {
            return DropdownMenuItem<int>(
              value: d['dr_id'],
              child: Text(d['dr_name']),
            );
          }).toList(),
          onChanged: lc.dristics.isEmpty
              ? null
              : (v) {
                  setState(() {
                    _selectedDristicId = v;
                    _selectedVillageId = null;
                  });
                  if (v != null) {
                    context.read<LocationController>().loadVillages(v);
                  }
                },
          validator: (v) => v == null ? 'ກະລຸນາເລືອກເມືອງ' : null,
        );
      },
    ),
  );
}

 Widget _villageDropdown() {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Consumer<LocationController>(
      builder: (_, lc, __) {
        final hasValue = lc.villages
            .any((v) => v['vill_id'] == _selectedVillageId);

        return DropdownButtonFormField<int>(
          value: hasValue ? _selectedVillageId : null,
          decoration: const InputDecoration(
            labelText: 'ບ້ານ',
            border: OutlineInputBorder(),
          ),
          items: lc.villages.map<DropdownMenuItem<int>>((v) {
            return DropdownMenuItem<int>(
              value: v['vill_id'],
              child: Text(v['vill_name']),
            );
          }).toList(),
          onChanged: lc.villages.isEmpty
              ? null
              : (v) {
                  setState(() {
                    _selectedVillageId = v;
                  });
                },
          validator: (v) => v == null ? 'ກະລຸນາເລືອກບ້ານ' : null,
        );
      },
    ),
  );
}

  Widget _map(LatLng center) {
    return SizedBox(
      height: 220,
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: center,
          initialZoom: 14,
          onTap: (_, latlng) => setState(() => _latLng = latlng),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'maid_app',
          ),
          if (_latLng != null)
            MarkerLayer(markers: [
              Marker(
                point: _latLng!,
                width: 40,
                height: 40,
                child: const Icon(Icons.location_on,
                    color: Colors.red, size: 40),
              )
            ])
        ],
      ),
    );
  }

  Widget _imagesUI() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        ..._images.map((img) => Stack(
              children: [
                Image.network(img['image_url'],
                    width: 90, height: 90, fit: BoxFit.cover),
                Positioned(
                  top: 0,
                  right: 0,
                  child: InkWell(
                    onTap: () => _deleteImage(img['image_id']),
                    child: const CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.black54,
                      child:
                          Icon(Icons.close, size: 12, color: Colors.white),
                    ),
                  ),
                )
              ],
            )),
        InkWell(
          onTap: _addAddressImage,
          child: Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.teal),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.add, color: Colors.teal),
          ),
        )
      ],
    );
  }

  Widget _text(String label, TextEditingController c,
      {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        validator:
            required ? (v) => v == null || v.isEmpty ? 'ຈຳເປັນ' : null : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}