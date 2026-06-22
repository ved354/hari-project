import 'dart:async';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class SettingsProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  Map<String, dynamic> _settings = {};
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _settingsSubscription;

  // Getters
  Map<String, dynamic> get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String get shopName =>
      _settings['shopName'] ?? 'Suresh Handlooms and Weavers';
  String get phone => _settings['phone'] ?? '';
  String get address => _settings['address'] ?? '';
  String get workingHours => _settings['workingHours'] ?? '';
  String get upiId => _settings['upiId'] ?? '';
  String get whatsappNumber => _settings['whatsappNumber'] ?? '';
  String get heroBannerUrl => _settings['heroBannerUrl'] ?? '';
  String get heroTagline => _settings['heroTagline'] ?? '';
  List<dynamic> get whyChooseUs => _settings['whyChooseUs'] ?? [];
  double get latitude => (_settings['latitude'] ?? 25.3176).toDouble();
  double get longitude => (_settings['longitude'] ?? 82.9739).toDouble();
  int get lowStockThreshold => _settings['lowStockThreshold'] ?? 5;
  String get adminEmail =>
      _settings['adminEmail'] ?? 'admin@sureshhandlooms.com';
  String get instagramUrl => _settings['instagramUrl'] ?? '';

  /// Load settings once
  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      _settings = await _firestoreService.getSettings();
    } catch (e) {
      _error = 'Failed to load settings.';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Stream settings for real-time updates
  void streamSettings() {
    _settingsSubscription?.cancel();
    _settingsSubscription = _firestoreService.streamSettings().listen(
      (settings) {
        _settings = settings;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Error streaming settings.';
        notifyListeners();
      },
    );
  }

  /// Update settings (admin)
  Future<void> updateSettings(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.updateSettings(data);
      _settings.addAll(data);
    } catch (e) {
      _error = 'Failed to update settings.';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _settingsSubscription?.cancel();
    super.dispose();
  }
}
