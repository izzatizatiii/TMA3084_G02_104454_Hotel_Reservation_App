import 'package:flutter/material.dart';

import 'room_list_screen.dart';
import 'validators.dart';

/// Screen 1: the booking form.
/// Four fields are checked: name, phone, check-in date, policy checkbox.
class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  bool _agreed = false;
  bool _submitted = false; // show date/checkbox errors only after Continue

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _checkIn = picked);
  }

  void _continue() {
    setState(() => _submitted = true);
    final textFieldsOk = _formKey.currentState!.validate();
    final dateOk = validateCheckIn(_checkIn) == null;
    final agreeOk = validateAgreement(_agreed) == null;
    if (textFieldsOk && dateOk && agreeOk) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              RoomListScreen(guestName: _nameController.text.trim()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateError = _submitted ? validateCheckIn(_checkIn) : null;
    final agreeError = _submitted ? validateAgreement(_agreed) : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Book a Room')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: validatePhone,
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                // ANIMATION 1: AnimatedSwitcher. The date text fades
                // from "Choose check-in date" to the picked date.
                title: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: Text(
                    _checkIn == null
                        ? 'Choose check-in date'
                        : 'Check-in: ${_checkIn!.day}/${_checkIn!.month}/${_checkIn!.year}',
                    key: ValueKey(_checkIn),
                  ),
                ),
                subtitle: dateError == null
                    ? null
                    : Text(
                        dateError,
                        style: const TextStyle(color: Colors.red),
                      ),
                onTap: _pickDate,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('I accept the hotel policy'),
                subtitle: agreeError == null
                    ? null
                    : Text(
                        agreeError,
                        style: const TextStyle(color: Colors.red),
                      ),
                value: _agreed,
                onChanged: (v) => setState(() => _agreed = v ?? false),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _continue, child: const Text('Continue')),
            ],
          ),
        ),
      ),
    );
  }
}
