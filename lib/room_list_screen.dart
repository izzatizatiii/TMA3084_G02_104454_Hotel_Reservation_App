import 'package:flutter/material.dart';

class Room {
  const Room(this.name, this.description, this.pricePerNight, this.icon);

  final String name;
  final String description;
  final int pricePerNight;
  final IconData icon;
}

// VISUAL CHANGE 3: a different icon for each room type
const rooms = [
  Room('Standard Room', '1 queen bed, city view', 120, Icons.single_bed),
  Room('Deluxe Room', '1 king bed, balcony', 180, Icons.bed),
  Room('Family Room', '2 queen beds, sofa', 240, Icons.family_restroom),
  Room('Executive Suite', 'Living area, bathtub, sea view', 350, Icons.hotel),
];

/// Screen 2: the list of rooms.
class RoomListScreen extends StatefulWidget {
  const RoomListScreen({super.key, required this.guestName});

  final String guestName;

  @override
  State<RoomListScreen> createState() => _RoomListScreenState();
}

class _RoomListScreenState extends State<RoomListScreen> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('Rooms for ${widget.guestName}')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          final isSelected = _selected == index;

          // ANIMATION 2: AnimatedContainer. The card changes colour,
          // border and margin smoothly when you tap it.
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            margin: EdgeInsets.symmetric(
              vertical: 6,
              horizontal: isSelected ? 0 : 8,
            ),
            decoration: BoxDecoration(
              color: isSelected ? colors.primaryContainer : Colors.white,
              // VISUAL CHANGE 2: card styling (rounded corners and shadow)
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? colors.primary : Colors.transparent,
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            // The transparent Material lets the ListTile show its tap effect
            // on top of the coloured card.
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                leading: CircleAvatar(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  child: Icon(room.icon),
                ),
                title: Text(
                  room.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(room.description),
                trailing: Text(
                  'RM ${room.pricePerNight}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
                onTap: () {
                  setState(() => _selected = index);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${room.name} selected')),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
