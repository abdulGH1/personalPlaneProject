import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';
import '../models/customer.dart';

class CustomerPage extends StatefulWidget {
  const CustomerPage({Key? key}) : super(key: key);

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  final DatabaseHelper dbHelper = DatabaseHelper();
  List<Customer> customers = [];

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    final data = await dbHelper.getAllCustomers();
    setState(() {
      customers = data;
    });
  }

  Future<void> _showCustomerDialog({Customer? existing}) async {
    final firstNameController = TextEditingController(text: existing?.firstName ?? '');
    final lastNameController = TextEditingController(text: existing?.lastName ?? '');
    final addressController = TextEditingController(text: existing?.address ?? '');
    final dobController = TextEditingController(text: existing?.dateOfBirth ?? '');

    final prefs = await SharedPreferences.getInstance();
    if (existing == null && prefs.containsKey('copy_previous')) {
      final shouldCopy = await _confirmDialog('Copy last entered customer?');
      if (shouldCopy) {
        firstNameController.text = prefs.getString('first_name') ?? '';
        lastNameController.text = prefs.getString('last_name') ?? '';
        addressController.text = prefs.getString('address') ?? '';
        dobController.text = prefs.getString('dob') ?? '';
      }
    }

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? 'Add Customer' : 'Edit Customer'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: firstNameController, decoration: InputDecoration(labelText: 'First Name')),
              TextField(controller: lastNameController, decoration: InputDecoration(labelText: 'Last Name')),
              TextField(controller: addressController, decoration: InputDecoration(labelText: 'Address')),
              TextField(
                controller: dobController,
                decoration: const InputDecoration(
                  labelText: 'Date of Birth (yyyy-mm-dd)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          if (existing != null)
            TextButton(
              child: const Text("Delete"),
              onPressed: () async {
                await dbHelper.deleteCustomer(existing.id!);
                Navigator.pop(context);
                await _loadCustomers();
                _showSnack("Customer deleted");
              },
            ),
          TextButton(
            child: Text(existing == null ? "Add" : "Update"),
            onPressed: () async {
              if (firstNameController.text.isEmpty ||
                  lastNameController.text.isEmpty ||
                  addressController.text.isEmpty) {
                _showSnack("First name, last name, and address are required.");
                return;
              }

              final newCustomer = Customer(
                id: existing?.id,
                firstName: firstNameController.text,
                lastName: lastNameController.text,
                address: addressController.text,
                dateOfBirth: dobController.text, // Can be blank
              );

              if (existing == null) {
                await dbHelper.insertCustomer(newCustomer);
                await prefs.setString('copy_previous', 'true');
                await prefs.setString('first_name', newCustomer.firstName);
                await prefs.setString('last_name', newCustomer.lastName);
                await prefs.setString('address', newCustomer.address);
                await prefs.setString('dob', newCustomer.dateOfBirth);
              } else {
                await dbHelper.updateCustomer(newCustomer);
              }

              Navigator.pop(context); // Close dialog first
              await _loadCustomers(); // Then refresh list
              _showSnack(existing == null ? "Customer added" : "Customer updated");
            },
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDialog(String message) async {
    return await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Copy Previous?"),
        content: Text(message),
        actions: [
          TextButton(child: const Text("No"), onPressed: () => Navigator.pop(context, false)),
          TextButton(child: const Text("Yes"), onPressed: () => Navigator.pop(context, true)),
        ],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("How to use"),
        content: const Text("Add new customers using the + button.\nTap to edit or delete.\nDate of birth is optional (yyyy-mm-dd format)."),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Customer List"),
        actions: [
          IconButton(icon: const Icon(Icons.help_outline), onPressed: _showHelp),
        ],
      ),
      body: customers.isEmpty
          ? const Center(child: Text("No customers yet."))
          : ListView.builder(
        itemCount: customers.length,
        itemBuilder: (_, index) {
          final c = customers[index];
          return ListTile(
            title: Text('${c.firstName} ${c.lastName}'),
            subtitle: Text('${c.address}${c.dateOfBirth.isNotEmpty ? ' | DOB: ${c.dateOfBirth}' : ''}'),
            onTap: () => _showCustomerDialog(existing: c),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCustomerDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
