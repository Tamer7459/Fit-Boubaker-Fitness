import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/repository.dart';
import '../../core/l10n/settings_controller.dart';
import '../../core/theme/colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/animated_press_button.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});
  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  String? _blood;
  String? _group;
  final _price = TextEditingController(text: '0');

  static const _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
  String _type = 'monthly';
  DateTime _end = DateTime.now().add(const Duration(days: 30));
  bool _saving = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _phone.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickEnd() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _end,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (ctx, child) => Localizations.override(
        context: ctx,
        locale: const Locale('en'),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _end = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<Repository>().addMember(
            firstName: _first.text.trim(),
            lastName: _last.text.trim(),
            phone: _phone.text.trim(),
            bloodType: _blood,
            groupName: _group == null
                ? null
                : (_group == 'first'
                    ? context.t('groupFirst')
                    : context.t('groupSecond')),
            subscriptionEnd: _end,
            subscriptionType: _type,
            price: num.tryParse(_price.text) ?? 0,
          );
      if (mounted) Navigator.pop(context);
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
      appBar: AppBar(title: Text(context.t('addMember'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _form,
              child: Column(children: [
                TextFormField(
                  controller: _first,
                  decoration:
                      InputDecoration(labelText: context.t('firstName')),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? context.t('required')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _last,
                  decoration: InputDecoration(labelText: context.t('lastName')),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? context.t('required')
                      : null,
                ),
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
                const SizedBox(height: 18),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.t('endDate')),
                  subtitle: Text('${_end.day}/${_end.month}/${_end.year}'),
                  trailing:
                      Icon(Icons.calendar_month, color: Brand.primary(context)),
                  onTap: _pickEnd,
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
