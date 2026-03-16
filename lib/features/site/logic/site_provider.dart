import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:smart_construction_worker_management_system/core/services/firestore_service.dart';
import 'package:smart_construction_worker_management_system/features/site/models/site.dart';

class SiteProvider extends ChangeNotifier {
  final _service = FirestoreService();
  final _uuid = const Uuid();
  List<Site> _sites = [];

  List<Site> get sites => _sites;

  Future<void> loadSites() async {
    _sites = await _service.getSites();
    notifyListeners();
  }

  Future<void> addSite(Site site) async {
    final newSite = site.copyWith(id: _uuid.v4());
    await _service.insertSite(newSite);
    await loadSites();
  }

  Future<void> updateSite(Site site) async {
    await _service.updateSite(site);
    await loadSites();
  }

  Future<void> deleteSite(String id) async {
    await _service.deleteSite(id);
    await loadSites();
  }

  Site? getSiteById(String id) {
    try {
      return _sites.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }
}
