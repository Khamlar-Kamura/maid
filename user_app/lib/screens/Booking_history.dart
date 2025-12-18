import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:async';
import '../services/api_service1.dart';
import '../models/user_model.dart';
import '../models/booking_model.dart';
import '../Booking/bookingdetail.dart';
import 'payment/payment.dart';
import '../main.dart';
import 'package:http/http.dart' as http;

class WaveSpinner extends StatefulWidget {
  final double size;
  final Color color;

  const WaveSpinner({
    super.key,
    this.size = 50.0,
    this.color = Colors.teal,
  });

  @override
  State<WaveSpinner> createState() => _WaveSpinnerState();
}

class _WaveSpinnerState extends State<WaveSpinner>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      4,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 1200),
        vsync: this,
      ),
    );

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
    }).toList();

    for (int i = 0; i < _controllers.length; i++) {
      Timer(Duration(milliseconds: i * 200), () {
        if (mounted) {
          _controllers[i].repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(4, (index) {
          return AnimatedBuilder(
            animation: _animations[index],
            builder: (context, child) {
              return Container(
                width: widget.size / 6,
                height: widget.size * _animations[index].value * 0.8 +
                    widget.size * 0.2,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(widget.size / 12),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

class UserDashboard extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String token;

  const UserDashboard({super.key, required this.userData, required this.token});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> with RouteAware {
  final ApiService _apiService = ApiService();
  late User _user;
  Future<List<Booking>>? _bookingsFuture;

  @override
  void initState() {
    super.initState();
    _user = User.fromJson(widget.userData);
    _refreshBookings();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  void _refreshBookings() {
    if (mounted) {
      print('=== Refreshing Bookings ===');
      print('User ID: ${_user.id}');
      print('Token length: ${widget.token.length}');

      setState(() {
        _bookingsFuture = _apiService.fetchMyBookings(widget.token);
      });
    }
  }

  Future<void> _goToPaymentScreen(BuildContext context) async {
    final bookingData = {
      'user_id': _user.id,
      'service': 'ແມ່ບ້ານ',
      'residence': 'ຄອນໂດ',
      'bedrooms': 2,
      'bathrooms': 1,
      'otherRooms': <String>[],
      'specialServices': <String>[],
      'hours': 4.0,
      'date': DateTime.now()
          .add(const Duration(days: 1))
          .toIso8601String()
          .split('T')[0],
      'time': '09:00',
      'address': <String, dynamic>{
        'name': 'ທີ່ພັກ',
        'details': 'รายละเอียดที่อยู่',
      },
      'price': 200000,
      'status': 'ລໍຖ້າດຳເນີນການ',
      'booking_date': DateTime.now().toIso8601String(),
    };

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(booking: bookingData),
      ),
    );

    if (result == true) {
      print('Payment successful - refreshing bookings');
      _refreshBookings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ການຈອງຂອງ ${_user.fullName}'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshBookings,
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Container(
        color: Colors.teal.withOpacity(0.07),
        child: RefreshIndicator(
          onRefresh: () async {
            _refreshBookings();
            await Future.delayed(const Duration(seconds: 1));
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => _goToPaymentScreen(context),
                child: const Text('ສ້າງການຈອງໃໝ່'),
              ),
              const SizedBox(height: 24),
              Text(
                'ປະຫວັດການຈອງ',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.teal[900],
                    ),
              ),
              const SizedBox(height: 12),
              _buildBookingList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    ImageProvider? imageProvider;
    if (_user.profileImage != null && _user.profileImage!.isNotEmpty) {
      if (_user.profileImage!.startsWith('http')) {
        imageProvider = NetworkImage(_user.profileImage!);
      } else {
        try {
          imageProvider =
              MemoryImage(const Base64Decoder().convert(_user.profileImage!));
        } catch (e) {
          imageProvider = null;
        }
      }
    }

    return Card(
      color: Colors.teal,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white,
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? Text(
                      _user.fullName.isNotEmpty
                          ? _user.fullName[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(fontSize: 24, color: Colors.teal),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ຍິນດີຕ້ອນຮັບ,',
                    style: TextStyle(color: Colors.white)),
                Text(
                  _user.fullName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingList() {
    return FutureBuilder<List<Booking>>(
      future: _bookingsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                WaveSpinner(size: 60.0, color: Colors.teal),
                SizedBox(height: 16),
                Text('ກຳລັງໂຫລດຂໍ້ມູນການຈອງ...'),
              ],
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildErrorWidget(snapshot.error.toString());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Text('ເຈົ້າຍັງບໍ່ມີລາຍການຈອງໃນລະບົບ'),
            ),
          );
        }

        return Column(
          children: snapshot.data!.map(_buildBookingCard).toList(),
        );
      },
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: Colors.red, size: 60),
          const SizedBox(height: 16),
          const Text(
            'ເກີດຂໍ້ຜິດພາດ',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            error.contains('Unauthorized')
                ? 'ກະລຸນາເຂົ້າສູ່ລະບົບໃໝ່'
                : 'ບໍ່ສາມາດດືງຂໍ້ມູນໄດ້',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _refreshBookings,
            child: const Text('ລອງໃໝ່'),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Booking booking) {
    Color statusColor = _getStatusColor(booking.status);
    DateTime laosTime = booking.bookingDate.add(const Duration(hours: 7));
    String formattedBookingTime =
        "${laosTime.day}/${laosTime.month}/${laosTime.year} "
        "${laosTime.hour.toString().padLeft(2, '0')}:${laosTime.minute.toString().padLeft(2, '0')} (ເວລາລາວ)";

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Stack(
        children: [
          ListTile(
            tileColor: Colors.white,
            title: Text(
              "ລະຫັດການຈອງ: ${booking.id}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("ວັນທີ່ໃຊ້ບໍລິການ: ${booking.date} ${booking.time}"),
                const SizedBox(height: 4),
                Text(
                  "ເວລາທີ່ຈອງ: $formattedBookingTime",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            trailing: Chip(
              label: Text(
                booking.status,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: statusColor,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookingDetailScreen(booking: booking),
                ),
              );
            },
          ),
          _buildPopupMenu(booking),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'ຢືນຢັນແລ້ວ':
        return Colors.green;
      case 'ລໍຖ້າດຳເນີນການ':
        return Colors.orange;
      case 'ຍົກເລີກ':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildPopupMenu(Booking booking) {
    return Positioned(
      top: 8,
      right: 8,
      child: PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20),
        onSelected: (String action) {
          if (action == 'edit') {
            _editBooking(booking);
          } else if (action == 'delete') {
            _deleteBooking(booking);
          }
        },
        itemBuilder: (BuildContext context) => [
          const PopupMenuItem<String>(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit, color: Colors.blue, size: 18),
                SizedBox(width: 8),
                Text('ແກ້ໄຂ'),
              ],
            ),
          ),
          const PopupMenuItem<String>(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete, color: Colors.red, size: 18),
                SizedBox(width: 8),
                Text('ລົບ'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editBooking(Booking booking) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('ແກ້ໄຂການຈອງ'),
          content: Text('ແກ້ໄຂການຈອງລະຫັດ: ${booking.id}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ຍົກເລີກ'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                print('Edit booking: ${booking.id}');
              },
              child: const Text('ແກ້ໄຂ'),
            ),
          ],
        );
      },
    );
  }

  void _deleteBooking(Booking booking) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning, color: Colors.red),
              SizedBox(width: 10),
              Text('ລົບການຈອງ'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ທ່ານຕ້ອງການລົບການຈອງນີ້ຫຼືບໍ່?'),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ລະຫັດການຈອງ: ${booking.id}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('ວັນທີ່: ${booking.date} ${booking.time}'),
                    Text('ສະຖານະ: ${booking.status}'),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                '⚠️ ການລົບນີ້ບໍ່ສາມາດຍົກເລີກໄດ້',
                style:
                    TextStyle(color: Colors.red, fontStyle: FontStyle.italic),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ຍົກເລີກ'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _confirmDeleteBooking(booking);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('ລົບ'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteBooking(Booking booking) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 20),
                Text('ກຳລັງລົບການຈອງ...'),
              ],
            ),
          );
        },
      );

      // เรียก API delete โดยไม่ส่ง body
      final token = widget.token;
      final response = await http.delete(
        Uri.parse('http://172.20.10.2:5001/api/bookings/${booking.id}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        // ไม่ส่ง body สำหรับ DELETE
      );

      if (mounted) {
        Navigator.of(context).pop(); // ปิด loading dialog

        print('Delete Response: ${response.statusCode}');
        print('Delete Body: ${response.body}');

        if (response.statusCode == 200) {
          _refreshBookings(); // refresh หลังลบสำเร็จ

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('ລົບການຈອງ ${booking.id} ສຳເລັດແລ້ວ'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        } else {
          final errorData = jsonDecode(response.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'ເກີດຂໍ້ຜິດພາດ: ${errorData['message'] ?? 'Unknown error'}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // ปิด loading dialog

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ເກີດຂໍ້ຜິດພາດໃນການລົບການຈອງ: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
}
