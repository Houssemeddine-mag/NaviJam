import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/region.dart';
import '../models/search_result.dart';
import '../config/app_constants.dart';

class StorageService {
  static StorageService? _instance;
  SharedPreferences? _prefs;

  StorageService._();

  static Future<StorageService> getInstance() async {
    _instance ??= StorageService._();
    _instance!._prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  Future<void> saveSelectedRegion(Region region) async {
    await _prefs!.setString(
      AppConstants.prefsKeySelectedRegion,
      json.encode(region.toJson()),
    );
  }

  Future<Region?> getSelectedRegion() async {
    final regionJson = _prefs!.getString(AppConstants.prefsKeySelectedRegion);
    if (regionJson == null) return null;

    try {
      final regionData = json.decode(regionJson);
      return Region.fromJson(regionData);
    } catch (e) {
      return null;
    }
  }

  Future<void> saveMapTheme(String theme) async {
    await _prefs!.setString(AppConstants.prefsKeyMapTheme, theme);
  }

  Future<String> getMapTheme() async {
    return _prefs!.getString(AppConstants.prefsKeyMapTheme) ?? 'Standard';
  }

  Future<void> saveRecentSearch(SearchResult result) async {
    final recentSearches = await getRecentSearches();

    recentSearches.removeWhere(
      (search) => search.displayName == result.displayName,
    );

    recentSearches.insert(0, result);

    if (recentSearches.length > AppConstants.maxRecentSearches) {
      recentSearches.removeRange(
        AppConstants.maxRecentSearches,
        recentSearches.length,
      );
    }

    final searchesJson = recentSearches.map((s) => s.toJson()).toList();
    await _prefs!.setString(
      AppConstants.prefsKeyRecentSearches,
      json.encode(searchesJson),
    );
  }

  Future<List<SearchResult>> getRecentSearches() async {
    final searchesJson = _prefs!.getString(AppConstants.prefsKeyRecentSearches);
    if (searchesJson == null) return [];

    try {
      final List<dynamic> searchesList = json.decode(searchesJson);
      return searchesList
          .map((json) => SearchResult.fromNominatim(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> clearRecentSearches() async {
    await _prefs!.remove(AppConstants.prefsKeyRecentSearches);
  }

  Future<void> setHasSeenRegionSelector(bool value) async {
    await _prefs!.setBool(AppConstants.prefsKeyHasSeenRegionSelector, value);
  }

  Future<bool> hasSeenRegionSelector() async {
    return _prefs!.getBool(AppConstants.prefsKeyHasSeenRegionSelector) ?? false;
  }

  Future<void> clearAll() async {
    await _prefs!.clear();
  }
}
