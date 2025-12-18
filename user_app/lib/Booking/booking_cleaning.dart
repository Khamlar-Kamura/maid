import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/user_dashboard.dart';
import '../screens/multi_booking_content.dart';
import '../screens/adress.dart';
import '../models/addressModel.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../screens/payment/payment.dart';

class BookingCleaningScreen extends StatefulWidget {
  final Service service;
  const BookingCleaningScreen({super.key, required this.service});

  @override
  State<BookingCleaningScreen> createState() => _BookingCleaningScreenState();
}

class _BookingCleaningScreenState extends State<BookingCleaningScreen> {
  final TextEditingController locationController = TextEditingController();

  int selectedTab = 0;
  double? _selectedHour;
  int _bedroomCount = 1;
  int _bathroomCount = 1;
  bool _isIroningSelected = false;
  bool _isCookingSelected = false;
  bool _isDishwashingSelected = false;
  bool _isBabysittingSelected = false;
  double? _backendPrice;
  bool _isLoadingPrice = false;

  String? _selectedResidence;
  static const _hourOptions = <double>[2, 2.5, 3, 3.5, 4, 4.5, 6, 8];
  static const _timeOptions = <String>[
    '10:00', '11:00', '12:00', '13:00', '14:00', '15:00', 
    '16:00', '17:00', '18:00', '19:00', '19:30'
  ];
  
  final List<String> _residenceTypes = [
    'ບ້ານຊັ້ນດຽວ', 'ບ້ານສອງຊັ້ນ', 'ຫໍພັກໜື່ງຫ້ອງນອນ', 
    'ຫໍພັກສອງຫ້ອງນອນ', 'ສຳນັກງານ'
  ];
  
  final List<String> _otherRoomOptions = [
    'ຫ້ອງຄົວ', 'ຫ້ອງຮັບແຂກ', 'ຫ້ອງທຳອິດ', 'ຫ້ອງກັບເກີບ', 'ຫ້ອງອື່ນໆ'
  ];
  
  List<String> _selectedOtherRooms = [];
  DateTime? selectedDate;
  String? selectedTime;
  AddressModel? _selectedAddress;

