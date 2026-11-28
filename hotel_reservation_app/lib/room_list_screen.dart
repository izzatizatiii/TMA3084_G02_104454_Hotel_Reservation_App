import 'package:flutter/material.dart';

class Room {
  const Room(this.name, this.description, this.pricePerNight);

  final String name;
  final String description;
  final int pricePerNight;
}

const rooms = [
  Room('Standard Room', '1 queen bed, city view', 120),
  Room('Deluxe Room', '1 king bed, balcony', 180),
  Room('Family Room', '2 queen beds, sofa', 240),
  Room('Executive Suite', 'Living area, bathtub, sea view', 350),
];

class RoomListScreen extends StatelessWidget {
  const RoomListScreen({super.key, required this.guestName});

  final String guestName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Rooms for $guestName')),
      body: ListView.builder(
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          return ListTile(
            leading: const Icon(Icons.bed),
            title: Text(room.name),
            subtitle: Text(room.description),
            trailing: Text('RM ${room.pricePerNight}'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${room.name} selected')),
              );
            },
          );
        },
      ),
    );
  }
}
