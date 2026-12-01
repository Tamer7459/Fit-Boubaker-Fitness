import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/models.dart';
import '../../core/data/repository.dart';
import '../../core/l10n/settings_controller.dart';
import '../../core/theme/colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/animated_press_button.dart';

/// Editable member details. Uses last-write-wins when synced back to Supabase.
class EditMemberScreen extends StatefulWidget {
  final Member member;
  const EditMemberScreen({super.key, required this.member});

  @override
  State<EditMemberScreen> createState() => _EditMemberScreenState();
}

class _EditMemberScreenState extends State<EditMemberScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late String? _blood;
  late String? _group;
  late final TextEditingController _price;
  late String _type;

  static const _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
  late DateTime _start;
  late DateTime _end;
  late final String _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    _first = TextEditingController(text: m.firstName);
    _last = TextEditingController(text: m.lastName);
    _phone = TextEditingController(text: m.phone);
    _email = TextEditingController(text: m.email ?? '');
    _blood = _bloodTypes.contains(m.bloodType) ? m.bloodType : null;
    if (m.groupName == null || m.groupName!.isEmpty) {
      _group = null;
    } else if (m.groupName == context.t('groupFirst') ||
        m.groupName == 'first') {
      _group = 'first';
    } else if (m.groupName == context.t('groupSecond') ||
        m.groupName == 'second') {
      _group = 'second';
    } else {
      _group = null;
    }
    _price = TextEditingController(text: m.price.toString());
    _type = m.subscriptionType;
    _start = m.subscriptionStart;
    _end = m.subscriptionEnd;
    _status = m.status;
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _phone.dispose();
    _email.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _start : _end;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (ctx, child) => Localizations.override(
        context: ctx,
        locale: const Locale('en'),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (start) {
          _start = picked;
          if (_end.isBefore(picked)) _end = picked;
        } else {
          _end = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final m = widget.member.copyWith(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim().isEmpty ? null : _email.text.trim(),
        bloodType: _blood,
        groupName: _group == null
            ? null
            : (_group == 'first'
                ? context.t('groupFirst')
                : context.t('groupSecond')),
        price: num.tryParse(_price.text) ?? 0,
        subscriptionType: _type,
        subscriptionStart: _start,
        subscriptionEnd: _end,
        status: _status,
      );
      await context.read<Repository>().updateMember(m);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t('editMember'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _form,
              child: Column(children: [
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _first,
                      decoration:
                          InputDecoration(labelText: context.t('firstName')),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? context.t('required')
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _last,
                      decoration:
                          InputDecoration(labelText: context.t('lastName')),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? context.t('required')
                          : null,
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration:
                      InputDecoration(labelText: context.t('phoneHint')),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? context.t('required')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: context.t('email')),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _blood,
                      decoration:
                          InputDecoration(labelText: context.t('bloodType')),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('—')),
                        ..._bloodTypes.map(
                            (v) => DropdownMenuItem(value: v, child: Text(v))),
                      ],
                      onChanged: (v) => setState(() => _blood = v),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _group,
                      decoration:
                          InputDecoration(labelText: context.t('group')),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('—')),
                        DropdownMenuItem(
                            value: 'first',
                            child: Text(context.t('groupFirst'))),
                        DropdownMenuItem(
                            value: 'second',
                            child: Text(context.t('groupSecond'))),
                      ],
                      onChanged: (v) => setState(() => _group = v),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: context.t('price')),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: InputDecoration(
                      labelText: context.t('subscriptionMonths')),
                  items: [
                    DropdownMenuItem(
                        value: 'monthly', child: Text(context.t('monthly'))),
                    DropdownMenuItem(
                        value: 'quarterly',
                        child: Text(context.t('quarterly'))),
                    DropdownMenuItem(
                        value: 'yearly', child: Text(context.t('yearly'))),
                  ],
                  onChanged: (v) => setState(() => _type = v ?? 'monthly'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.t('startDate')),
                  subtitle:
                      Text('${_start.day}/${_start.month}/${_start.year}'),
                  trailing:
                      Icon(Icons.calendar_month, color: Brand.primary(context)),
                  onTap: () => _pickDate(start: true),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.t('endDate')),
                  subtitle: Text('${_end.day}/${_end.month}/${_end.year}'),
                  trailing:
                      Icon(Icons.calendar_month, color: Brand.primary(context)),
                  onTap: () => _pickDate(start: false),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 20),
          AnimatedPressButtonIcon(
            onPressed: _saving ? null : _save,
            height: 54,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_rounded),
            label: Text(context.t('save')),
            gradient: Brand.gradient(context),
            foregroundColor: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ],
      ),
    );
  }
}
