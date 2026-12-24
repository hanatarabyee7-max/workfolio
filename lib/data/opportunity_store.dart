import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account_store.dart';
import 'payment_data.dart';
import 'business_suite.dart';

typedef JobCardData = (String, String, String, String, String, String);

class OpportunityListing {
  const OpportunityListing({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.category,
    required this.skills,
    required this.deadline,
    required this.isProject,
    required this.priceMinor,
    this.deliverables = '',
    this.requirements = '',
    this.experience = '',
    this.employmentType = '',
    this.location = '',
    this.salaryPeriod = 'Monthly',
    this.ownerKey = '',
    this.createdAt,
  });
  final String id, title, author, description, category, skills, deliverables;
  final String requirements, experience, employmentType, location, salaryPeriod;
  final DateTime deadline;
  final DateTime? createdAt;
  final String ownerKey;
  final bool isProject;
  final int priceMinor;
  String get priceLabel => isProject
      ? egp(priceMinor)
      : '${egp(priceMinor)} / ${salaryPeriod.toLowerCase()}';
  String get searchText => [
    title,
    author,
    description,
    category,
    skills,
    location,
    employmentType,
    priceLabel,
  ].join(' ').toLowerCase();
  JobCardData get card => (
    title,
    author,
    location.isEmpty ? 'Not specified' : location,
    isProject ? 'Freelance' : employmentType,
    priceLabel,
    author
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join(),
  );
  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'description': description,
    'category': category,
    'skills': skills,
    'deadline': deadline.toIso8601String(),
    'isProject': isProject,
    'priceMinor': priceMinor,
    'deliverables': deliverables,
    'requirements': requirements,
    'experience': experience,
    'employmentType': employmentType,
    'location': location,
    'salaryPeriod': salaryPeriod,
    'ownerKey': ownerKey,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
  };
  static DateTime? _dateFromId(String id) {
    final timestamp = int.tryParse(id.split('-').last);
    return timestamp == null
        ? null
        : DateTime.fromMicrosecondsSinceEpoch(timestamp);
  }

  factory OpportunityListing.fromJson(Map<String, dynamic> json) =>
      OpportunityListing(
        id: json['id'] as String,
        title: json['title'] as String,
        author: json['author'] as String,
        description: json['description'] as String,
        category: json['category'] as String,
        skills: json['skills'] as String,
        deadline: DateTime.parse(json['deadline'] as String),
        isProject: json['isProject'] as bool,
        priceMinor: json['priceMinor'] as int,
        deliverables: json['deliverables'] as String? ?? '',
        requirements: json['requirements'] as String? ?? '',
        experience: json['experience'] as String? ?? '',
        employmentType: json['employmentType'] as String? ?? '',
        location: json['location'] as String? ?? '',
        salaryPeriod: json['salaryPeriod'] as String? ?? 'Monthly',
        ownerKey: json['ownerKey'] as String? ?? '',
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            _dateFromId(json['id'] as String),
      );
}

/// Frontend-local opportunities. Real publishing must also be enforced by the future backend.
class OpportunityStore extends ChangeNotifier {
  OpportunityStore._();
  static final instance = OpportunityStore._();
  static const _key = 'workfolio_local_opportunities_v1';
  List<OpportunityListing> listings = const [];

  List<OpportunityListing> _read(SharedPreferences prefs) =>
      (prefs.getStringList(_key) ?? [])
          .map(
            (value) => OpportunityListing.fromJson(
              jsonDecode(value) as Map<String, dynamic>,
            ),
          )
          .where((listing) => listing.priceMinor > 0)
          .toList();

  String get _ownerKey {
    final account = AccountStore.instance;
    return account.accountEmail.trim().isNotEmpty
        ? account.accountEmail.trim().toLowerCase()
        : 'local:${account.accountName.trim().toLowerCase()}';
  }

  int _used(List<OpportunityListing> source) {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final account = AccountStore.instance;
    return source
        .where(
          (item) =>
              ((item.ownerKey.isNotEmpty && item.ownerKey == _ownerKey) ||
                  (item.ownerKey.isEmpty &&
                      item.author == account.accountName)) &&
              item.createdAt != null &&
              item.createdAt!.isAfter(cutoff),
        )
        .length;
  }

  int? get remainingWeeklyOffers {
    if (AccountStore.instance.accountType != 'Hirer') return null;
    return (freeRecruiterWeeklyOfferLimit - _used(listings)).clamp(
      0,
      freeRecruiterWeeklyOfferLimit,
    );
  }

  bool get canPublish =>
      AccountStore.instance.canPublishOpportunities &&
      (remainingWeeklyOffers == null || remainingWeeklyOffers! > 0);

  Future<void> initialize() async {
    listings = List.unmodifiable(_read(await SharedPreferences.getInstance()));
    notifyListeners();
  }

  Future<OpportunityListing?> publish({
    required String title,
    required String description,
    required String category,
    required String skills,
    required DateTime deadline,
    required bool isProject,
    required String price,
    String deliverables = '',
    String requirements = '',
    String experience = '',
    String employmentType = '',
    String location = '',
    String salaryPeriod = 'Monthly',
  }) async {
    final amount = parseEgpMinor(price);
    if (!AccountStore.instance.canPublishOpportunities ||
        amount == null ||
        title.trim().isEmpty ||
        description.trim().length < 10 ||
        skills.trim().isEmpty ||
        deadline.isBefore(DateUtilsLocal.today()) ||
        (isProject && deliverables.trim().isEmpty) ||
        (!isProject &&
            [
              experience,
              employmentType,
              location,
              requirements,
            ].any((value) => value.trim().isEmpty))) {
      return null;
    }
    final prefs = await SharedPreferences.getInstance();
    if (!AccountStore.instance.canPublishOpportunities) return null;
    final existing = _read(prefs);
    if (AccountStore.instance.accountType == 'Hirer' &&
        _used(existing) >= freeRecruiterWeeklyOfferLimit) {
      return null;
    }
    final savedName = prefs.getString('profile_name')?.trim();
    final listing = OpportunityListing(
      id: 'opportunity-${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      author: savedName == null || savedName.isEmpty ? 'Hirer' : savedName,
      description: description.trim(),
      category: category,
      skills: skills.trim(),
      deadline: deadline,
      isProject: isProject,
      priceMinor: amount,
      deliverables: deliverables.trim(),
      requirements: requirements.trim(),
      experience: experience.trim(),
      employmentType: employmentType.trim(),
      location: location.trim(),
      salaryPeriod: salaryPeriod,
      ownerKey: _ownerKey,
      createdAt: DateTime.now(),
    );
    final next = [listing, ...existing];
    if (!await prefs.setStringList(
      _key,
      next.map((item) => jsonEncode(item.toJson())).toList(),
    )) {
      return null;
    }
    listings = List.unmodifiable(next);
    notifyListeners();
    return listing;
  }
}

class DateUtilsLocal {
  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
}