  @override
  void initState() {
    super.initState();
    _initializeFCM();
    // เพิ่มการ calculate ราคาเริ่มต้น
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerPriceCalculation();
    });
  }

  Future<void> _initializeFCM() async {
    try {
      NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
        alert: true, announcement: false, badge: true, carPlay: false,
        criticalAlert: false, provisional: false, sound: true,
      );

      print('🔔 FCM Permission status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        String? token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          print('📱 FCM Token obtained: ${token.substring(0, 20)}...');
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('fcm_token', token);
          print('✅ FCM Token saved to SharedPreferences');
        } else {
          print('⚠️ Failed to get FCM token');
        }
      } else {
        print('⚠️ FCM permission denied');
      }

      FirebaseMessaging.instance.onTokenRefresh.listen((String token) {
        print('🔄 FCM Token refreshed: ${token.substring(0, 20)}...');
        SharedPreferences.getInstance().then((prefs) {
          prefs.setString('fcm_token', token);
        });
      });
    } catch (e) {
      print('❌ FCM initialization error: $e');
    }
  }

  // แก้ไข - เพิ่ม auto-trigger เมื่อข้อมูลเปลี่ยน
  void _updateAndPrice(VoidCallback mutate) {
    setState(mutate);
    _triggerPriceCalculation();
  }

  // เพิ่ม method สำหรับ trigger การคำนวณราคา
  void _triggerPriceCalculation() {
    if (_selectedHour != null && _selectedResidence != null) {
      print('🧮 Triggering price calculation...');
      fetchBackendPrice();
    } else {
      print('⚠️ Missing required data for price calculation: hour=$_selectedHour, residence=$_selectedResidence');
    }
  }

  String _hourLabel(double h) =>
      (h % 1 == 0) ? '${h.toInt()} ຊົ່ວໂມງ' : '${h.floor()}ຊົ່ວໂມງ ເຄີ່ງ';

  Future<void> fetchBackendPrice() async {
    if (_selectedHour == null || _selectedResidence == null) {
      print('⚠️ Cannot calculate price - missing hour or residence');
      return;
    }
    
    setState(() => _isLoadingPrice = true);

    final url = Uri.parse('http://172.20.10.2:5001/api/pricing/calculate');
    final body = {
      "service_type": widget.service.name,
      "hours": _selectedHour,
      "residence": _selectedResidence,
      "bedrooms": _bedroomCount,
      "bathrooms": _bathroomCount,
      "other_rooms": _selectedOtherRooms,
      "special_services": [
        if (_isIroningSelected) "ironing",
        if (_isCookingSelected) "cooking",
        if (_isDishwashingSelected) "dishwashing",
        if (_isBabysittingSelected) "babysitting",
      ]
    };

    print('🧮 Calculating price with body: ${jsonEncode(body)}');

    try {
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body)
      );
      
      print('📊 Price calculation response: ${res.statusCode}');
      print('📊 Price calculation body: ${res.body}');
      
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final price = (data['price'] as num?)?.toDouble();
        setState(() => _backendPrice = price);
        print('💰 Price calculated: $price LAK');
      } else {
        print('❌ Price calculation failed: ${res.statusCode} - ${res.body}');
        setState(() => _backendPrice = null);
      }
    } catch (e) {
      print('❌ Price calculation error: $e');
      setState(() => _backendPrice = null);
    } finally {
      if (mounted) setState(() => _isLoadingPrice = false);
    }
  }

  Future<Map<String, dynamic>> _buildBookingPayload() async {
    final addr = _selectedAddress!;
    final expiresAt = DateTime.now().add(const Duration(hours: 2)).toIso8601String();

    String? fcmToken;
    try {
      final prefs = await SharedPreferences.getInstance();
      fcmToken = prefs.getString('fcm_token');
      print('📱 FCM Token from SharedPreferences: ${fcmToken?.substring(0, 20) ?? 'null'}...');
    } catch (e) {
      print('⚠️ Failed to get FCM token from SharedPreferences: $e');
    }

    return {
      "service_type": widget.service.name,
      "hours": _selectedHour,
      "residence": _selectedResidence,
      "bedrooms": _bedroomCount,
      "bathrooms": _bathroomCount,
      "other_rooms": _selectedOtherRooms,
      "date": selectedDate == null ? null : 
        "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}",
      "time": selectedTime,
      "address": {
        "name": addr.name,
        "placeName": addr.placeName,
        "phone": addr.phone,
        "details": addr.details,
        "note": addr.note,
        "lat": addr.location.latitude,
        "lng": addr.location.longitude,
      },
      "special_services": [
        if (_isIroningSelected) "ironing",
        if (_isCookingSelected) "cooking",
        if (_isDishwashingSelected) "dishwashing",
        if (_isBabysittingSelected) "babysitting",
      ],
      "status": "ລໍຖ້າດຳເນີນການ",
      "expires_at": expiresAt,
      "total_price": _backendPrice,
      "fcm_token": fcmToken,
    };
  }

  Widget _decoratedBox(Widget child) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Colors.black, width: 1.5),
      borderRadius: BorderRadius.circular(16),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    constraints: const BoxConstraints(minHeight: 48),
    alignment: Alignment.centerLeft,
    child: child,
  );

  Future<void> _showDatePickerBottomSheet() async {
    DateTime temp = selectedDate ?? DateTime.now();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final h = MediaQuery.of(ctx).size.height * 0.55;
        return SizedBox(
          height: h,
          child: Localizations.override(
            context: ctx,
            locale: const Locale('lo', 'LA'),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 44, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 8),
                const Text('ເລືອກວັນ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Expanded(
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Colors.teal, onPrimary: Colors.white, onSurface: Colors.black,
                      ),
                    ),
                    child: CalendarDatePicker(
                      initialDate: temp.isBefore(DateTime.now()) ? DateTime.now() : temp,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      onDateChanged: (d) => temp = d,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Row(children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('ຍົກເລີກ'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                        onPressed: () {
                          _updateAndPrice(() => selectedDate = temp);
                          Navigator.pop(ctx);
                        },
                        child: const Text('ຕົກລົງ'),
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasAny = [_selectedHour, _selectedResidence, selectedDate, selectedTime, _selectedAddress].any((e) => e != null);
    final ready = [_selectedHour, _selectedResidence, selectedDate, selectedTime, _selectedAddress].every((e) => e != null);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.service.name, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.teal,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: _TabButton(active: selectedTab == 0, text: 'ລາຍມື້', onTap: () => setState(() => selectedTab = 0))),
              Expanded(child: _TabButton(active: selectedTab == 1, text: 'ຈອງຫຼາຍມື້', onTap: () => setState(() => selectedTab = 1))),
            ]),
            const SizedBox(height: 16),
            if (selectedTab == 0) ...[
              // Hours
              Row(children: [
                const Expanded(
                  flex: 2,
                  child: Text('ກະລຸນາເລືອກເວລາບໍລິການ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  flex: 2,
                  child: _decoratedBox(
                    DropdownButtonHideUnderline(
                      child: DropdownButton<double>(
                        value: _selectedHour,
                        isExpanded: true,
                        hint: const Text('ເລືອກເວລາບໍລິການ', style: TextStyle(color: Colors.grey)),
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        items: _hourOptions.map((h) => DropdownMenuItem(
                          value: h,
                          child: Text(_hourLabel(h), style: TextStyle(
                            color: _selectedHour == h ? Colors.teal : Colors.black,
                            fontWeight: FontWeight.bold,
                          )),
                        )).toList(),
                        onChanged: (v) => _updateAndPrice(() => _selectedHour = v),
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 16),

              // Residence
              Row(children: [
                const Expanded(
                  flex: 2,
                  child: Text('ກະລຸນາເລືອກປະເພດທີ່ພັກ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  flex: 2,
                  child: _decoratedBox(
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedResidence,
                        isExpanded: true,
                        hint: const Text('ເລືອກປະເພດທີ່ພັກ', style: TextStyle(color: Colors.grey)),
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        items: _residenceTypes.map((t) => DropdownMenuItem(
                          value: t,
                          child: Text(t, style: TextStyle(
                            color: _selectedResidence == t ? Colors.teal : Colors.black,
                            fontWeight: FontWeight.bold,
                          )),
                        )).toList(),
                        onChanged: (v) => _updateAndPrice(() => _selectedResidence = v),
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 25),

              // ส่วนที่เหลือของ UI...
              _Box(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CounterRow(
                    label: 'ຫ້ອງນອນ', value: _bedroomCount,
                    onDec: _bedroomCount > 0 ? () => _updateAndPrice(() => _bedroomCount--) : null,
                    onInc: _bedroomCount < 5 ? () => _updateAndPrice(() => _bedroomCount++) : null,
                  ),
                  const Divider(height: 16, thickness: 1, color: Colors.black),
                  CounterRow(
                    label: 'ຫ້ອງນ້ຳ', value: _bathroomCount,
                    onDec: _bathroomCount > 0 ? () => _updateAndPrice(() => _bathroomCount--) : null,
                    onInc: _bathroomCount < 5 ? () => _updateAndPrice(() => _bathroomCount++) : null,
                  ),
                  const Divider(height: 16, thickness: 1, color: Colors.black),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('ຫ້ອງອື່ນໆ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
                    SizedBox(
                      width: 220,
                      child: GestureDetector(
                        onTap: () async {
                          final result = await showDialog<List<String>>(
                            context: context,
                            builder: (_) => _OtherRoomsDialog(options: _otherRoomOptions, initial: _selectedOtherRooms),
                          );
                          if (result != null) _updateAndPrice(() => _selectedOtherRooms = result);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 1.2),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                          ),
                          child: Text(
                            _selectedOtherRooms.isEmpty ? 'ເລືອກຫ້ອງ' : _selectedOtherRooms.join(', '),
                            style: const TextStyle(fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ]),
                ]),
              ),
              const SizedBox(height: 20),

              // Address section...
              if (_selectedAddress == null)
                InkWell(
                  onTap: () async {
                    final result = await Navigator.push<AddressModel>(
                      context, MaterialPageRoute(builder: (_) => const AddAddressScreen()),
                    );
                    if (result != null) setState(() => _selectedAddress = result);
                  },
                  child: Container(
                    height: 56, alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.black, width: 1.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text('+ ເພີ່ມທີ່ຢູ່ໃໝ່ຂອງທ່ານ',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal)),
                  ),
                )
              else
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('ລາຍລະອຽດທີ່ຢູ່', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.08),
                      border: Border.all(color: Colors.teal, width: 1.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _buildAddressRow('ຊື່:', _selectedAddress!.name),
                        _buildAddressRow('ຊື່ສະຖານທີ່:', _selectedAddress!.placeName),
                        _buildAddressRow('ເບີ:', _selectedAddress!.phone),
                        if (_selectedAddress!.details.isNotEmpty)
                          _buildAddressRow('ລາຍລະອຽດ:', _selectedAddress!.details),
                        if (_selectedAddress!.note.isNotEmpty)
                          _buildAddressRow('ໝາຍເຫດ:', _selectedAddress!.note),
                        _buildAddressRow('ພິກັດ:', '${_selectedAddress!.location.latitude}, ${_selectedAddress!.location.longitude}'),
                        const SizedBox(height: 24),
                      ]),
                      Positioned(
                        bottom: -8, right: -8,
                        child: IconButton(
                          icon: const Icon(Icons.edit, color: Colors.teal),
                          onPressed: () async {
                            final result = await Navigator.push<AddressModel>(
                              context,
                              MaterialPageRoute(builder: (_) => AddAddressScreen(existingAddress: _selectedAddress)),
                            );
                            if (result != null) setState(() => _selectedAddress = result);
                          },
                        ),
                      ),
                    ]),
                  ),
                ]),
              const SizedBox(height: 16),

              const Text('ທ່ານຢາກໃຫ້ບໍລິການຕອນໃດ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              // Date & time
              Row(children: [
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: _showDatePickerBottomSheet,
                    child: _decoratedBox(
                      SizedBox(
                        height: 48,
                        child: Row(children: [
                          const Icon(Icons.calendar_today, color: Colors.teal),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              selectedDate == null ? 'ເລືອກວັນ' : 
                                '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.expand_more, color: Colors.black54),
                        ]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: _decoratedBox(
                    SizedBox(
                      height: 48,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedTime,
                          isExpanded: true,
                          dropdownColor: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          items: _timeOptions.map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t, style: TextStyle(
                              color: selectedTime == t ? Colors.teal : Colors.black,
                              fontWeight: FontWeight.bold,
                            )),
                          )).toList(),
                          onChanged: (v) => _updateAndPrice(() => selectedTime = v),
                          hint: const Text('ເລືອກເວລາ'),
                          icon: const Icon(Icons.expand_more, color: Colors.black54),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 16),

              const Text('ບໍລິການພິເສດ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(children: [
                    AnimatedCheckboxTile(
                      title: 'ລີດເຄື່ອງ +20.000Kip (รีดผ้า)',
                      value: _isIroningSelected, icon: Icons.iron, color: Colors.orange,
                      onChanged: (v) => _updateAndPrice(() => _isIroningSelected = v),
                    ),
                    AnimatedCheckboxTile(
                      title: 'ແຕ່ງກິນ +20.000Kip (ทำอาหาร)',
                      value: _isCookingSelected, icon: Icons.restaurant_menu, color: Colors.redAccent,
                      onChanged: (v) => _updateAndPrice(() => _isCookingSelected = v),
                    ),
                  ]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(children: [
                    AnimatedCheckboxTile(
                      title: 'ລ້າງຈານ +20.000Kip (ล้างจาน)',
                      value: _isDishwashingSelected, icon: Icons.local_dining, color: Colors.blue,
                      onChanged: (v) => _updateAndPrice(() => _isDishwashingSelected = v),
                    ),
                    AnimatedCheckboxTile(
                      title: 'ດູແລເດັກນ້ອຍ +20.000Kip (ดูแลเด็กเล็ก)',
                      value: _isBabysittingSelected, icon: Icons.child_friendly, color: Colors.green,
                      onChanged: (v) => _updateAndPrice(() => _isBabysittingSelected = v),
                    ),
                  ]),
                ),
              ]),
            ] else ...[
              const MultiBookingContent(),
            ],
          ]),
        ),
      ),
      
      // แก้ไข bottomNavigationBar
      bottomNavigationBar: hasAny ? Column(mainAxisSize: MainAxisSize.min, children: [
        const Divider(color: Colors.teal, thickness: 2, height: 0),
        Container(
          color: Colors.teal,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(
              'ຄ່າບໍລິການ: ${_backendPrice?.toStringAsFixed(0) ?? "-"} ກີບ',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)
            ),
            _isLoadingPrice ? 
              const SizedBox(
                width: 24, height: 24,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 3,
                ),
              ) :
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.teal,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: !ready ? null : () async {
                  try {
                    // ตรวจสอบ token
                    final prefs = await SharedPreferences.getInstance();
                    final token = prefs.getString('token'); // แก้ไข - ใช้ 'token' แทน 'userToken'

                    if (token == null) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('ກະລຸນາເຂົ້າສູ່ລະບົບກ່ອນ')),
                        );
                      }
                      return;
                    }

                    // ตรวจสอบราคา
                    if (_backendPrice == null) {
                      print('⚠️ Price not calculated, triggering calculation...');
                      await fetchBackendPrice();
                      if (_backendPrice == null) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('ກະລຸນາລໍຖ້າ ກຳລັງຄິດໄລ່ລາຄາ...')),
                          );
                        }
                        return;
                      }
                    }

                    // สร้าง booking payload
                    final bookingData = await _buildBookingPayload();
                    
                    print('💰 Going to payment with data: ${jsonEncode({
                      ...bookingData,
                      'price': _backendPrice,
                      'total_price': _backendPrice,
                    })}');

                    // ไปหน้า payment
                    if (mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentScreen(
                            booking: {
                              ...bookingData,
                              'price': _backendPrice,
                              'total_price': _backendPrice,
                            },
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    print('❌ Error in payment process: $e');
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('ເກີດຂໍ້ຜິດພາດ: $e')),
                      );
                    }
                  }
                },
                child: const Text('ຊຳລະເງິນ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
          ]),
        ),
      ]) : null,
    );
  }
}

