import 'package:flutter/material.dart';
import '../models/support.dart';
import '../services/api_service.dart';

class SupportProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<SupportTicket> _tickets = [];
  bool _isLoading = false;

  List<SupportTicket> get tickets => _tickets;
  bool get isLoading => _isLoading;

  Future<void> fetchTickets() async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _apiService.getSupportTickets();
      _tickets = data;
    } catch (e) {
      debugPrint('Support Fetch Error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createTicket(String title, String description, String category, String priority) async {
    final success = await _apiService.createSupportTicket({
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
    });
    if (success) await fetchTickets();
    return success;
  }
}
