import 'package:flutter/material.dart';
import '../models/booking_model.dart';

class BookingDetailScreen extends StatelessWidget {
  final Booking booking;
  const BookingDetailScreen({super.key, required this.booking});

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('ລາຍລະອຽດການຈອງ'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Card(
            color: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(22.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Text(
                      "ລະຫັດການຈອງ:",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.teal),
                    ),
                  ),
                  Center(
                    child: Text(
                      booking.id,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildRow("ບໍລິການ:", booking.service),
                  _buildRow("ປະເພດທີ່ພັກ:", booking.residence),
                  _buildRow("ຫ້ອງນອນ:", booking.bedrooms.toString()),
                  _buildRow("ຫ້ອງນ້ຳ:", booking.bathrooms.toString()),
                  _buildRow("ຫ້ອງອື່ນໆ:", booking.otherRooms.join(', ')),
                  _buildRow("ບໍລິການພິເສດ:", booking.specialServices.join(', ')),
                  _buildRow("ຈຳນວນຊົ່ວໂມງ:", booking.hours.toString()),
                  _buildRow("ວັນທີ່:", booking.date),
                  _buildRow("ເວລາ:", booking.time),
                  _buildRow("ລາຄາ:", "${booking.price} ກີບ"),
                  _buildRow("ສະຖານະ:", booking.status),
                  const Divider(height: 24, thickness: 1, color: Colors.teal),
                  Text("ທີ່ຢູ່:", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
                  _buildRow("ຊື່:", booking.address['name'] ?? ''),
                  _buildRow("ສະຖານທີ່:", booking.address['placeName'] ?? ''),
                  _buildRow("ເບີໂທ:", booking.address['phone'] ?? ''),
                  _buildRow("ລາຍລະອຽດ:", booking.address['details'] ?? ''),
                  _buildRow("ໝາຍເຫດ:", booking.address['note'] ?? ''),
                  _buildRow("lat/lng:", "${booking.address['lat']}, ${booking.address['lng']}"),
                  const SizedBox(height: 12),
                  _buildRow("ວັນທີ່ຈອງ:", booking.bookingDate.toLocal().toString().split(' ')[0]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}