import 'package:flutter/cupertino.dart';

import 'booking_history_screen.dart';
import 'flight_search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.airplane),
            label: 'Flüge suchen',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.clock),
            label: 'Meine Buchungen',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        return CupertinoTabView(
          builder: (context) => index == 0
              ? const FlightSearchScreen()
              : const BookingHistoryScreen(),
        );
      },
    );
  }
}
