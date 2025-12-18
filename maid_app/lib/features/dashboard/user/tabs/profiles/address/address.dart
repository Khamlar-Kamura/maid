import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../user_profiles_controller.dart';
import 'address_edit.dart';

class UserAddressesPage extends StatefulWidget {
  const UserAddressesPage({super.key});

  @override
  State<UserAddressesPage> createState() => _UserAddressesPageState();
}

class _UserAddressesPageState extends State<UserAddressesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProfilesController>().loadAddresses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ຈັດການທີ່ຢູ່'),
        backgroundColor: teal,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: teal,
        onPressed: () => _goEdit(),
        child: const Icon(Icons.add),
      ),
      body: Consumer<UserProfilesController>(
        builder: (context, ctrl, _) {
          if (ctrl.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (ctrl.error != null) {
            return _errorState(ctrl.error!);
          }

          if (ctrl.addresses.isEmpty) {
            return _emptyState(teal);
          }

          return RefreshIndicator(
            onRefresh: ctrl.loadAddresses,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ctrl.addresses.length,
              itemBuilder: (context, index) {
                final addr = ctrl.addresses[index];
                return _addressCard(addr, teal);
              },
            ),
          );
        },
      ),
    );
  }

  // =======================
  Widget _emptyState(Color teal) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          const Text('ຍັງບໍ່ມີທີ່ຢູ່'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _goEdit(),
            style: ElevatedButton.styleFrom(backgroundColor: teal),
            child: const Text('ເພີ່ມທີ່ຢູ່'),
          ),
        ],
      ),
    );
  }

  Widget _errorState(String msg) {
    return Center(
      child: Text(
        msg,
        style: const TextStyle(color: Colors.red),
      ),
    );
  }

  // =======================
  Widget _addressCard(Map<String, dynamic> addr, Color teal) {
    final label = addr['label'] ?? 'ທີ່ຢູ່';
    final addressText = [
      addr['address_text'],
      addr['village'],
      addr['district'],
      addr['city'],
    ]
        .where((e) => e != null && e.toString().isNotEmpty)
        .join(', ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on, color: teal),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _goEdit(address: addr);
                    } else if (value == 'delete') {
                      _confirmDelete(addr['address_id']);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('ແກ້ໄຂ')),
                    PopupMenuItem(value: 'delete', child: Text('ລົບ')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              addressText,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =======================
  Future<void> _goEdit({Map<String, dynamic>? address}) async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserEditAddressPage(existingAddress: address),
      ),
    );

    if (changed == true && mounted) {
      await context.read<UserProfilesController>().loadAddresses();
    }
  }

  // =======================
  void _confirmDelete(String addressId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('ຢືນຢັນ'),
        content: const Text('ຕ້ອງການລົບທີ່ຢູ່ນີ້ບໍ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ຍົກເລີກ'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok = await context
                  .read<UserProfilesController>()
                  .deleteAddress(addressId);

              if (ok && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ລົບແລ້ວ')),
                );
              }
            },
            child: const Text('ລົບ', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}