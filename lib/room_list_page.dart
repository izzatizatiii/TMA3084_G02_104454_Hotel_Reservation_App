import 'package:flutter/material.dart';

import 'room_type.dart';

/// Screen 2: Choose Your Room. The preferred room starts open.
class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

  final RoomPreference preferred;
  final int guests;
  final String checkIn;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final guestText = widget.guests == 1
        ? '1 guest'
        : '${widget.guests} guests';

    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Room')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Check-in ${widget.checkIn}'),
            Text(guestText),
            const SizedBox(height: 12),
            // MY CHANGE (visual): rounded card corners around the panels
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ExpansionPanelList(
                elevation: 2,
                expansionCallback: (int index, bool isExpanded) {
                  setState(() => _rooms[index].isExpanded = isExpanded);
                },
                children: [
                  for (final room in _rooms)
                    ExpansionPanel(
                      canTapOnHeader: true,
                      isExpanded: room.isExpanded,
                      headerBuilder: (context, isExpanded) => ListTile(
                        // MY CHANGE (visual): a coloured icon for each room
                        leading: CircleAvatar(
                          backgroundColor: colors.primary,
                          foregroundColor: Colors.white,
                          child: Icon(room.icon),
                        ),
                        title: Text(
                          room.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      body: ListTile(title: Text(room.description)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
