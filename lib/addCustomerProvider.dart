// customer_provider.dart  (replace the old file)

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:softserve/customerModel.dart';


class CustomerProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Customer> _customers = [];
  List<Customer> _filteredCustomers = [];
  bool _isLoading = true;
  String _searchQuery = '';

  List<Customer> get customers => _filteredCustomers;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  int get customerCount => _customers.length;

  CustomerProvider() {
    loadCustomers();
    // optional live listener
    listenToCustomers();
  }

  // ---------------------------------------------------- LOAD
  Future<void> loadCustomers() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snap = await _firestore
          .collection('USERS')
          .orderBy('createdAt', descending: true)
          .get();

      _customers = snap.docs
          .map((d) => Customer.fromFirestore(d.data(), d.id))
          .toList();

      _filterCustomers(_searchQuery);
    } catch (e) {
      debugPrint('load error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------- ADD
  Future<bool> addCustomer(Customer customer) async {
    try {
      await _firestore
          .collection('USERS')
          .doc(customer.id)
          .set(customer.toJson());

      _customers.insert(0, customer);
      _filterCustomers(_searchQuery);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('add error: $e');
      return false;
    }
  }

  // ---------------------------------------------------- UPDATE
  Future<bool> updateCustomer(Customer updated) async {
    try {
      await _firestore
          .collection('USERS')
          .doc(updated.id)
          .update(updated.toJson());

      final i = _customers.indexWhere((c) => c.id == updated.id);
      if (i != -1) {
        _customers[i] = updated;
        _filterCustomers(_searchQuery);
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('update error: $e');
      return false;
    }
  }

  // ---------------------------------------------------- DELETE
  Future<bool> deleteCustomer(String id) async {
    try {
      await _firestore.collection('USERS').doc(id).delete();
      _customers.removeWhere((c) => c.id == id);
      _filterCustomers(_searchQuery);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('delete error: $e');
      return false;
    }
  }

  // ---------------------------------------------------- STAFF ADD
  Future<bool> addStaff(String customerId, Staff staff) async {
    final cust = _customers.firstWhere((c) => c.id == customerId);
    final newList = List<Staff>.from(cust.staff)..add(staff);
    final updated = cust.copyWith(staff: newList);
    return await updateCustomer(updated);
  }

  // ---------------------------------------------------- STAFF UPDATE
  Future<bool> updateStaff(String customerId, Staff updatedStaff) async {
    final cust = _customers.firstWhere((c) => c.id == customerId);
    final newList = cust.staff.map((s) => s.id == updatedStaff.id ? updatedStaff : s).toList();
    final updated = cust.copyWith(staff: newList);
    return await updateCustomer(updated);
  }

  // ---------------------------------------------------- STAFF DELETE
  Future<bool> deleteStaff(String customerId, String staffId) async {
    final cust = _customers.firstWhere((c) => c.id == customerId);
    final newList = cust.staff.where((s) => s.id != staffId).toList();
    final updated = cust.copyWith(staff: newList);
    return await updateCustomer(updated);
  }

  // ---------------------------------------------------- SEARCH
  void searchCustomers(String q) {
    _searchQuery = q;
    _filterCustomers(q);
  }

  void _filterCustomers(String q) {
    if (q.isEmpty) {
      _filteredCustomers = List.from(_customers);
    } else {
      final low = q.toLowerCase();
      _filteredCustomers = _customers.where((c) {
        return c.name.toLowerCase().contains(low) ||
            c.phoneNumber.toLowerCase().contains(low) ||
            c.email.toLowerCase().contains(low);
      }).toList();
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _filteredCustomers = List.from(_customers);
    notifyListeners();
  }

  // ---------------------------------------------------- LIVE LISTENER
  void listenToCustomers() {
    _firestore
        .collection('USERS')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      _customers = snap.docs
          .map((d) => Customer.fromFirestore(d.data(), d.id))
          .toList();
      _filterCustomers(_searchQuery);
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      debugPrint('listener error: $e');
      _isLoading = false;
      notifyListeners();
    });
  }
}