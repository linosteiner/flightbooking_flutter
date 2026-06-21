import 'dart:io';

import 'package:flutter/cupertino.dart';

import '../services/api_service.dart';
import '../utils/formatters.dart';
import 'checkout_screen.dart';
import 'login_screen.dart';

class FlightSearchScreen extends StatefulWidget {
  const FlightSearchScreen({super.key});

  @override
  State<FlightSearchScreen> createState() => _FlightSearchScreenState();
}

class _FlightSearchScreenState extends State<FlightSearchScreen> {
  final _departureCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();
  final _airlineCtrl = TextEditingController();
  final _maxPriceCtrl = TextEditingController();
  DateTime? _selectedDate;
  DateTime? _selectedTime;
  bool _onlyAvailable = false;
  List<dynamic> _flights = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchFlights();
  }

  @override
  void dispose() {
    _departureCtrl.dispose();
    _destinationCtrl.dispose();
    _airlineCtrl.dispose();
    _maxPriceCtrl.dispose();
    super.dispose();
  }

  void _fetchFlights() async {
    setState(() => _isLoading = true);
    try {
      final params = <String, String>{};
      if (_departureCtrl.text.isNotEmpty)
        params['departure'] = _departureCtrl.text;
      if (_destinationCtrl.text.isNotEmpty)
        params['destination'] = _destinationCtrl.text;
      if (_airlineCtrl.text.isNotEmpty) params['airline'] = _airlineCtrl.text;
      if (_maxPriceCtrl.text.isNotEmpty)
        params['maxPrice'] = _maxPriceCtrl.text;
      if (_selectedDate != null) {
        final d = _selectedDate!;
        params['date'] =
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      }
      var results = await apiService.searchFlights(params);
      if (_onlyAvailable) {
        results = results
            .where((f) => (f['availableTickets'] as num) > 0)
            .toList();
      }
      if (_selectedTime != null) {
        final filterMinutes = _selectedTime!.hour * 60 + _selectedTime!.minute;
        results = results.where((f) {
          final parts = ((f['departureTime'] as String?) ?? '').split(':');
          if (parts.length < 2) return true;
          final flightMinutes =
              (int.tryParse(parts[0]) ?? 0) * 60 +
              (int.tryParse(parts[1]) ?? 0);
          return flightMinutes >= filterMinutes;
        }).toList();
      }
      if (!mounted) return;
      setState(() => _flights = results);
    } on SocketException {
      if (mounted) _showConnectionError();
    } catch (e) {
      debugPrint('Fehler beim Laden der Flüge: $e');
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
              ? 'Flüge konnten nicht geladen werden.'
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

  void _clearFilters() {
    _departureCtrl.clear();
    _destinationCtrl.clear();
    _airlineCtrl.clear();
    _maxPriceCtrl.clear();
    setState(() {
      _selectedDate = null;
      _selectedTime = null;
      _onlyAvailable = false;
    });
    _fetchFlights();
  }

  void _pickDate() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 280,
        color: CupertinoColors.systemBackground.resolveFrom(ctx),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  child: const Text('Löschen'),
                  onPressed: () {
                    setState(() => _selectedDate = null);
                    Navigator.pop(ctx);
                    _fetchFlights();
                  },
                ),
                CupertinoButton(
                  child: const Text('Fertig'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _fetchFlights();
                  },
                ),
              ],
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: _selectedDate ?? DateTime.now(),
                minimumDate: DateTime(2020),
                maximumDate: DateTime(2030),
                onDateTimeChanged: (date) =>
                    setState(() => _selectedDate = date),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _pickTime() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 280,
        color: CupertinoColors.systemBackground.resolveFrom(ctx),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  child: const Text('Löschen'),
                  onPressed: () {
                    setState(() => _selectedTime = null);
                    Navigator.pop(ctx);
                    _fetchFlights();
                  },
                ),
                CupertinoButton(
                  child: const Text('Fertig'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _fetchFlights();
                  },
                ),
              ],
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                use24hFormat: true,
                initialDateTime: _selectedTime ?? DateTime(2000, 1, 1, 0, 0),
                onDateTimeChanged: (t) => setState(() => _selectedTime = t),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _logout() async {
    await apiService.logout();
    if (!mounted) return;
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushReplacement(CupertinoPageRoute(builder: (_) => const LoginScreen()));
  }

  String get _dateLabel {
    if (_selectedDate == null) return 'Beliebig';
    final d = _selectedDate!;
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  }

  String get _timeLabel {
    if (_selectedTime == null) return 'Ab Uhrzeit';
    return '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Flüge suchen'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _logout,
          child: const Text('Abmelden', style: TextStyle(fontSize: 14)),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _buildFilterSection(),
            Expanded(child: _buildFlightList()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      color: CupertinoColors.systemGrey6,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: CupertinoTextField(
                  controller: _departureCtrl,
                  placeholder: 'Von',
                  prefix: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(
                      CupertinoIcons.location_fill,
                      size: 16,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CupertinoTextField(
                  controller: _destinationCtrl,
                  placeholder: 'Nach',
                  prefix: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(
                      CupertinoIcons.location,
                      size: 16,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: CupertinoColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: CupertinoColors.systemGrey4),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          CupertinoIcons.calendar,
                          size: 16,
                          color: CupertinoColors.systemGrey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _dateLabel,
                          style: TextStyle(
                            fontSize: 14,
                            color: _selectedDate == null
                                ? CupertinoColors.placeholderText
                                : CupertinoColors.label,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: _pickTime,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: CupertinoColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: CupertinoColors.systemGrey4),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          CupertinoIcons.clock,
                          size: 16,
                          color: CupertinoColors.systemGrey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _timeLabel,
                          style: TextStyle(
                            fontSize: 14,
                            color: _selectedTime == null
                                ? CupertinoColors.placeholderText
                                : CupertinoColors.label,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: CupertinoTextField(
                  controller: _airlineCtrl,
                  placeholder: 'Fluggesellschaft',
                  prefix: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(
                      CupertinoIcons.airplane,
                      size: 16,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CupertinoTextField(
                  controller: _maxPriceCtrl,
                  placeholder: 'Max. Preis (CHF)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  prefix: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(
                      CupertinoIcons.money_dollar,
                      size: 16,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Nur verfügbar', style: TextStyle(fontSize: 13)),
              CupertinoSwitch(
                value: _onlyAvailable,
                onChanged: (v) {
                  setState(() => _onlyAvailable = v);
                  _fetchFlights();
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                onPressed: _clearFilters,
                child: const Text(
                  'Zurücksetzen',
                  style: TextStyle(fontSize: 14),
                ),
              ),
              const SizedBox(width: 4),
              CupertinoButton.filled(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                onPressed: _fetchFlights,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.search, size: 16),
                    SizedBox(width: 4),
                    Text('Suchen', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFlightList() {
    if (_isLoading) {
      return const Center(child: CupertinoActivityIndicator());
    }
    if (_flights.isEmpty) {
      return const Center(
        child: Text(
          'Keine Flüge gefunden.',
          style: TextStyle(color: CupertinoColors.systemGrey),
        ),
      );
    }
    return ListView.builder(
      itemCount: _flights.length,
      itemBuilder: (ctx, i) => _buildFlightRow(_flights[i]),
    );
  }

  Widget _buildFlightRow(Map<String, dynamic> flight) {
    final bool hasTickets = (flight['availableTickets'] as num) > 0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: hasTickets
          ? () async {
              final booked = await Navigator.of(context).push<bool>(
                CupertinoPageRoute(
                  builder: (_) => CheckoutScreen(flight: flight),
                ),
              );
              if (booked == true && mounted) {
                setState(() {
                  final idx = _flights.indexWhere(
                    (f) => f['id'] == flight['id'],
                  );
                  if (idx != -1) {
                    final updated = Map<String, dynamic>.from(
                      _flights[idx] as Map,
                    );
                    final remaining =
                        (updated['availableTickets'] as num).toInt() - 1;
                    updated['availableTickets'] = remaining;
                    _flights[idx] = updated;
                    if (_onlyAvailable && remaining <= 0) {
                      _flights.removeAt(idx);
                    }
                  }
                });
              }
            }
          : null,
      child: Container(
        decoration: const BoxDecoration(
          color: CupertinoColors.white,
          border: Border(bottom: BorderSide(color: CupertinoColors.separator)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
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
                    '${flight['airline']}  ·  ${flight['departureDate']} ${flight['departureTime']}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasTickets
                        ? '${flight['availableTickets']} Tickets verfügbar'
                        : 'Ausgebucht',
                    style: TextStyle(
                      fontSize: 12,
                      color: hasTickets
                          ? CupertinoColors.systemGreen
                          : CupertinoColors.systemRed,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatChf(flight['price']),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: CupertinoColors.systemBlue,
                  ),
                ),
                if (hasTickets)
                  const Icon(
                    CupertinoIcons.chevron_right,
                    size: 14,
                    color: CupertinoColors.systemGrey3,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
