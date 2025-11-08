// customer_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:softserve/addCustomerProvider.dart';
import 'package:softserve/addCustomerScreen.dart';
import 'package:softserve/customerModel.dart';

class CustomerDetailScreen extends StatefulWidget {
  final Customer customer;
  const CustomerDetailScreen({super.key, required this.customer});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  late Customer _cust;

  @override
  void initState() {
    super.initState();
    _cust = widget.customer;
  }

  void _refresh(Customer updated) {
    setState(() => _cust = updated);
  }

  @override
  Widget build(BuildContext context) {
    final avatarColor = _getAvatarColor(_cust.name);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(centerTitle: true,scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        foregroundColor: Colors.grey[900],
        title: Text(
          _cust.name,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
            ),
            child: IconButton(
              icon: Icon(Icons.edit_outlined, color: Colors.grey[800]),
              onPressed: () async {
                final edited = await Navigator.push<Customer>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddCustomerScreen(customer: _cust),
                  ),
                );
                if (edited != null) _refresh(edited);
              },
            ),
          ),
        ],
      ),
      body: TweenAnimationBuilder(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        tween: Tween<double>(begin: 0, end: 1),
        builder: (context, double value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 30 * (1 - value)),
              child: child,
            ),
          );
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          children: [
            // Avatar + Name
            Center(
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: avatarColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: avatarColor.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    _cust.name.isNotEmpty ? _cust.name[0].toUpperCase() : 'C',
                    style: TextStyle(
                      color: avatarColor,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Personal Info
            _SectionCard(
              title: 'Personal Info',
              children: [
                _InfoRow(icon: Icons.person, label: 'Name', value: _cust.name, canCopy: true),
                _InfoRow(icon: Icons.phone_rounded, label: 'Phone', value: _cust.phoneNumber, canCopy: true),
                _InfoRow(icon: Icons.email_rounded, label: 'Email', value: _cust.email, canCopy: true),
                _InfoRow(icon: Icons.lock_outline_rounded, label: 'Password', value: '••••••••', canCopy: false),
                _InfoRow(icon: Icons.calendar_today_rounded, label: 'Created', value: _formatDate(_cust.createdAt), canCopy: false),
                _InfoRow(icon: Icons.fingerprint_rounded, label: 'ID', value: _cust.id, canCopy: true),
              ],
            ),

            const SizedBox(height: 16),

            // Company Info
            _SectionCard(
              title: 'Company Info',
              children: [
                _InfoRow(icon: Icons.business_rounded, label: 'Name', value: _cust.companyName, canCopy: true),
                _InfoRow(icon: Icons.phone_rounded, label: 'Phone', value: _cust.companyPhone, canCopy: true),
                _InfoRow(icon: Icons.email_rounded, label: 'Email', value: _cust.companyEmail, canCopy: true),
                _InfoRow(icon: Icons.location_on_rounded, label: 'Address', value: _cust.companyAddress, canCopy: true),
              ],
            ),

            const SizedBox(height: 16),

            // Staff Section
            _StaffSection(customer: _cust, onRefresh: _refresh),
          ],
        ),
      ),
    );
  }

  Color _getAvatarColor(String name) {
    final colors = [
      const Color(0xFF2196F3),
      const Color(0xFF9C27B0),
      const Color(0xFFFF9800),
      const Color(0xFF4CAF50),
      const Color(0xFFF44336),
      const Color(0xFF00BCD4),
      const Color(0xFF673AB7),
      const Color(0xFFFF5722),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }

  String _formatDate(DateTime d) =>
      '${d.day}/${d.month}/${d.year} ${d.hour}:${d.minute.toString().padLeft(2, '0')}';
}