// Widget classes อื่นๆ ยังคงเหมือนเดิม...
class _TabButton extends StatelessWidget {
  final bool active;
  final String text;
  final VoidCallback onTap;
  const _TabButton({required this.active, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isLeft = text == 'ລາຍມື້';
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.teal),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isLeft ? 8 : 0),
            bottomLeft: Radius.circular(isLeft ? 8 : 0),
            topRight: Radius.circular(isLeft ? 0 : 8),
            bottomRight: Radius.circular(isLeft ? 0 : 8),
          ),
          color: active ? Colors.teal : Colors.white,
        ),
        alignment: Alignment.center,
        child: Text(text, style: TextStyle(
          fontWeight: FontWeight.bold,
          color: active ? Colors.white : Colors.black
        )),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  final Widget child;
  const _Box({required this.child});
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 1.2),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1)
          )
        ],
      ),
      child: child,
    );
  }
}

class CounterRow extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback? onDec;
  final VoidCallback? onInc;
  
  const CounterRow({
    super.key,
    required this.label,
    required this.value,
    this.onDec,
    this.onInc
  });

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
      Row(children: [
        IconButton(
          icon: const Icon(Icons.remove_circle_outline, color: Colors.black, size: 28),
          onPressed: onDec
        ),
        SizedBox(
          width: 36,
          child: Text('$value', textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.teal)
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline, color: Colors.black, size: 28),
          onPressed: onInc
        ),
      ]),
    ]);
  }
}

