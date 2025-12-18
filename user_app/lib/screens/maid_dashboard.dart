// lib/screens/dashboard/dashboard_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../services/user_preferences.dart';
// ...existing code...
import '../../models/maid_model.dart';
import '../../models/job_notification.dart';
import '../jobs/job_notifications_screen.dart';

// ============================
// Helpers/Constants
// ============================

Color maidStatusColor(MaidStatus status) {
  switch (status) {
    case MaidStatus.available:
      return Colors.green;
    case MaidStatus.working:
      return Colors.blue;
    case MaidStatus.onLeave:
      return Colors.orange;
    case MaidStatus.pendingReview:
      return Colors.amber;
    case MaidStatus.suspended:
      return Colors.red;
  }
}

IconData maidStatusIcon(MaidStatus status) {
  switch (status) {
    case MaidStatus.available:
      return Icons.check_circle;
    case MaidStatus.working:
      return Icons.work;
    case MaidStatus.onLeave:
      return Icons.pause_circle;
    case MaidStatus.pendingReview:
      return Icons.pending;
    case MaidStatus.suspended:
      return Icons.block;
  }
}

class MaidDashboardScreen extends StatefulWidget {
  const MaidDashboardScreen({super.key});

  @override
  _MaidDashboardScreenState createState() => _MaidDashboardScreenState();
}

