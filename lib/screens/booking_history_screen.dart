import 'dart:io';

import 'package:flutter/cupertino.dart';

import '../services/api_service.dart';
import '../utils/formatters.dart';
import 'login_screen.dart';

enum _SortOrder { newestFirst, oldestFirst }

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  List<dynamic> _bookings = [];
  List<dynamic> _filtered = [];
  bool _isLoading = true;
  _SortOrder _sortOrder = _SortOrder.newestFirst;
  final _airlineFilterCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  @override
  void dispose() {
    _airlineFilterCtrl.dispose();
    super.dispose();
  }

  void _fetchHistory() async {
    setState(() => _isLoading = true);
    try {
      final results = await apiService.getBookingHistory();
      if (!mounted) return;
      _bookings = results;
      _applyFilters();
    } on SocketException {
      if (mounted) _showConnectionError();
    } catch (e) {
      debugPrint('Fehler beim Laden der Buchungshistorie: $e');
      if (mounted) _showConnectionError(generic: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showConnectionError({bool generic = false}) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Keine Verbindung'),
        content: Text(
          generic
              ? 'Buchungshistorie konnte nicht geladen werden.'
              : 'Der Server ist nicht erreichbar. Bitte prüfe deine Verbindung.',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }

  void _applyFilters() {
    List<dynamic> result = List.from(_bookings);

    final airlineFilter = _airlineFilterCtrl.text.toLowerCase();
    if (airlineFilter.isNotEmpty) {
      result = result.where((b) {
        final airline = (b['flight']?['airline'] ?? '')
            .toString()
            .toLowerCase();
        return airline.contains(airlineFilter);
      }).toList();
    }

    result.sort((a, b) {
      final dtA = parseTimestamp(a['bookingTimestamp']);
      final dtB = parseTimestamp(b['bookingTimestamp']);
      return _sortOrder == _SortOrder.newestFirst
          ? dtB.compareTo(dtA)
          : dtA.compareTo(dtB);
    });

    setState(() => _filtered = result);
  }

  void _logout() async {
    await apiService.logout();
    if (!mounted) return;
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushReplacement(CupertinoPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Meine Buchungen'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _logout,
          child: const Text('Abmelden', style: TextStyle(fontSize: 14)),
        ),
      ),
      child: SafeArea(
        child: _isLoading
            ? const Center(child: CupertinoActivityIndicator())
            : Column(
                children: [
                  _buildControls(),
                  Expanded(child: _buildList()),
                ],
              ),
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      color: CupertinoColors.systemGrey6,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        children: [
          CupertinoTextField(
            controller: _airlineFilterCtrl,
            placeholder: 'Fluggesellschaft filtern',
            prefix: const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Icon(
                CupertinoIcons.search,
                size: 16,
                color: CupertinoColors.systemGrey,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            onChanged: (_) => _applyFilters(),
            clearButtonMode: OverlayVisibilityMode.editing,
          ),
          const SizedBox(height: 8),
          CupertinoSlidingSegmentedControl<_SortOrder>(
            groupValue: _sortOrder,
            children: const {
              _SortOrder.newestFirst: Text('Neueste zuerst'),
              _SortOrder.oldestFirst: Text('Älteste zuerst'),
            },
            onValueChanged: (v) {
              if (v != null) {
                _sortOrder = v;
                _applyFilters();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_filtered.isEmpty) {
      return const Center(
        child: Text(
          'Keine Buchungen vorhanden.',
          style: TextStyle(color: CupertinoColors.systemGrey),
        ),
      );
    }
    return ListView.builder(
      itemCount: _filtered.length,
      itemBuilder: (ctx, i) => _buildBookingRow(_filtered[i]),
    );
  }

  Widget _buildBookingRow(Map<String, dynamic> booking) {
    final flight = booking['flight'] as Map<String, dynamic>;
    return Container(
      decoration: const BoxDecoration(
        color: CupertinoColors.white,
        border: Border(bottom: BorderSide(color: CupertinoColors.separator)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(
            CupertinoIcons.checkmark_circle_fill,
            color: CupertinoColors.systemGreen,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${flight['departureCity']} → ${flight['destinationCity']}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Airline: ${flight['airline']}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
                Text(
                  'Gebucht: ${formatTimestamp(booking['bookingTimestamp'])}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatChf(flight['price']),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