class _OtherRoomsDialog extends StatefulWidget {
  final List<String> options;
  final List<String> initial;
  const _OtherRoomsDialog({required this.options, required this.initial});
  
  @override
  State<_OtherRoomsDialog> createState() => _OtherRoomsDialogState();
}

class _OtherRoomsDialogState extends State<_OtherRoomsDialog> {
  late List<String> selected = List.from(widget.initial);
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: const Text('ເລືອກຫ້ອງອື່ນໆ'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: widget.options.map((room) {
            final checked = selected.contains(room);
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: checked ? Colors.teal.withOpacity(0.06) : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: checked ? Colors.teal : Colors.black12, width: 1.2),
              ),
              child: CheckboxListTile(
                value: checked,
                onChanged: (v) => setState(() =>
                  v == true ? selected.add(room) : selected.remove(room)
                ),
                title: Text(room, style: TextStyle(
                  color: checked ? Colors.teal : Colors.black,
                  fontWeight: FontWeight.w600,
                )),
                activeColor: Colors.teal,
                checkColor: Colors.white,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.teal),
          child: const Text('ຕົກລົງ'),
          onPressed: () => Navigator.of(context).pop(selected),
        ),
      ],
    );
  }
}

Widget _buildAddressRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        flex: 2,
        child: Text(label, style: const TextStyle(color: Colors.black54, fontSize: 14))
      ),
      Expanded(
        flex: 3,
        child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))
      ),
    ]),
  );
}

class AnimatedCheckboxTile extends StatelessWidget {
  final String title;
  final bool value;
  final IconData icon;
  final Color color;
  final ValueChanged<bool> onChanged;

  const AnimatedCheckboxTile({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      title: Row(children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, anim) => RotationTransition(
            turns: child.key == const ValueKey('on') ? anim : Tween<double>(begin: 0.8, end: 1).animate(anim),
            child: child
          ),
          child: Icon(icon,
            key: ValueKey(value ? 'on' : 'off'),
            color: value ? color : Colors.grey,
            size: 26
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(title)),
      ]),
      value: value,
      onChanged: (val) => onChanged(val ?? false),
      activeColor: color,
      controlAffinity: ListTileControlAffinity.trailing,
      contentPadding: const EdgeInsets.symmetric(horizontal: 0),
    );
  }
}