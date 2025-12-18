import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/job_notification.dart';
import '../../services/job_service.dart';

class JobDetailScreen extends StatefulWidget {
  final JobNotification job;
  const JobDetailScreen({super.key, required this.job});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  bool _isResponding = false;
  late JobNotification _currentJob;

  static const gap8 = SizedBox(height: 8);
  static const gap12 = SizedBox(height: 12);
  static const gap16 = SizedBox(height: 16);
  static const pad16 = EdgeInsets.all(16);

  @override
  void initState() {
    super.initState();
    _currentJob = widget.job;
  }

  Future<void> _handleJobResponse(String action) async {
    if (_isResponding) return;
    setState(() => _isResponding = true);
    try {
      final ok = await JobService.respondToJob(_currentJob.id, action);
      if (ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(action == 'accept' ? 'ຮັບວຽກສຳເລັດ!' : 'ປະຕິເສດວຽກແລ້ວ'),
          backgroundColor: action == 'accept' ? Colors.green : Colors.orange,
        ));
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ເກີດຂໍ້ຜິດພາດ: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isResponding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final urgent = _currentJob.isUrgent;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ລາຍລະອຽດວຽກ'),
        backgroundColor: urgent ? Colors.red : Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          if (urgent)
            Container(
              margin: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.red[800], borderRadius: BorderRadius.circular(12)),
                  child: const Text('ດ່ວນ',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: pad16,
        child: Column(children: [
          if (urgent || _currentJob.paymentCompleted) _buildStatusBanner(),
          _section(title: 'ຂໍ້ມູນລູກຄ້າ', icon: Icons.person, children: [
            _row('ຊື່ລູກຄ້າ', _currentJob.customerName),
            if (_currentJob.customerPhone != null) _row('ເບີໂທ', _currentJob.customerPhone!),
          ]),
          gap16,
          _buildServiceCard(),
          gap16,
          _section(title: 'ເວລາເຮັດວຽກ', icon: Icons.schedule, children: [
            _row('ວັນທີ', _currentJob.date),
            _row('ເວລາ', _currentJob.time),
            _row('ຈອງເມື່ອ', _fmt(_currentJob.bookingDate)),
            if (_currentJob.paymentCompleted && _currentJob.paymentDate != null)
              _row('ຈ່າຍເງິນເມື່ອ', _fmt(_currentJob.paymentDate!)),
          ]),
          gap16,
          _section(title: 'ທີ່ຢູ່ເຮັດວຽກ', icon: Icons.location_on, children: [_buildAddressInfo(_currentJob.address)]),
          gap16,
          _section(title: 'ຂໍ້ມູນການເງິນ', icon: Icons.attach_money, children: [
            _row('ຄ່າຈ້າງ', '${_currentJob.price.toStringAsFixed(0)} ກີບ',
                valueStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
            _row(
              'ສະຖານະການຈ່າຍ',
              _currentJob.paymentCompleted ? 'ຈ່າຍແລ້ວ ✅' : 'ຍັງບໍ່ໄດ້ຈ່າຍ',
              valueStyle: TextStyle(
                color: _currentJob.paymentCompleted ? Colors.green : Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ]),
          gap16,
          _section(title: 'ຂໍ້ມູນວຽກ', icon: Icons.info, children: [
            _row('ລະຫັດວຽກ', _currentJob.jobId),
            if (_currentJob.bookingId != null) _row('ລະຫັດການຈອງ', _currentJob.bookingId!),
            _row('ສະຖານະ', _statusText(_currentJob.status)),
            _row('ຄວາມສໍາຄັນ', _currentJob.priority == 'urgent' ? 'ດ່ວນ 🔥' : 'ປົກກະຕິ'),
            _row('ໝົດອາຍຸ', _fmt(_currentJob.expiresAt)),
          ]),
          gap24,
        ]),
      ),
      bottomNavigationBar: _currentJob.status == 'pending' ? _actions() : _statusInfo(),
    );
  }

  // UI pieces
  Widget _buildStatusBanner() {
    final urgent = _currentJob.isUrgent;
    final color = urgent ? Colors.red : Colors.green;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: urgent ? Colors.red[50] : Colors.green[50], border: Border.all(color: color), borderRadius: BorderRadius.circular(8)),
      child: Row(children: [
        Icon(urgent ? Icons.priority_high : Icons.payment, color: color),
        const SizedBox(width: 8),
        Text(urgent ? 'ວຽກດ່ວນ!' : 'ລູກຄ້າຈ່າຍແລ້ວ',
            style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildServiceCard() {
    final chips = <Widget>[];
    if (_currentJob.otherRooms.isNotEmpty) {
      chips.addAll([
        Text('ຫ້ອງອື່ນໆ:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
        gap4,
        Wrap(
          spacing: 8,
          children: _currentJob.otherRooms
              .map((r) => Chip(label: Text(r, style: const TextStyle(fontSize: 12)), backgroundColor: Colors.blue[50]))
              .toList(),
        ),
      ]);
    }
    final specials = <Widget>[];
    if (_currentJob.specialServices.isNotEmpty) {
      specials.addAll([
        Text('ບໍລິການພິເສດ:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
        gap4,
        Wrap(
          spacing: 8,
          children: _currentJob.specialServices
              .map((s) => Chip(label: Text(s, style: const TextStyle(fontSize: 12)), backgroundColor: Colors.green[50]))
              .toList(),
        ),
      ]);
    }

    return _section(title: 'ລາຍລະອຽດບໍລິການ', icon: Icons.cleaning_services, children: [
      _row('ປະເພດບໍລິການ', _currentJob.service),
      if (_currentJob.residence?.isNotEmpty == true) _row('ປະເພດທີ່ພັກ', _currentJob.residence!),
      gap8,
      Row(children: [
        Expanded(child: _miniInfo('ຫ້ອງນອນ', '${_currentJob.bedrooms}', Icons.bed, Colors.blue)),
        const SizedBox(width: 8),
        Expanded(child: _miniInfo('ຫ້ອງນ້ໍາ', '${_currentJob.bathrooms}', Icons.bathroom, Colors.cyan)),
        const SizedBox(width: 8),
        Expanded(child: _miniInfo('ຊົ່ວໂມງ', _currentJob.hours.toStringAsFixed(1), Icons.timer, Colors.orange)),
      ]),
      if (chips.isNotEmpty) ...[gap12, ...chips],
      if (specials.isNotEmpty) ...[gap12, ...specials],
    ]);
  }

  Widget _section({required String title, required IconData icon, required List<Widget> children}) => Card(
        elevation: 2,
        child: Padding(
          padding: pad16,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Icon(icon, color: Colors.teal), const SizedBox(width: 8), Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
            gap12,
            ...children,
          ]),
        ),
      );

  Widget _row(String label, String value, {TextStyle? valueStyle}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 120, child: Text(label, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500))),
          Expanded(child: Text(value, style: valueStyle ?? const TextStyle(fontWeight: FontWeight.w500))),
        ]),
      );

  Widget _miniInfo(String t, String v, IconData i, Color c) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: c.withOpacity(0.3))),
        child: Column(children: [
          Icon(i, color: c, size: 20),
          const SizedBox(height: 4),
          Text(v, style: TextStyle(fontWeight: FontWeight.bold, color: c, fontSize: 16)),
          Text(t, style: TextStyle(fontSize: 12, color: Colors.grey[600]), textAlign: TextAlign.center),
        ]),
      );

  Widget _buildAddressInfo(Map<String, dynamic> a) {
    if (a.isEmpty) return const Text('ບໍ່ລະບຸທີ່ຢູ່', style: TextStyle(color: Colors.grey));
    final w = <Widget>[];
    void add(String label, dynamic v) {
      if (v != null && v.toString().isNotEmpty) w.add(_row(label, v.toString()));
    }

    add('ຊື່ຜູ້ຕິດຕໍ່', a['name']);
    add('ຊື່ສະຖານທີ່', a['placeName']);
    add('ເບີໂທຕິດຕໍ່', a['phone']);
    add('ລາຍລະອຽດ', a['details']);
    add('ໝາຍເຫດ', a['note']);

    final loc = a['location'];
    if (loc != null && loc['latitude'] != null && loc['longitude'] != null) {
      add('ພິກັດ', '${loc['latitude']}, ${loc['longitude']}');
      w.add(gap8);
      w.add(ElevatedButton.icon(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ຟີຈເຈີແຜນທີ່ກໍາລັງພັດທະນາ')),
        ),
        icon: const Icon(Icons.map, size: 16),
        label: const Text('ເປີດແຜນທີ່'),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
      ));
    }
    return Column(children: w);
  }

  // Bottom bar
  Widget _actions() => Container(
        padding: pad16,
        decoration: BoxDecoration(color: Colors.white, boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.3), spreadRadius: 1, blurRadius: 5, offset: const Offset(0, -3))
        ]),
        child: SafeArea(
          child: Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isResponding ? null : _showDeclineDialog,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red), padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _isResponding
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('ປະຕິເສດວຽກ'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _isResponding ? null : _showAcceptDialog,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _isResponding
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                    : const Text('ຮັບວຽກ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ]),
        ),
      );

  Widget _statusInfo() {
    final text = _statusText(_currentJob.status);
    final color = _statusColor(_currentJob.status);
    return Container(
      padding: pad16,
      decoration: BoxDecoration(color: color.withOpacity(0.1), border: Border(top: BorderSide(color: color))),
      child: SafeArea(
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.info, color: color),
          const SizedBox(width: 8),
          Text('ສະຖານະ: $text', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
      ),
    );
  }

  // Dialogs
  void _showAcceptDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('ຢືນຢັນການຮັບວຽກ'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ທ່ານຕ້ອງການຮັບວຽກນີ້ບໍ?'),
          gap8,
          Text('ລູກຄ້າ: ${_currentJob.customerName}'),
          Text('ວັນທີ: ${_currentJob.date} ${_currentJob.time}'),
          Text('ຄ່າຈ້າງ: ${_currentJob.price.toStringAsFixed(0)} ກີບ'),
          if (_currentJob.paymentCompleted)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(4)),
                child: const Text('✅ ລູກຄ້າຈ່າຍແລ້ວ',
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ),
            ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('ຍົກເລີກ')),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _handleJobResponse('accept');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            child: const Text('ຮັບວຽກ', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeclineDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('ຢືນຢັນການປະຕິເສດວຽກ'),
        content: const Text('ທ່ານແນ່ໃຈບໍ່ວ່າຈະປະຕິເສດວຽກນີ້?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('ຍົກເລີກ')),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _handleJobResponse('decline');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('ປະຕິເສດ', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Utils
  String _fmt(DateTime dt) => DateFormat('dd/MM/yyyy HH:mm').format(dt);

  String _statusText(String s) {
    const map = {
      'pending': 'ລໍຖ້າການຕອບຮັບ',
      'accepted': 'ຮັບວຽກແລ້ວ',
      'declined': 'ປະຕິເສດແລ້ວ',
      'expired': 'ໝົດອາຍຸ',
      'in_progress': 'ກຳລັງດຳເນີນການ',
      'completed': 'ເສັດສິ້ນ',
    };
    return map[s] ?? s;
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.green;
      case 'declined':
        return Colors.red;
      case 'expired':
        return Colors.grey;
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  // tiny gaps
   static const gap4 = SizedBox(height: 4);
  static const gap24 = SizedBox(height: 24);
}