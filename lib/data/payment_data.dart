import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'business_suite.dart';

enum PaymentPurpose { project, subscription, sponsored }

const annualSubscriptionMinor = businessSuiteAnnualMinor;

int? parseEgpMinor(String input) {
  final clean = input.trim();
  if (!RegExp(r'^\d{1,9}(?:\.\d{1,2})?$').hasMatch(clean)) return null;
  final parts = clean.split('.');
  final minor =
      int.parse(parts.first) * 100 +
      (parts.length == 2 ? int.parse(parts.last.padRight(2, '0')) : 0);
  return minor > 0 ? minor : null;
}

String egp(int minor) {
  final digits = (minor ~/ 100).toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return 'EGP $grouped.${(minor % 100).toString().padLeft(2, '0')}';
}

int projectCommissionMinor(int agreedMinor) => (agreedMinor * 6 + 50) ~/ 100;
int projectNetMinor(int agreedMinor) =>
    agreedMinor - projectCommissionMinor(agreedMinor);

double get configuredEgpPerUsd {
  final rate = double.tryParse(
    const String.fromEnvironment(
      'WORKFOLIO_EGP_PER_USD',
      defaultValue: '54.054',
    ),
  );
  return rate != null && rate.isFinite && rate > 0 ? rate : 54.054;
}

int? get sponsoredPriceMinor => parseEgpMinor(
  const String.fromEnvironment('WORKFOLIO_SPONSORED_PRICE_EGP'),
);

class PaymentQuote {
  const PaymentQuote({
    required this.purpose,
    required this.title,
    required this.recipient,
    required this.amountMinor,
  });
  final PaymentPurpose purpose;
  final String title, recipient;
  final int? amountMinor;
  int? get commissionMinor =>
      purpose == PaymentPurpose.project && amountMinor != null
      ? projectCommissionMinor(amountMinor!)
      : null;
  int? get netMinor => purpose == PaymentPurpose.project && amountMinor != null
      ? projectNetMinor(amountMinor!)
      : null;
}

class OfferDraft {
  const OfferDraft({
    required this.id,
    required this.recipient,
    required this.title,
    required this.description,
    required this.deliverables,
    required this.terms,
    required this.deadline,
    required this.agreedMinor,
  });
  final String id, recipient, title, description, deliverables, terms;
  final DateTime deadline;
  final int agreedMinor;
  PaymentQuote get quote => PaymentQuote(
    purpose: PaymentPurpose.project,
    title: title,
    recipient: recipient,
    amountMinor: agreedMinor,
  );
  Map<String, Object> toJson() => {
    'id': id,
    'recipient': recipient,
    'title': title,
    'description': description,
    'deliverables': deliverables,
    'terms': terms,
    'deadline': deadline.toIso8601String(),
    'agreedMinor': agreedMinor,
  };
  factory OfferDraft.fromJson(Map<String, dynamic> json) => OfferDraft(
    id: json['id'] as String,
    recipient: json['recipient'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    deliverables: json['deliverables'] as String,
    terms: json['terms'] as String,
    deadline: DateTime.parse(json['deadline'] as String),
    agreedMinor: json['agreedMinor'] as int,
  );
}

/// Local drafts are not accepted offers, invoices, or payment records.
class PaymentDraftStore extends ChangeNotifier {
  PaymentDraftStore._();
  static final instance = PaymentDraftStore._();
  List<OfferDraft> drafts = const [];
  String _key(SharedPreferences prefs) =>
      'workfolio_offer_drafts_${prefs.getString('profile_email')?.toLowerCase() ?? 'local-preview'}';
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    drafts = (prefs.getStringList(_key(prefs)) ?? [])
        .map(
          (item) =>
              OfferDraft.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
    notifyListeners();
  }

  Future<void> save(OfferDraft draft) async {
    final prefs = await SharedPreferences.getInstance();
    final previous = (prefs.getStringList(_key(prefs)) ?? [])
        .map(
          (item) =>
              OfferDraft.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
    final next = [draft, ...previous.where((item) => item.id != draft.id)];
    if (!await prefs.setStringList(
      _key(prefs),
      next.map((item) => jsonEncode(item.toJson())).toList(),
    )) {
      throw StateError('Unable to save offer draft');
    }
    drafts = List.unmodifiable(next);
    notifyListeners();
  }
}