class _MaidDashboardScreenState extends State<MaidDashboardScreen>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  MaidModel? _currentMaid;
  int _pendingJobsCount = 0;
  List<JobNotification> _lastJobs = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  Future<void> _init() async {
    await _loadMaidData();
    await _setupPushListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadMaidData() async {
    final maid = await UserPreferences.getMaidData();
    if (!mounted) return;
    setState(() => _currentMaid = maid);
  }

  // ຟັງກຊັນຮັບການແຈ້ງເຕືອນວຽກໃໝ່ຜ່ານ FCM
  Future<void> _setupPushListeners() async {
    await FirebaseMessaging.instance.requestPermission();

    // ເມື່ອແອັບຢູ່ໃນ foreground
    FirebaseMessaging.onMessage.listen((message) {
      _handleIncomingMessage(message);
    });

    // ເມື່ອເປີດແອັບຈາກການແທັບການແຈ້ງເຕືອນ (background)
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleIncomingMessage(message, openJobsOnReceive: true);
    });

    // ເມື່ອເປີດແອັບຈາກສະຖານະປິດ (terminated)
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      _handleIncomingMessage(initial, openJobsOnReceive: true);
    }
  }

  void _handleIncomingMessage(RemoteMessage message, {bool openJobsOnReceive = false}) {
    final data = message.data;

    // ກວດວ່າແມ່ນວຽກໃໝ່ບໍ?
    final isNewJob = (data['type']?.toString().toLowerCase() == 'new_job') ||
        data.containsKey('jobId') ||
        data.containsKey('id');

    if (!isNewJob) return;

    // ພະຍາຍາມສ້າງ JobNotification ຈາກ payload
    JobNotification? job;
    try {
      // ໃນໂຄງການນີ້ໂດຍປົກກະຕິຈະມີ fromJson
      job = JobNotification.fromJson(data);
    } catch (_) {
      job = null;
    }

    if (job != null) {
      // ປ້ອນເຂົ້າລາຍຊື່ ແລະ ອັບເດດ badge
      final exists = _lastJobs.any((j) => j.id == job!.id);
      if (!exists) {
        setState(() {
          _lastJobs = [job!, ..._lastJobs];
          _pendingJobsCount += 1;
        });
        _showJobNotificationPopup(job);
      }
    } else {
      // ກໍລະນີບໍ່ສາມາດພາສຂໍ້ມູນ: ແຈ້ງເຕືອນທົ່ວໄປ
      setState(() => _pendingJobsCount += 1);
      _showGenericNewJobDialog();
    }

    if (openJobsOnReceive) {
      _navigateToJobs();
    }
  }

  void _showGenericNewJobDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.teal.shade600, borderRadius: BorderRadius.circular(12)),
          child: const Row(
            children: [
              Icon(Icons.work_rounded, color: Colors.white, size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Text('🆕 ມີວຽກໃໝ່!', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        content: const Text('ລູກຄ້າໄດ້ຈອງວຽກໃໝ່'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ປິດ', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToJobs();
            },
            icon: const Icon(Icons.visibility),
            label: const Text('ເບິ່ງວຽກ'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
    _playNotificationSound();
  }

  void _showJobNotificationPopup(JobNotification job) {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: _DialogTitle(isUrgent: job.isUrgent),
        content: _JobDetail(job: job),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ປິດ', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToJobs();
            },
            icon: const Icon(Icons.visibility),
            label: const Text('ເບິ່ງວຽກ'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );

    _playNotificationSound();
  }

  void _playNotificationSound() {
    print('🔊 Playing notification sound');
  }

  void _navigateToJobs() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => JobNotificationsScreen()),
    );
    // ບໍ່ດຶງຂໍ້ມູນຊ້ຳ — ອັບເດດຈາກ push ເທົ່ານັ້ນ
    if (result == true) {
      // ໃຫ້ຫນ້າວຽກຈັດການສະຖານະຂ້າງໃນຂອງມັນເອງ
    }
  }

  Future<void> _logout() async {
    await UserPreferences.clearUserData();
    if (mounted) Navigator.of(context).pushReplacementNamed('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentMaid?.fullName ?? 'ໜ້າຄວບຄຸມ'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          // ຕັດປຸ່ມຣີເຟຣຊອອກ
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.work_outline),
                onPressed: _navigateToJobs,
              ),
              if (_pendingJobsCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: _NumberBadge(value: _pendingJobsCount),
                ),
            ],
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') _logout();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'logout',
                child: _MenuItem(icon: Icons.logout, text: 'ອອກຈາກລະບົບ', color: Colors.red),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardHomeWidget(
            maid: _currentMaid,
            pendingJobsCount: _pendingJobsCount,
            onJobTap: _navigateToJobs,
          ),
          JobsWidget(onJobTap: _navigateToJobs),
          CalendarWidget(),
          EarningsWidget(),
          ProfileWidget(maid: _currentMaid, onLogout: _logout),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'ໜ້າຫຼັກ'),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                const Icon(Icons.work),
                if (_pendingJobsCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: _NumberBadge(
                      value: _pendingJobsCount,
                      minSize: 12,
                      fontSize: 8,
                      padding: 2,
                      radius: 6,
                    ),
                  ),
              ],
            ),
            label: 'ວຽກ',
          ),
          const BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'ປະຕິທິນ'),
          const BottomNavigationBarItem(icon: Icon(Icons.attach_money), label: 'ລາຍຮັບ'),
          const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'ໂປຣໄຟລ໌'),
        ],
      ),
    );
  }
}

// ============================
// Dashboard Home
// ============================
class DashboardHomeWidget extends StatelessWidget {
  final MaidModel? maid;
  final int pendingJobsCount;
  final VoidCallback onJobTap;

  const DashboardHomeWidget({
    super.key,
    this.maid,
    this.pendingJobsCount = 0,
    required this.onJobTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HintCard(),
          if (pendingJobsCount > 0) _JobAlertCard(count: pendingJobsCount, onTap: onJobTap),
          if (maid != null) _StatusCard(maid: maid!),
          _QuickActions(onJobTap: onJobTap, hasPending: pendingJobsCount > 0),
          _StatsSection(maid: maid, pendingJobsCount: pendingJobsCount),
        ],
      ),
    );
  }
}

// ============================
// Small reusable widgets
// ============================
class _NumberBadge extends StatelessWidget {
  final int value;
  final double minSize;
  final double fontSize;
  final double padding;
  final double radius;