// ---------------------------------------------------------------------
// Reusable Section Card
class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.grey[900],
                letterSpacing: -0.3,
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E5E5)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Info Row with Copy
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool canCopy;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.canCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(fontSize: 15, color: Colors.grey[900], fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (canCopy)
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300, width: 1),
              ),
              child: IconButton(
                icon: Icon(Icons.copy_rounded, size: 16, color: Colors.grey[700]),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Copied to clipboard'),
                      backgroundColor: Colors.grey[900],
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.all(16),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Staff Section with Add/Edit/Delete
class _StaffSection extends StatelessWidget {
  final Customer customer;
  final Function(Customer) onRefresh;

  const _StaffSection({required this.customer, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final staffCount = customer.staff.length;

    return _SectionCard(
      title: 'Staff ($staffCount)',
      children: [
        if (staffCount == 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No staff added yet',
              style: TextStyle(color: Colors.grey[500], fontStyle: FontStyle.italic),
            ),
          )
        else
          ...customer.staff.map((s) => _StaffCard(staff: s, customerId: customer.id, onRefresh: onRefresh)),
        const SizedBox(height: 8),
        _AddStaffButton(customerId: customer.id, onRefresh: onRefresh),
      ],
    );
  }
}

class _StaffCard extends StatelessWidget {
  final Staff staff;
  final String customerId;
  final Function(Customer) onRefresh;

  const _StaffCard({required this.staff, required this.customerId, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.grey.shade200,
            child: Icon(Icons.person_outline_rounded, size: 16, color: Colors.grey[700]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(staff.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                Text(staff.email, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                Text(staff.phone, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, size: 18, color: Colors.grey[700]),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            onSelected: (v) {
              if (v == 'edit') _showStaffDialog(context, staff: staff);
              if (v == 'delete') _deleteStaff(context, staff.id);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(fontWeight: FontWeight.w600))),
              const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600))),
            ],
          ),
        ],
      ),
    );
  }

  void _showStaffDialog(BuildContext context, {Staff? staff}) {
    final isEdit = staff != null;
    final nameCtrl = TextEditingController(text: staff?.name ?? '');
    final passwordCtrl = TextEditingController(text: staff?.password??'');
    final phoneCtrl = TextEditingController(text: staff?.phone ?? '');
    final emailCtrl = TextEditingController(text:staff?.email ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isEdit ? 'Edit Staff' : 'Add Staff', style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
             const SizedBox(height: 12),
            TextField(
              controller: passwordCtrl,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
           
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final phone = phoneCtrl.text.trim();
              final email = emailCtrl.text.trim();
              final password=passwordCtrl.text.trim();

              if (name.isEmpty || phone.isEmpty) return;

              final newStaff = Staff(
                id: isEdit ? staff!.id : DateTime.now().millisecondsSinceEpoch.toString(),
                name: name,
                password: password,
                phone: phone,
                email:email,

              );

              final provider = context.read<CustomerProvider>();
              final success = isEdit
                  ? await provider.updateStaff(customerId, newStaff)
                  : await provider.addStaff(customerId, newStaff);

              if (success && context.mounted) {
                final updated = provider.customers.firstWhere((c) => c.id == customerId);
                onRefresh(updated);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[900], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text(isEdit ? 'Update' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _deleteStaff(BuildContext context, String staffId) async {
    final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Delete Staff?', style: TextStyle(fontWeight: FontWeight.w800)),
            content: const Text('This action cannot be undone.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirm) return;

    final provider = context.read<CustomerProvider>();
    final ok = await provider.deleteStaff(customerId, staffId);
    if (ok && context.mounted) {
      final updated = provider.customers.firstWhere((c) => c.id == customerId);
      onRefresh(updated);
    }
  }
}

class _AddStaffButton extends StatelessWidget {
  final String customerId;
  final Function(Customer) onRefresh;

  const _AddStaffButton({required this.customerId, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _StaffCard(staff: Staff(id: '', name: '',password: '', phone: '',email:''), customerId: customerId, onRefresh: onRefresh)
            ._showStaffDialog(context),
        icon: const Icon(Icons.add_rounded, size: 18),
        label: const Text('Add Staff Member', style: TextStyle(fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.grey.shade300, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}