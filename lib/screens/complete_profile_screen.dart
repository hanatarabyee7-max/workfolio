import '../widgets/form_design.dart';
import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:flutter/material.dart';
import '../navigation/history_routes.dart';
import 'package:file_picker/file_picker.dart';

import 'company_terms_screen.dart';
import 'individual_terms_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/account_store.dart';
import '../data/profile_options.dart';
import '../widgets/profile_choice.dart';
import '../widgets/common.dart';
import '../widgets/photo_picker.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({
    super.key,
    required this.fullName,
    required this.email,
    this.initialType,
    this.pickCompanyDocuments,
    this.onRegistrationComplete,
  });
  final String fullName, email;
  final String? initialType;
  final Future<List<String>> Function()? pickCompanyDocuments;
  /// Optional only for the initial signup flow. Company reapplications and
  /// standalone profile forms still return their normal typed result.
  final Future<bool> Function(BuildContext registrationContext)?
      onRegistrationComplete;
  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{
    for (final name in [
      'Phone number',
      'Professional title',
      'Bio / About me',
      'Experience',
      'Legal company name',
      'Company registration number',
      'Official business email',
      'Company industry',
      'About the company',
      'Company website',
    ])
      name: TextEditingController(),
  };
  late String? _type = widget.initialType;
  final Map<String, List<String>> _companyDocuments = {
    'Commercial registration': [],
    'Tax registration / supporting legal documentation': [],
  };
  bool get _hasCompanyDocuments =>
      _companyDocuments.values.every((docs) => docs.isNotEmpty);

  @override
  void initState() {
    super.initState();
    if (widget.initialType == 'Company') _restoreCompany();
  }

  Future<void> _restoreCompany() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _fields['Legal company name']!.text =
          prefs.getString('company_name') ?? '';
      _fields['Company registration number']!.text =
          prefs.getString('company_registration') ?? '';
      _fields['Official business email']!.text =
          prefs.getString('profile_business_email') ?? widget.email;
      _fields['Company industry']!.text =
          prefs.getString('company_industry') ?? '';
      _fields['About the company']!.text = prefs.getString('profile_bio') ?? '';
      _fields['Company website']!.text =
          prefs.getString('company_website') ?? '';
      final savedCountry = prefs.getString('profile_phone_country');
      if (savedCountry != null && phoneCountries.contains(savedCountry)) {
        _country = savedCountry;
      }
      final savedPhone = prefs.getString('profile_phone') ?? '';
      final prefix = callingCode(_country);
      _fields['Phone number']!.text = savedPhone.startsWith(prefix)
          ? savedPhone.substring(prefix.length)
          : savedPhone;
      final location = prefs.getString('profile_location');
      if (egyptGovernorates.contains(location)) _governorate = location;
      _photo = AccountStore.instance.profilePhotoBytes;
    });
  }

  Future<void> _chooseCompanyDocuments(String category) async {
    try {
      final files = widget.pickCompanyDocuments != null
          ? await widget.pickCompanyDocuments!()
          : (await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
                  allowMultiple: true,
                  withData: false,
                ))?.files.map((file) => file.name).toList() ??
                [];
      if (mounted && files.isNotEmpty) {
        setState(() => _companyDocuments[category] = files);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: AppText('Could not open document picker.')),
        );
      }
    }
  }

  String _country = phoneCountries.first;
  String? _governorate, _university, _major;
  Set<String> _skills = {};
  final List<_ProfessionalLink> _links = [_ProfessionalLink()];

  Uint8List? _photo;
  bool _saving = false;
  bool _profileSaved = false;
  bool _entryFailed = false;
  String _value(String name) => _fields[name]!.text.trim();

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    for (final link in _links) {
      link.dispose();
    }
    super.dispose();
  }

  final _documentsKey = GlobalKey();

  void _reveal(BuildContext target, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: AppText(message), duration: const Duration(seconds: 3)),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        alignment: .25,
        duration: const Duration(milliseconds: 180),
      );
    });
  }

  bool get _isCurrent => mounted && ModalRoute.of(context)?.isCurrent == true;

  Future<void> _finishRegistration() async {
    if (!_isCurrent) return;
    final complete = widget.onRegistrationComplete;
    if (complete == null) {
      Navigator.pop(context, true);
      return;
    }

    // Every profile/terms write has completed. Keep this screen on top while
    // the shell prepares the account. Never pop back to the login form first.
    if (!_profileSaved) setState(() => _profileSaved = true);
    bool entered = false;
    try {
      if (AccountStore.instance.accountEmail.trim().toLowerCase() ==
          widget.email.trim().toLowerCase()) {
        entered = await complete(context);
      }
    } catch (_) {
      // The saved profile can be used to retry the shell handoff without
      // creating the account again or accepting the terms a second time.
    }
    if (!_isCurrent) return;
    if (entered) {
      // The app's history reset usually removes this route already. A normal
      // Navigator (e.g. an isolated screen) still needs its successful pop.
      Navigator.pop(context, true);
    } else {
      setState(() => _entryFailed = true);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_profileSaved) {
      setState(() => _saving = true);
      try {
        await _finishRegistration();
      } finally {
        if (_isCurrent) setState(() => _saving = false);
      }
      return;
    }
    FocusScope.of(context).unfocus();
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      final first = invalid.reduce((a, b) {
        double y(FormFieldState<Object?> field) =>
            (field.context.findRenderObject() as RenderBox)
                .localToGlobal(Offset.zero)
                .dy;
        return y(a) <= y(b) ? a : b;
      });
      _reveal(
        first.context,
        first.errorText == 'Required'
            ? 'Complete the highlighted field to continue.'
            : first.errorText ?? 'Complete the highlighted field to continue.',
      );
      return;
    }
    final company = _type == 'Company';
    if (company && !_hasCompanyDocuments) {
      _reveal(
        _documentsKey.currentContext!,
        'Select both categories of company documents.',
      );
      return;
    }
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    try {
      final accepted = await pushHistoryRoute<bool>(
        context,
        name: company ? 'company-terms' : 'individual-terms',
        createRoute: (routeContext) => formRoute(
          routeContext,
          (_) => company
              ? const CompanyTermsScreen()
              : IndividualTermsScreen(accountType: _type!),
        ),
      );
      if (accepted != true || !mounted) return;
      setState(() => _saving = true);
      final prefs = await SharedPreferences.getInstance();
      await AccountStore.instance.register(
        type: _type!,
        fullName: company ? _value('Legal company name') : widget.fullName,
        categories: company ? const [] : _skills.toList(),
        hirerOptions: 'Both',
        businessName: _type == 'Company' ? _value('Legal company name') : '',
        registrationNumber: _type == 'Company'
            ? _value('Company registration number')
            : '',
        documents: company
            ? [
                for (final entry in _companyDocuments.entries)
                  for (final filename in entry.value) '${entry.key}: $filename',
              ]
            : const [],
        acceptedCompanyTerms: company,
        acceptedIndividualTerms: !company,
        email: widget.email,
      );
      await prefs.setString('profile_email', widget.email);
      final number = nationalPhoneNumber(_country, _value('Phone number'));
      await prefs.setString('profile_phone', '${callingCode(_country)}$number');
      await prefs.setString('profile_phone_country', _country);
      await prefs.setString('profile_location', _governorate!);
      if (company) {
        await prefs.setString('company_representative', widget.fullName);
        await prefs.setString('company_industry', _value('Company industry'));
        await prefs.setString('company_website', _value('Company website'));
        await prefs.setString('profile_role', _value('Company industry'));
        await prefs.setString('profile_bio', _value('About the company'));
        await prefs.setString(
          'profile_business_email',
          _value('Official business email'),
        );
        await prefs.setString('profile_skills', '');
        await prefs.setStringList('profile_skills_list', []);
        await prefs.setString('profile_education', '');
        await prefs.setString('profile_experience', '');
        await prefs.setString('profile_university', '');
        await prefs.setString('profile_major', '');
        final website = _value('Company website');
        final links = website.isNotEmpty
            ? [
                {'website': 'Company website', 'url': _normalizedUrl(website)},
              ]
            : [];
        await prefs.setString('profile_links_json', jsonEncode(links));
        await prefs.setString('profile_links', website);
        if (_photo != null) await AccountStore.instance.setProfilePhoto(_photo);
        await _finishRegistration();
        return;
      }
      await prefs.setString('profile_skills', _skills.join(', '));
      await prefs.setStringList('profile_skills_list', _skills.toList());
      await prefs.setString('profile_university', _university ?? '');
      await prefs.setString('profile_major', _major ?? '');
      await prefs.setString(
        'profile_education',
        [_university, _major].whereType<String>().join(' · '),
      );
      final links = [
        for (final link in _links)
          if (link.url.text.trim().isNotEmpty)
            {
              'website': link.website == 'Other website'
                  ? link.customName.text.trim()
                  : link.website!,
              'url': _normalizedUrl(link.url.text.trim()),
            },
      ];
      await prefs.setString('profile_links_json', jsonEncode(links));
      await prefs.setString(
        'profile_links',
        links.map((link) => '${link['website']}: ${link['url']}').join('\n'),
      );

      const keys = {
        'Professional title': 'role',
        'Bio / About me': 'bio',
        'Experience': 'experience',
        'Official business email': 'business_email',
      };
      for (final field in keys.entries) {
        if (field.key == 'Official business email' && _type != 'Company') {
          continue;
        }
        await prefs.setString('profile_${field.value}', _value(field.key));
      }
      if (_photo != null) await AccountStore.instance.setProfilePhoto(_photo);
      await _finishRegistration();
    } finally {
      if (_isCurrent) setState(() => _saving = false);
    }
  }

  Widget _field(
    String label, {
    bool required = false,
    int lines = 1,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      style: WorkfolioFormDesign.value(context),
      controller: _fields[label],
      maxLines: lines,
      keyboardType: keyboard,
      decoration: WorkfolioFormDesign.decoration(
        context,
        InputDecoration(
          labelText: appString(context, label),
        ),
      ),
      validator: required
          ? (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return 'Required';
              if (label == 'Official business email' &&
                  !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
                return 'Enter a valid business email.';
              }
              return null;
            }
          : null,
    ),
  );

  String _normalizedUrl(String value) =>
      value.contains('://') ? value : 'https://$value';

  Widget _choice(
    String label,
    String? value,
    VoidCallback onTap, {
    bool required = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: FormField<String>(
      key: ValueKey('$label:$value'),
      initialValue: value,
      validator: (_) => required && value == null ? 'Required' : null,
      builder: (state) => InkWell(
        key: ValueKey('choose-$label'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        focusColor: WorkfolioFormDesign.accent(context).withValues(alpha: .08),
        child: InputDecorator(
          decoration: WorkfolioFormDesign.decoration(
            context,
            InputDecoration(
              labelText: appString(context, label),
              errorText: state.errorText,
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
          ),
          isEmpty: value == null,
          child: Text(
            value ?? '',
            style: WorkfolioFormDesign.value(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    ),
  );

  Widget _phoneField() => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final country = _choice('Country code', callingCode(_country), () async {
          final country = await chooseProfileOption(
            context,
            title: 'Select country',
            options: phoneCountries,
            selected: _country,
            label: phoneCountryLabel,
          );
          if (mounted && country != null) setState(() => _country = country);
        });
        final phone = TextFormField(
          style: WorkfolioFormDesign.value(context),
          controller: _fields['Phone number'],
          keyboardType: TextInputType.phone,
          inputFormatters: [
            TextInputFormatter.withFunction((old, next) {
              final normalized = next.text.replaceAllMapped(
                RegExp('[٠-٩۰-۹]'),
                (match) => (match[0]!.codeUnitAt(0) % 16).toString(),
              );
              return next.copyWith(text: normalized);
            }),
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(15),
          ],
          decoration: WorkfolioFormDesign.decoration(
            context,
            const InputDecoration(
              labelText: 'Phone number',
            ),
          ),
          validator: (value) {
            final digits = nationalPhoneNumber(_country, value ?? '');
            if (digits.length < 5 ||
                digits.length + callingCode(_country).length - 1 > 15) {
              return 'Enter a valid phone number';
            }
            if (_country.startsWith('Egypt|') &&
                digits.length != 10 &&
                digits.length != 8 &&
                digits.length != 9) {
              return 'Enter a valid Egyptian phone number';
            }
            return null;
          },
        );
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (constraints.maxWidth < 400 * scale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [country, phone],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 176 * scale, child: country),
            const SizedBox(width: 12),
            Expanded(child: phone),
          ],
        );
      },
    ),
  );

  Widget _skillsField() => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _choice(
          'Skills',
          _skills.isEmpty ? null : '${_skills.length} selected',
          () async {
            final selected = await chooseProfileSkills(
              context,
              professionalSkills,
              _skills,
            );
            if (mounted && selected != null) setState(() => _skills = selected);
          },
        ),
        if (_skills.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final skill in _skills)
                InputChip(
                  label: Text(skill),
                  onDeleted: () => setState(() => _skills.remove(skill)),
                ),
            ],
          ),
      ],
    ),
  );

  Widget _educationFields() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const AppText('Education', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      _choice('University', _university, () async {
        final result = await chooseProfileOption(
          context,
          title: 'Egyptian universities',
          options: egyptUniversities,
          selected: _university,
          allowCustom: true,
        );
        if (mounted && result != null) setState(() => _university = result);
      }),
      _choice('Major / field of study', _major, () async {
        final result = await chooseProfileOption(
          context,
          title: 'Select major',
          options: academicMajors,
          selected: _major,
          allowCustom: true,
        );
        if (mounted && result != null) setState(() => _major = result);
      }),
    ],
  );

  Widget _professionalLinks() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Expanded(
            child: AppText(
              'Professional links',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text('${_links.length}/5'),
          IconButton(
            tooltip: 'Add another link',
            onPressed: _links.length >= 5
                ? null
                : () => setState(() => _links.add(_ProfessionalLink())),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      for (var i = 0; i < _links.length; i++) ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _choice('Website ${i + 1}', _links[i].website, () async {
                final link = _links[i];
                final selected = await chooseProfileOption(
                  context,
                  title: 'Select website',
                  options: professionalWebsites,
                  selected: link.website,
                );
                if (mounted && _links.contains(link) && selected != null) {
                  setState(() => link.website = selected);
                }
              }),
            ),
            if (_links.length > 1)
              IconButton(
                tooltip: 'Remove link',
                icon: const Icon(Icons.close),
                onPressed: () {
                  final removed = _links[i];
                  setState(() => _links.removeAt(i));
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => removed.dispose(),
                  );
                },
              ),
          ],
        ),
        if (_links[i].website == 'Other website') ...[
          TextFormField(
            style: WorkfolioFormDesign.value(context),
            key: ObjectKey(_links[i].customName),
            controller: _links[i].customName,
            decoration: WorkfolioFormDesign.decoration(
              context,
              const InputDecoration(
                labelText: 'Website name',
              ),
            ),
            validator: (value) =>
                _links[i].url.text.trim().isNotEmpty &&
                    (value ?? '').trim().isEmpty
                ? 'Enter website name'
                : null,
          ),
          const SizedBox(height: 10),
        ],
        TextFormField(
          style: WorkfolioFormDesign.value(context),
          key: ObjectKey(_links[i].url),
          controller: _links[i].url,
          keyboardType: TextInputType.url,
          decoration: WorkfolioFormDesign.decoration(
            context,
            InputDecoration(
              labelText:
                  _links[i].website != null &&
                      _links[i].website != 'Other website'
                  ? '${_links[i].website} URL'
                  : 'Website URL',
              hintText: 'https://…',
            ),
          ),
          validator: (value) {
            if ((value ?? '').trim().isEmpty) {
              return _links[i].website == null ? null : 'Enter URL';
            }
            if (_links[i].website == null) return 'Select a website';
            final parsed = Uri.tryParse(_normalizedUrl(value!.trim()));
            if (parsed == null ||
                !['http', 'https'].contains(parsed.scheme) ||
                !parsed.host.contains('.') ||
                parsed.host.contains(' ')) {
              return 'Enter a valid URL';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    if (_entryFailed) {
      return Scaffold(
        appBar: AppBar(title: const AppText('Complete your profile')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppText(
                    'Your profile is saved. Try opening Workfolio again.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: WorkfolioFormDesign.primaryAction(),
                    onPressed: _saving ? null : _save,
                    child: AppText(
                      _saving ? 'Opening Workfolio…' : 'Continue to Workfolio',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return _buildProfileForm(context);
  }

  Widget _protectDuringSave(Widget child) => ExcludeFocus(
    excluding: _saving,
    child: AbsorbPointer(absorbing: _saving, child: child),
  );

  Widget _buildProfileForm(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: !isPhone(context),
    appBar: AppBar(title: const AppText('Complete your profile')),
    body: _protectDuringSave(Stack(
      children: [
        Positioned.fill(
          child: AmbientBackground(
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
        FormViewport(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: isPhone(context)
                  ? ScrollViewKeyboardDismissBehavior.onDrag
                  : null,
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: GlassSurface(
                  radius: 26,
                  padding: const EdgeInsets.all(26),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AppText(
                          'Complete your profile',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            fontFamily: displayFont,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const AppText(
                          'Choose your account type and add your professional details.',
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          style: WorkfolioFormDesign.value(context),
                          initialValue: widget.fullName,
                          readOnly: true,
                          decoration: WorkfolioFormDesign.decoration(
                            context,
                            const InputDecoration(
                              labelText: 'Full name',
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          style: WorkfolioFormDesign.value(context),
                          initialValue: widget.email,
                          readOnly: true,
                          decoration: WorkfolioFormDesign.decoration(
                            context,
                            const InputDecoration(
                              labelText: 'Email address',
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const AppText(
                          'Email verification: Not verified · email service not connected',
                          style: TextStyle(color: orange),
                        ),
                        const SizedBox(height: 18),
                        WorkfolioFormDesign.dropdown(
                          context,
                          DropdownButtonFormField<String>(
                            style: WorkfolioFormDesign.value(context),
                            isExpanded: true,
                            focusColor: Colors.transparent,
                            initialValue: _type,
                            decoration: WorkfolioFormDesign.decoration(
                              context,
                              const InputDecoration(
                                labelText: 'Account type',
                              ),
                            ),
                            items: ['Freelancer', 'Hirer', 'Company']
                                .map(
                                  (type) => DropdownMenuItem(
                                    value: type,
                                    child: AppText(type),
                                  ),
                                )
                                .toList(),
                            validator: (value) =>
                                value == null ? 'Select an account type' : null,
                            onChanged: widget.initialType == 'Company'
                                ? null
                                : (value) => setState(() => _type = value),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundImage: _photo == null
                                  ? null
                                  : MemoryImage(_photo!),
                              child: _photo == null
                                  ? const Icon(Icons.person_outline)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final bytes = await pickWorkfolioPhoto(context, maxWidth: 800);
                                  if (bytes == null || !mounted) return;
                                  if (bytes.isEmpty || bytes.length > 2 * 1024 * 1024) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: AppText('Choose a photo under 2 MB.')));
                                    return;
                                  }
                                  setState(() => _photo = bytes);
                                },
                                icon: const Icon(Icons.image_outlined),
                                label: AppText(
                                  _type == 'Company'
                                      ? 'Company logo'
                                      : 'Profile picture',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _phoneField(),
                        _choice('Location', _governorate, () async {
                          final selected = await chooseProfileOption(
                            context,
                            title: 'Select governorate',
                            options: egyptGovernorates,
                            selected: _governorate,
                          );
                          if (mounted && selected != null) {
                            setState(() => _governorate = selected);
                          }
                        }, required: true),
                        if (_type == 'Company') ...[
                          _field('Legal company name', required: true),
                          _field('Company registration number', required: true),
                          _field(
                            'Official business email',
                            required: true,
                            keyboard: TextInputType.emailAddress,
                          ),
                          _field('Company industry', required: true),
                          _field('About the company', required: true, lines: 3),
                          _field(
                            'Company website',
                            keyboard: TextInputType.url,
                          ),
                          const SizedBox(height: 12),
                          AppText(
                            'Legal documentation',
                            key: _documentsKey,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const AppText(
                            'Both document categories are required before accepting the company terms.',
                          ),
                          const SizedBox(height: 12),
                          for (final category in _companyDocuments.keys) ...[
                            CardBox(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    category,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _chooseCompanyDocuments(category),
                                    icon: const Icon(Icons.upload_file),
                                    label: const AppText(
                                      'Select legal documents',
                                    ),
                                  ),
                                  for (final filename
                                      in _companyDocuments[category]!)
                                    ListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      leading: const Icon(
                                        Icons.check_circle_outline,
                                        color: sky,
                                      ),
                                      title: Text(filename),
                                      trailing: IconButton(
                                        tooltip: 'Remove document',
                                        icon: const Icon(Icons.close),
                                        onPressed: () => setState(
                                          () => _companyDocuments[category]!
                                              .remove(filename),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          const AppText(
                            'Frontend preview: select sample documents only. Secure legal document upload and real review require the backend.',
                            style: TextStyle(color: orange, fontSize: 12),
                          ),
                        ] else ...[
                          _field('Professional title', required: true),
                          _field('Bio / About me', lines: 3),
                          _skillsField(),
                          _field('Experience', lines: 3),
                          _educationFields(),
                          _professionalLinks(),
                          if (_type != null)
                            const AppText(
                              'Identity and selfie verification are required before restricted features are unlocked.',
                            ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton(
                          style: WorkfolioFormDesign.primaryAction(),
                          onPressed:
                              _saving ||
                                  (!isPhone(context) &&
                                      _type == 'Company' &&
                                      !_hasCompanyDocuments)
                              ? null
                              : _save,
                          child: AppText(
                            _saving
                                ? (_profileSaved
                                      ? 'Opening Workfolio…'
                                      : 'Saving…')
                                : 'Continue to terms & conditions',
                          ),
                        ),
                        const SizedBox(height: 8),
                        const AppText(
                          'Profile details are stored on this device until a backend is connected.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    )),
  );
}

class _ProfessionalLink {
  String? website;
  final url = TextEditingController();
  final customName = TextEditingController();
  void dispose() {
    url.dispose();
    customName.dispose();
  }
}