  const _NumberBadge({
    required this.value,
    this.minSize = 20,
    this.fontSize = 12,
    this.padding = 4,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(radius)),
      constraints: BoxConstraints(minWidth: minSize, minHeight: minSize),
      child: Text(
        '$value',
        style: TextStyle(color: Colors.white, fontSize: fontSize, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _MenuItem({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: color),
      const SizedBox(width: 8),
      Text(text),
    ]);
  }
}

class _HintCard extends StatelessWidget {
  const _HintCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        border: Border.all(color: Colors.teal.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.teal.shade700, size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'ລະບົບຈະແຈ້ງເຕືອນເມື່ອມີການຈອງໃໝ່ເທົ່ານັ້ນ',
              style: TextStyle(color: Colors.teal, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _JobAlertCard extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _JobAlertCard({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.orange,
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.notification_important, color: Colors.white, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ມີວຽກໃໝ່ $count ວຽກ',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('ແຕະເພື່ອເບິ່ງລາຍລະອຽດ',
                        style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final MaidModel maid;

  const _StatusCard({required this.maid});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: maidStatusColor(maid.status),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(maidStatusIcon(maid.status), color: Colors.white, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ສະຖານະປັດຈຸບັນ', style: TextStyle(color: Colors.white, fontSize: 14)),
                  Text(maid.status.thai, // ຖ້າ model ມີຟິວລາວ ໃຫ້ໃຊ້ຟິວນັ້ນ
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final VoidCallback onJobTap;
  final bool hasPending;

  const _QuickActions({
    required this.onJobTap,
    required this.hasPending,
  });

  @override
  Widget build(BuildContext context) {
    final buttonStyle = ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ເມນູດ່ວນ', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onJobTap,
                  icon: const Icon(Icons.notification_add),
                  label: const Text('ວຽກໃໝ່'),
                  style: buttonStyle.copyWith(
                    backgroundColor:
                        WidgetStateProperty.all(hasPending ? Colors.orange : Colors.grey),
                  ),
                ),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  final MaidModel? maid;
  final int pendingJobsCount;

  const _StatsSection({required this.maid, required this.pendingJobsCount});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ຂໍ້ມູນສະຫຼຸບ', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: _StatCard(title: 'ວຽກໃໝ່', value: '$pendingJobsCount', icon: Icons.work, color: Colors.orange)),
        const SizedBox(width: 16),
        const Expanded(child: _StatCard(title: 'ອາທິດນີ້', value: '₿2,450', icon: Icons.attach_money, color: Colors.green)),
      ]),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(
            child: _StatCard(
                title: 'ຄະແນນເຉລີ່ຍ',
                value: maid?.averageRating.toStringAsFixed(1) ?? '0.0',
                icon: Icons.star,
                color: Colors.orange)),
        const SizedBox(width: 16),
        Expanded(
            child: _StatCard(
                title: 'ວຽກສຳເລັດ',
                value: maid?.reviewCount.toString() ?? '0',
                icon: Icons.check_circle,
                color: Colors.purple)),
      ]),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold, color: color)),
          Text(title, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

// ============================
// Detail widgets used in dialog
// ============================
class _DialogTitle extends StatelessWidget {
  final bool isUrgent;
  const _DialogTitle({required this.isUrgent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUrgent ? Colors.red.shade600 : Colors.teal.shade600,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Icon(isUrgent ? Icons.priority_high : Icons.work_rounded, color: Colors.white, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            isUrgent ? '🚨 ວຽກດ່ວນໃໝ່!' : '🆕 ມີວຽກໃໝ່!',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ]),
    );
  }
}

class _JobDetail extends StatelessWidget {
  final JobNotification job;
  const _JobDetail({required this.job});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        _infoRow('ລູກຄ້າ', job.customerName, Icons.person),
        const SizedBox(height: 8),
        _infoRow('ບໍລິການ', job.service, Icons.cleaning_services),
        const SizedBox(height: 8),
        _infoRow('ວັນທີ', '${job.date} ${job.time}', Icons.calendar_today),
        const SizedBox(height: 8),
        _infoRow('ລາຄາ', '${job.price.toStringAsFixed(0)} ກີບ', Icons.attach_money),
        if (job.paymentCompleted) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              border: Border.all(color: Colors.green),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(children: [
              Icon(Icons.payment, color: Colors.green, size: 20),
              SizedBox(width: 8),
              Text('✅ ລູກຄ້າຈ່າຍແລ້ວ',
                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ]),
          ),
        ],
        if (job.isUrgent) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(children: [
              Icon(Icons.access_time, color: Colors.red, size: 20),
              SizedBox(width: 8),
              Text('⚡ ວຽກດ່ວນ - ຕ້ອງການແມ່ບ້ານທັນທີ',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _infoRow(String title, String value, IconData icon) {
    return Row(children: [
      Icon(icon, size: 20, color: Colors.grey[600]),
      const SizedBox(width: 8),
      Text('$title: ',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF616161))),
      Expanded(child: Text(value, style: const TextStyle(color: Colors.black87))),
    ]);
  }
}

// ============================
// Other tabs
// ============================
class JobsWidget extends StatelessWidget {
  final VoidCallback onJobTap;
  const JobsWidget({super.key, required this.onJobTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(children: [
        Text('ວຽກຂອງຂ້ອຍ', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: onJobTap,
          icon: const Icon(Icons.notification_add),
          label: const Text('ເບິ່ງວຽກໃໝ່'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          ),
        ),
        const SizedBox(height: 24),
        const Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.work_outline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('ຍັງບໍ່ມີວຽກໃນຕອນນີ້', style: TextStyle(fontSize: 18, color: Colors.grey)),
                SizedBox(height: 8),
                Text('ກົດປຸ່ມ "ເບິ່ງວຽກໃໝ່" ເພື່ອເບິ່ງວຽກທີ່ລໍຖ້າການຕອບຮັບ',
                    style: TextStyle(color: Colors.grey), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

class CalendarWidget extends StatelessWidget {
  const CalendarWidget({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('ປະຕິທິນ - ກຳລັງພັດທະນາ', style: TextStyle(fontSize: 18, color: Colors.grey)));
}

class EarningsWidget extends StatelessWidget {
  const EarningsWidget({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('ລາຍຮັບ - ກຳລັງພັດທະນາ', style: TextStyle(fontSize: 18, color: Colors.grey)));
}

class ProfileWidget extends StatelessWidget {
  final MaidModel? maid;
  final VoidCallback? onLogout;

  const ProfileWidget({super.key, this.maid, this.onLogout});

  @override
  Widget build(BuildContext context) {
    if (maid == null) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: maid!.profileImage != null && maid!.profileImage!.isNotEmpty
                    ? NetworkImage(_fullImageUrl(maid!.profileImage!))
                    : null,
                backgroundColor: Colors.grey[200],
                child: maid!.profileImage == null || maid!.profileImage!.isEmpty
                    ? Icon(Icons.person, size: 50, color: Colors.grey[600])
                    : null,
              ),
              const SizedBox(height: 16),
              Text(maid!.fullName, style: Theme.of(context).textTheme.headlineSmall),
              Text('ລະຫັດ: ${maid!.maidId}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration:
                    BoxDecoration(color: maidStatusColor(maid!.status), borderRadius: BorderRadius.circular(20)),
                child: Text(maid!.status.thai, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        _infoTile('ເບີໂທ', maid!.phoneNumber, Icons.phone),
        if (maid!.email != null) _infoTile('ອີເມວ', maid!.email!, Icons.email),
        if (maid!.address != null) _infoTile('ທີ່ຢູ່', maid!.address!, Icons.location_on),
        _infoTile('ປະສົບການ', '${maid!.experienceYears} ປີ', Icons.work_history),
        if (maid!.skills.isNotEmpty) _infoTile('ທັກສະ', maid!.skills.join(', '), Icons.star),
        _infoTile('ເງິນເດືອນທີ່ຄາດຫວັງ', '₿${maid!.expectedSalary.toStringAsFixed(0)}', Icons.attach_money),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout),
          label: const Text('ອອກຈາກລະບົບ'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ]),
    );
  }

  Widget _infoTile(String title, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(value)),
    );
  }

  String _fullImageUrl(String imagePath) {
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) return imagePath;
    const String baseUrl = 'http://172.20.10.2:5001';
    return imagePath.startsWith('/') ? '$baseUrl$imagePath' : '$baseUrl/$imagePath';
  }
}