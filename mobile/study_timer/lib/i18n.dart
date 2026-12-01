import 'package:flutter/material.dart' as m;
import 'package:flutter/material.dart'
    hide
        Text,
        TextField,
        TextFormField,
        DropdownButtonFormField,
        Tab,
        NavigationDestination;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'i18n_data.dart';
import 'i18n_extra.dart';

String _lang = 'fr';
final Map<String, String> _cache = {};
RegExp? _re;
final RegExp _hasLetter = RegExp(r'[A-Za-z]');

class _Pat {
  final RegExp re;
  final List<String> t;
  _Pat(this.re, this.t);
}

final List<_Pat> _patterns = [
  _Pat(RegExp(r'^Salut (.+) !$'),
      ['Hi {1}!', '\u0645\u0631\u062D\u0628\u0627\u064B {1} !']),
  _Pat(RegExp(r'^Du (.+) au (.+)$'),
      ['From {1} to {2}', '\u0645\u0646 {1} \u0625\u0644\u0649 {2}']),
];

void _ensureRegex() {
  if (_re != null) return;
  final keys = kDict.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  _re = RegExp(keys
      .map((k) => '(?<![A-Za-z])${RegExp.escape(k)}(?![A-Za-z])')
      .join('|'));
}

String _translate(String s) {
  final idx = _lang == 'ar' ? 1 : 0;
  final exact = kDict[s];
  if (exact != null) return exact[idx];
  for (final p in _patterns) {
    final mt = p.re.firstMatch(s);
    if (mt != null) {
      var out = p.t[idx];
      for (var i = 1; i <= mt.groupCount; i++) {
        out = out.replaceAll('{$i}', mt.group(i) ?? '');
      }
      return out;
    }
  }
  _ensureRegex();
  return s.replaceAllMapped(_re!, (mt) => kDict[mt.group(0)!]![idx]);
}

// Traduit une phrase francaise vers la langue courante
String _trBase(String s) {
  if (_lang == 'fr') return s == 'DAYS' ? 'L,M,M,J,V,S,D' : s;
  if (s == 'DAYS') {
    return _lang == 'ar'
        ? '\u0646,\u062B,\u0631,\u062E,\u062C,\u0633,\u062D'
        : 'M,T,W,T,F,S,S';
  }
  if (s.isEmpty || !_hasLetter.hasMatch(s)) return s;
  final c = _cache[s];
  if (c != null) return c;
  final r = _translate(s);
  if (_cache.length > 3000) _cache.clear();
  _cache[s] = r;
  return r;
}

class AppLang extends ChangeNotifier {
  String code = 'fr';
  Locale get locale => Locale(code);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final v = p.getString('lang');
    if (v != null && (v == 'fr' || v == 'en' || v == 'ar')) {
      code = v;
      _lang = v;
    }
  }

  Future<void> set(String c) async {
    code = c;
    _lang = c;
    _cache.clear();
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString('lang', c);
  }
}

// ------------------------------------------------ widgets traduits
class Text extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  const Text(this.data,
      {super.key,
      this.style,
      this.textAlign,
      this.maxLines,
      this.overflow,
      this.softWrap});

  @override
  Widget build(BuildContext context) => m.Text(tr(data),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap);
}

InputDecoration? _tdec(InputDecoration? d) => d?.copyWith(
        labelText: d.labelText == null ? null : tr(d.labelText!),
        hintText: d.hintText == null ? null : tr(d.hintText!),
        helperText: d.helperText == null ? null : tr(d.helperText!),
      );

