import 'package:flutter/material.dart';

import '../data/countries.dart';

/// اختيار على مستوتين: الدولة ← المحافظة/الولاية/المدينة، مع بحث في الاتنين
class CountryPicker extends StatefulWidget {
  final Country selected;
  const CountryPicker({super.key, required this.selected});

  @override
  State<CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<CountryPicker> {
  String q = '';
  String? openCountry; // الدولة المفتوحة (المستوى التاني)

  // أسماء الدول بالترتيب + مدنها
  static final Map<String, List<Country>> _byCountry = () {
    final m = <String, List<Country>>{};
    for (final c in countries) {
      m.putIfAbsent(c.name, () => []).add(c);
    }
    return m;
  }();

  void _select(Country c) => Navigator.pop(context, c);

  void _openOrSelect(String name) {
    final list = _byCountry[name]!;
    if (list.length == 1) {
      _select(list.first);
    } else {
      setState(() { openCountry = name; q = ''; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        children: [
          if (openCountry != null)
            ListTile(
              leading: IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: () => setState(() { openCountry = null; q = ''; }),
              ),
              title: Text(openCountry!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('اختر المحافظة / الولاية / المدينة'),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: TextField(
              key: ValueKey(openCountry), // يفرّغ الحقل عند الانتقال بين المستويين
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: openCountry == null ? 'ابحث عن دولة أو مدينة' : 'ابحث في ${openCountry!}',
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => q = v.trim()),
            ),
          ),
          Expanded(child: openCountry != null ? _cities() : (q.isEmpty ? _countries() : _search())),
        ],
      ),
    );
  }

  // المستوى الأول: كل الدول
  Widget _countries() {
    final names = _byCountry.keys.toList();
    return ListView.builder(
      itemCount: names.length,
      itemBuilder: (_, i) {
        final n = names[i];
        final count = _byCountry[n]!.length;
        final isCurrent = n == widget.selected.name;
        return ListTile(
          title: Text(n),
          subtitle: count > 1 ? Text('$count محافظة/مدينة') : Text(_byCountry[n]!.first.city),
          trailing: isCurrent ? const Icon(Icons.check) : (count > 1 ? const Icon(Icons.chevron_left) : null),
          onTap: () => _openOrSelect(n),
        );
      },
    );
  }

  // المستوى التاني: مدن الدولة المختارة
  Widget _cities() {
    final list = _byCountry[openCountry]!
        .where((c) => c.city.contains(q))
        .toList();
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final c = list[i];
        return ListTile(
          title: Text(c.city),
          trailing: c.key == widget.selected.key ? const Icon(Icons.check) : null,
          onTap: () => _select(c),
        );
      },
    );
  }

  // بحث عام: دول مطابقة ثم مدن مطابقة (مع اسم دولتها)
  Widget _search() {
    final matchedCountries =
        _byCountry.keys.where((n) => n.contains(q)).toList();
    final matchedCities = countries.where((c) => c.city.contains(q)).take(80).toList();
    return ListView(
      children: [
        for (final n in matchedCountries)
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: Text(n),
            subtitle: Text('${_byCountry[n]!.length} محافظة/مدينة'),
            onTap: () => _openOrSelect(n),
          ),
        for (final c in matchedCities)
          ListTile(
            leading: const Icon(Icons.location_city),
            title: Text(c.city),
            subtitle: Text(c.name),
            trailing: c.key == widget.selected.key ? const Icon(Icons.check) : null,
            onTap: () => _select(c),
          ),
        if (matchedCountries.isEmpty && matchedCities.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('مفيش نتائج')),
          ),
      ],
    );
  }
}
