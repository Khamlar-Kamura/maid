import 'package:flutter/material.dart';
import '../../models/job_notification.dart';
import '../../services/job_service.dart';
import 'job_detail_screen.dart';

class JobNotificationsScreen extends StatefulWidget {
  const JobNotificationsScreen({super.key});
  @override
  State<JobNotificationsScreen> createState() => _JobNotificationsScreenState();
}

class _JobNotificationsScreenState extends State<JobNotificationsScreen> {
  final _pad16 = const EdgeInsets.all(16);
  List<JobNotification> _pendingJobs = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPendingJobs(); // ດຶງຄັ້ງດຽວຕອນເປີດໜ້າ
  }

  Future<void> _fetchPendingJobs() async {
    if (_isLoading) return;
    setState(() { _isLoading = true; _error = null; });
    try {
      final jobs = await JobService.getPendingJobs();
      if (mounted) setState(() { _pendingJobs = jobs; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); });
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  Future<void> _handleJobResponse(String jobId, String response) async {
    final ok = await _confirm(response == 'accept'
        ? 'ຢືນຢັນການຮັບວຽກ'
        : 'ຢືນຢັນການປະຕິເສດວຽກ',
        response == 'accept'
        ? 'ທ່ານຕ້ອງການຮັບວຽກນີ້ບໍ?'
        : 'ທ່ານແນ່ໃຈບໍ່ວ່າຈະປະຕິເສດວຽກນີ້?');
    if (!ok) return;

    _loadingDialog('ກຳລັງດຳເນີນການ...');
    try {
      final success = await JobService.respondToJob(jobId, response);
      if (mounted) Navigator.of(context).pop(); // ປິດ loading
      if (success && mounted) {
        _snack(response == 'accept' ? 'ຮັບວຽກສຳເລັດ!' : 'ປະຕິເສດວຽກແລ້ວ',
            color: response == 'accept' ? Colors.green : Colors.orange);
        await _fetchPendingJobs();
        if (response == 'accept' && mounted) Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        _snack('ເກີດຂໍ້ຜິດພາດ: $e', color: Colors.red);
      }
    }
  }

  Future<bool> _confirm(String title, String content) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('ຍົກເລີກ')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
            child: const Text('ຢືນຢັນ'),
          ),
        ],
      ),
    );
    return yes ?? false;
  }

  void _loadingDialog(String msg) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(children: [
          const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 12),
          Expanded(child: Text(msg)),
        ]),
      ),
    );
  }

  void _snack(String msg, {Color color = Colors.teal}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ວຽກໃໝ່ (${_pendingJobs.length})'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _pendingJobs.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: const [
        CircularProgressIndicator(), SizedBox(height: 16), Text('ກຳລັງໂຫຼດວຽກ...')
      ]));
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: _pad16,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text('ເກີດຂໍ້ຜິດພາດ', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchPendingJobs,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              child: const Text('ລອງໃໝ່'),
            ),
          ]),
        ),
      );
    }
    if (_pendingJobs.isEmpty) {
      return ListView(children: const [
        SizedBox(height: 100),
        Center(child: Column(children: [
          Icon(Icons.work_off, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('ບໍ່ມີວຽກໃໝ່ໃນຕອນນີ້', style: TextStyle(fontSize: 18)),
          SizedBox(height: 8),
          Text('ລະບົບຈະແຈ້ງເມື່ອມີການຈອງໃໝ່'),
        ])),
      ]);
    }
    return ListView.builder(
      padding: _pad16,
      itemCount: _pendingJobs.length,
      itemBuilder: (_, i) {
        final job = _pendingJobs[i];
        return JobNotificationCard(
          job: job,
          onAccept: () => _handleJobResponse(job.id, 'accept'),
          onDecline: () => _handleJobResponse(job.id, 'decline'),
          onTap: () async {
            final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => JobDetailScreen(job: job)));
            if (result == true) {
              await _fetchPendingJobs();
              if (mounted) Navigator.of(context).pop(true);
            }
          },
        );
      },
    );
  }
}

class JobNotificationCard extends StatelessWidget {
  final JobNotification job;
  final VoidCallback onAccept, onDecline, onTap;
  const JobNotificationCard({super.key, required this.job, required this.onAccept, required this.onDecline, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final badge = <Widget>[
      if (job.isUrgent) _chip('ດ່ວນ', Colors.red),
      if (job.paymentCompleted) _chip('ຈ່າຍແລ້ວ', Colors.green),
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: job.isUrgent ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: job.isUrgent ? const BorderSide(color: Colors.red, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [...badge, const Spacer(), _priceTag(job.price)]),
            const SizedBox(height: 12),
            Text(job.customerName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(job.service, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text('${job.date} ${job.time}'),
              const Spacer(),
              Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text('${job.hours.toStringAsFixed(1)} ຊົ່ວໂມງ'),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDecline,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                  child: const Text('ປະຕິເສດ'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  child: const Text('ຮັບວຽກ'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _chip(String text, Color color) => Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      );

  Widget _priceTag(double price) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: Colors.teal.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
        child: Text('${price.toStringAsFixed(0)} ກີບ',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal)),
      );
}