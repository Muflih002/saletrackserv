// add_customer_screen.dart  (replace the old file)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:softserve/addCustomerProvider.dart';
import 'package:softserve/customerModel.dart';

class AddCustomerScreen extends StatefulWidget {
  final Customer? customer;
  const AddCustomerScreen({super.key, this.customer});

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // personal
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();

  // company
  final _compNameCtrl = TextEditingController();
  final _compPhoneCtrl = TextEditingController();
  final _compEmailCtrl = TextEditingController();
  final _compAddrCtrl = TextEditingController();

  bool _obscurePwd = true;
  bool _isEditing = false;
  bool _saving = false;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();

    if (widget.customer != null) {
      _isEditing = true;
      final c = widget.customer!;
      _nameCtrl.text = c.name;
      _phoneCtrl.text = c.phoneNumber;
      _emailCtrl.text = c.email;
      _pwdCtrl.text = c.password;

      _compNameCtrl.text = c.companyName;
      _compPhoneCtrl.text = c.companyPhone;
      _compEmailCtrl.text = c.companyEmail;
      _compAddrCtrl.text = c.companyAddress;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _pwdCtrl.dispose();
    _compNameCtrl.dispose();
    _compPhoneCtrl.dispose();
    _compEmailCtrl.dispose();
    _compAddrCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),extendBody: true,
      appBar: AppBar(centerTitle: true,scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        foregroundColor: Colors.grey[900],
        title: Text(
          _isEditing ? 'Edit Customer' : 'Add Customer',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          // optional close button when editing
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.pop(context),
            ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                // ---------- PERSONAL ----------
                _SectionCard(
                  title: 'Personal Info',
                  children: [
                    _FormField(ctrl: _nameCtrl, label: 'Customer Name', icon: Icons.person),
                    const SizedBox(height: 12),
                    _FormField(
                        ctrl: _phoneCtrl,
                        label: 'Phone Number',
                        icon: Icons.phone_rounded,
                        keyboard: TextInputType.phone),
                    const SizedBox(height: 12),
                    _FormField(
                        ctrl: _emailCtrl,
                        label: 'Email',
                        icon: Icons.email_rounded,
                        keyboard: TextInputType.emailAddress),
                    const SizedBox(height: 12),
                    _PasswordField(ctrl: _pwdCtrl, obscure: _obscurePwd, onToggle: () => setState(() => _obscurePwd = !_obscurePwd)),
                  ],
                ),

                const SizedBox(height: 20),

                // ---------- COMPANY ----------
                _SectionCard(
                  title: 'Company Info',
                  children: [
                    _FormField(ctrl: _compNameCtrl, label: 'Company Name', icon: Icons.business_rounded),
                    const SizedBox(height: 12),
                    _FormField(ctrl: _compPhoneCtrl, label: 'Company Phone', icon: Icons.phone_rounded),
                    const SizedBox(height: 12),
                    _FormField(ctrl: _compEmailCtrl, label: 'Company Email', icon: Icons.email_rounded),
                    const SizedBox(height: 12),
                    _FormField(
                        ctrl: _compAddrCtrl,
                        label: 'Company Address',
                        icon: Icons.location_on_rounded,
                        maxLines: 3),
                  ],
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saving ? null : _save,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 6,
        icon: _saving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : Icon(_isEditing ? Icons.update_rounded : Icons.save_rounded),
        label: Text(
          _saving
              ? 'Saving...'
              : _isEditing
                  ? 'Update'
                  : 'Save',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
    );
  }

  // ----------------------------------------------------- SAVE
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final newCust = Customer(
      id: _isEditing
          ? widget.customer!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      phoneNumber: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _pwdCtrl.text,
      companyName: _compNameCtrl.text.trim(),
      companyPhone: _compPhoneCtrl.text.trim(),
      companyEmail: _compEmailCtrl.text.trim(),
      companyAddress: _compAddrCtrl.text.trim(),
      staff: _isEditing ? widget.customer!.staff : <Staff>[],
      createdAt: _isEditing ? widget.customer!.createdAt : DateTime.now(),
    );

    final success = _isEditing
        ? await context.read<CustomerProvider>().updateCustomer(newCust)
        : await context.read<CustomerProvider>().addCustomer(newCust);

    setState(() => _saving = false);

    if (success) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Customer updated' : 'Customer added',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          backgroundColor: Colors.grey[900],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Save failed'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }
}

// ---------------------------------------------------------------------
// Reusable widgets (same look as Home / Detail)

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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final TextInputType? keyboard;
  final int maxLines;

  const _FormField({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.keyboard,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      maxLines: maxLines,
      textCapitalization:
          maxLines > 1 ? TextCapitalization.sentences : TextCapitalization.words,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: Colors.grey[600]),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.orange, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: (v) => (v?.trim().isEmpty ?? true) ? 'Required' : null,
    );
  }
}

class _PasswordField extends StatelessWidget {
  final TextEditingController ctrl;
  final bool obscure;
  final VoidCallback onToggle;

  const _PasswordField(
      {required this.ctrl, required this.obscure, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: const Icon(Icons.lock_outline_rounded,
            size: 20, color: Colors.grey),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.orange, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey[600]),
          onPressed: onToggle,
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Required';
        if (v.length < 6) return 'Min 6 characters';
        return null;
      },
    );
  }
}