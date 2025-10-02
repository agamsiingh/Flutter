import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const BTCAlarmApp());
}

class BTCAlarmApp extends StatelessWidget {
  const BTCAlarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: BTCAlarmPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class BTCAlarmPage extends StatefulWidget {
  const BTCAlarmPage({super.key});

  @override
  State<BTCAlarmPage> createState() => _BTCAlarmPageState();
}

class _BTCAlarmPageState extends State<BTCAlarmPage> {
  double _currentPrice = 0.0;
  double _targetPrice = 0.0;
  bool _alarmSet = false;
  String? _alarmFilePath;
  final TextEditingController _targetPriceController = TextEditingController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _priceCheckTimer;

  @override
  void initState() {
    super.initState();
    fetchPrice(); // fetch price once at start
  }

  @override
  void dispose() {
    _priceCheckTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> fetchPrice() async {
    try {
      final response = await http.get(Uri.parse('https://api.coindesk.com/v1/bpi/currentprice/BTC.json'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _currentPrice = double.parse(data['bpi']['USD']['rate'].replaceAll(',', ''));
        });
        checkAlarmCondition(); // check alarm each time
      } else {
        debugPrint('Failed to load price');
      }
    } catch (e) {
      debugPrint('Error fetching price: $e');
    }
  }

  void checkAlarmCondition() {
    if (_alarmSet && _targetPrice > 0 && _currentPrice <= _targetPrice && _alarmFilePath != null) {
      _playAlarm();
    }
  }

  void _playAlarm() async {
    await _audioPlayer.play(DeviceFileSource(_alarmFilePath!));
  }

  void _startMonitoring() {
    _priceCheckTimer = Timer.periodic(const Duration(seconds: 20), (_) => fetchPrice());
  }

  void _stopMonitoring() {
    _priceCheckTimer?.cancel();
  }

  void _toggleAlarm(bool value) {
    setState(() {
      _alarmSet = value;
    });
    if (_alarmSet) {
      _startMonitoring();
    } else {
      _stopMonitoring();
    }
  }

  Future<void> _pickAudioFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _alarmFilePath = result.files.single.path!;
      });
    }
  }

  void _setTargetPrice() {
    final input = _targetPriceController.text.trim();
    if (input.isNotEmpty) {
      setState(() {
        _targetPrice = double.tryParse(input) ?? 0.0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Target price set to \$_$_targetPrice")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BTC Price Alarm'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Live BTC Price: \$${_currentPrice.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _targetPriceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Enter Target Price (USD)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _setTargetPrice,
              icon: const Icon(Icons.alarm),
              label: const Text('Set Target Price'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text("Alarm ON/OFF: "),
                Switch(
                  value: _alarmSet,
                  onChanged: _toggleAlarm,
                  activeColor: Colors.green,
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _pickAudioFile,
              icon: const Icon(Icons.music_note),
              label: const Text('Pick Alarm Audio'),
            ),
            if (_alarmFilePath != null)
              Text('Selected File: ${_alarmFilePath!.split('/').last}'),
          ],
        ),
      ),
    );
  }
}
