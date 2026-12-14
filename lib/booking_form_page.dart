import 'package:flutter/material.dart';

import 'pages/map_page.dart';
import 'pages/gemini_page.dart';
import 'services/firestore_service.dart';
import 'services/auth_service.dart';
import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

/// Screen 1: Book a Room.
class BookingFormPage extends StatefulWidget {
  final ReservationService? reservationService;

  const BookingFormPage({super.key, this.reservationService});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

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
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);

    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });

    if (!formIsValid || dateError != null || policyError != null) {
      return;
    }

    final guest = _nameController.text.trim();
    final checkIn = _checkIn!;

    try {
      await (widget.reservationService ?? FirestoreService()).saveReservation(
        hotelId: null,
        guestName: guest,
        phone: _phoneController.text.trim(),
        checkInDate: checkIn,
        numberOfGuests: _guests.round(),
        roomType: _room.name,
        breakfast: _breakfast,
      );

      if (!mounted) return;

      final checkInText = MaterialLocalizations.of(context)
          .formatShortDate(checkIn);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Booking saved for $guest')));

      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => RoomListPage(
            preferred: _room,
            guests: _guests.round(),
            checkIn: checkInText,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to save booking: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final errorStyle = TextStyle(color: colors.error, fontSize: 12);
    final checkIn = _checkIn;
    final dateLabel = checkIn == null
        ? 'Choose check-in date'
        : MaterialLocalizations.of(context).formatShortDate(checkIn);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Room'),
        actions: [
          // Gemini AI button
          IconButton(
            tooltip: 'Gemini AI Assistant',
            icon: const Icon(Icons.auto_awesome),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const GeminiPage()),
              );
            },
          ),

          IconButton(
            tooltip: 'Hotel Map',
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MapPage()),
              );
            },
          ),

          // Logout button
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        // MY CHANGE (visual): the form sits on a rounded card
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Guest name',
                      border: OutlineInputBorder(),
                    ),
                    validator: validateName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone number',
                      border: OutlineInputBorder(),
                    ),
                    validator: validatePhone,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month),
                    // MY CHANGE (animation 1): AnimatedSwitcher fades the
                    // date text when a date is picked
                    label: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: Text(dateLabel, key: ValueKey(dateLabel)),
                    ),
                  ),
                  if (_dateError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(_dateError!, style: errorStyle),
                    ),
                  const SizedBox(height: 16),
                  Text('Guests: ${_guests.round()}'),
                  Slider(
                    value: _guests,
                    min: 1,
                    max: 6,
                    divisions: 5,
                    label: '${_guests.round()}',
                    onChanged: (value) => setState(() => _guests = value),
                  ),
                  SegmentedButton<RoomPreference>(
                    segments: const [
                      ButtonSegment(
                        value: RoomPreference.single,
                        label: Text('Single'),
                      ),
                      ButtonSegment(
                        value: RoomPreference.double,
                        label: Text('Double'),
                      ),
                      ButtonSegment(
                        value: RoomPreference.family,
                        label: Text('Family'),
                      ),
                    ],
                    selected: {_room},
                    onSelectionChanged: (selection) =>
                        setState(() => _room = selection.first),
                  ),
                  const SizedBox(height: 8),
                  // MY CHANGE (animation 2): AnimatedContainer changes the
                  // background colour when breakfast is switched on
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: _breakfast
                          ? colors.primaryContainer
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        title: const Text('Include breakfast'),
                        value: _breakfast,
                        onChanged: (value) =>
                            setState(() => _breakfast = value),
                      ),
                    ),
                  ),
                  CheckboxListTile(
                    title: const Text('I accept the hotel policy'),
                    value: _accepted,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (bool? value) {
                      setState(() {
                        _accepted = value ?? false;
                        _policyError = null;
                      });
                    },
                  ),
                  if (_policyError != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text(_policyError!, style: errorStyle),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _submit,
                    child: const Text('Reserve'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