class TextField extends StatelessWidget {
  final TextEditingController? controller;
  final InputDecoration? decoration;
  final bool autofocus;
  final bool obscureText;
  final TextCapitalization textCapitalization;
  final TextInputType? keyboardType;
  final int? maxLength;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Color? cursorColor;
  final TextStyle? style;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final int? maxLines;
  const TextField({
    super.key,
    this.controller,
    this.decoration,
    this.autofocus = false,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
    this.keyboardType,
    this.maxLength,
    this.textInputAction,
    this.onSubmitted,
    this.cursorColor,
    this.style,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => m.TextField(
        controller: controller,
        decoration: _tdec(decoration),
        autofocus: autofocus,
        obscureText: obscureText,
        textCapitalization: textCapitalization,
        keyboardType: keyboardType,
        maxLength: maxLength,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        cursorColor: cursorColor,
        style: style,
        onChanged: onChanged,
        onTap: onTap,
        readOnly: readOnly,
        maxLines: maxLines,
      );
}

class TextFormField extends StatelessWidget {
  final TextEditingController? controller;
  final InputDecoration? decoration;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final Color? cursorColor;
  final TextStyle? style;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final int? maxLines;
  const TextFormField({
    super.key,
    this.controller,
    this.decoration,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
    this.textInputAction,
    this.onFieldSubmitted,
    this.cursorColor,
    this.style,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final v = validator;
    return m.TextFormField(
      controller: controller,
      decoration: _tdec(decoration),
      validator: v == null
          ? null
          : (x) {
              final r = v(x);
              return r == null ? null : tr(r);
            },
      keyboardType: keyboardType,
      obscureText: obscureText,
      autofocus: autofocus,
      textCapitalization: textCapitalization,
      maxLength: maxLength,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      cursorColor: cursorColor,
      style: style,
      onChanged: onChanged,
      onTap: onTap,
      readOnly: readOnly,
      maxLines: maxLines,
    );
  }
}

class DropdownButtonFormField<T> extends StatelessWidget {
  final T? value;
  final InputDecoration? decoration;
  final List<DropdownMenuItem<T>>? items;
  final ValueChanged<T?>? onChanged;
  final Color? dropdownColor;
  final TextStyle? style;
  final bool isExpanded;
  final Widget? icon;
  final Color? iconEnabledColor;
  final String? Function(T?)? validator;
  final BorderRadius? borderRadius;
  final Widget? hint;
  const DropdownButtonFormField({
    super.key,
    this.value,
    this.decoration,
    this.items,
    this.onChanged,
    this.dropdownColor,
    this.style,
    this.isExpanded = false,
    this.icon,
    this.iconEnabledColor,
    this.validator,
    this.borderRadius,
    this.hint,
  });

  @override
  Widget build(BuildContext context) => m.DropdownButtonFormField<T>(
        value: value,
        decoration: _tdec(decoration),
        items: items,
        onChanged: onChanged,
        dropdownColor: dropdownColor,
        style: style,
        isExpanded: isExpanded,
        icon: icon,
        iconEnabledColor: iconEnabledColor,
        validator: validator,
        borderRadius: borderRadius,
        hint: hint,
      );
}

class Tab extends StatelessWidget implements PreferredSizeWidget {
  final String? text;
  final Widget? icon;
  final Widget? child;
  const Tab({super.key, this.text, this.icon, this.child});

  @override
  Size get preferredSize => const Size.fromHeight(46.0);

  @override
  Widget build(BuildContext context) =>
      m.Tab(text: text == null ? null : tr(text!), icon: icon, child: child);
}

class NavigationDestination extends StatelessWidget {
  final Widget icon;
  final Widget? selectedIcon;
  final String label;
  const NavigationDestination(
      {super.key, required this.icon, this.selectedIcon, required this.label});

  @override
  Widget build(BuildContext context) => m.NavigationDestination(
      icon: icon, selectedIcon: selectedIcon, label: tr(label));
}

// Menu de langue (icone globe)
class LangMenu extends StatelessWidget {
  const LangMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppLang>();
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      initialValue: lang.code,
      onSelected: (c) => lang.set(c),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'fr', child: m.Text('Francais')),
        PopupMenuItem(value: 'en', child: m.Text('English')),
        PopupMenuItem(
            value: 'ar',
            child: m.Text('\u0627\u0644\u0639\u0631\u0628\u064A\u0629')),
      ],
    );
  }
}



String tr(String s) => trExtra(s, _lang) ?? _trBase(s);

