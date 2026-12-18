import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'theme.dart';
import 'charts.dart';

class Shell extends StatefulWidget {
  final VoidCallback onLogout;
  const Shell({super.key, required this.onLogout});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  static const _items = [
    ('Overview', Icons.dashboard_rounded),
    ('Pending listings', Icons.pending_actions_rounded),
    ('All listings', Icons.home_work_rounded),
    ('Purchases', Icons.shopping_bag_rounded),
    ('Installments', Icons.calendar_month_rounded),
    ('Users', Icons.people_alt_rounded),
    ('Finance', Icons.account_balance_wallet_rounded),
    ('Settings', Icons.tune_rounded),
    ('Map', Icons.map_rounded),
    ('Sales report', Icons.bar_chart_rounded),
  ];

  Widget _page() {
    switch (_i) {
      case 0:
        return const OverviewPage();
      case 1:
        return const ListingsPage(pendingOnly: true);
      case 2:
        return const ListingsPage();
      case 3:
        return const PurchasesPage();
      case 4:
        return const InstallmentsPage();
      case 5:
        return const UsersPage();
      case 6:
        return const FinancePage();
      case 7:
        return const SettingsPage();
      case 9:
        return const ReportsPage();
      default:
        return const MapPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(children: [
        Container(
          width: 250,
          decoration: const BoxDecoration(gradient: sidebarGradient),
          child: Column(children: [
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      gradient: brandGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: teal.withAlpha(60),
                            blurRadius: 14,
                            offset: const Offset(0, 6))
                      ]),
                  child: const Icon(Icons.apartment_rounded,
                      color: Colors.white, size: 21),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(' Admin',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                        Text('Real estate console',
                            style:
                                TextStyle(color: Colors.white54, fontSize: 11)),
                      ]),
                ),
              ]),
            ),
            const SizedBox(height: 20),
            Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                color: Colors.white12),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                  children: [
                    for (var k = 0; k < _items.length; k++)
                      NavTile(
                          label: _items[k].$1,
                          icon: _items[k].$2,
                          selected: _i == k,
                          onTap: () => setState(() => _i = k)),
                  ]),
            ),
            Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                color: Colors.white12),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: widget.onLogout,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  child: Row(children: [
                    const CircleAvatar(
                        radius: 15,
                        backgroundColor: Color(0x26FFFFFF),
                        child: Icon(Icons.person_outline_rounded,
                            color: Colors.white70, size: 17)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(Api.user?['email'] ?? '',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 11),
                                overflow: TextOverflow.ellipsis),
                            const Text('Sign out',
                                style: TextStyle(
                                    color: teal,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600)),
                          ]),
                    ),
                    const Icon(Icons.logout_rounded,
                        color: Colors.white38, size: 17),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: pageGradient),
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                      position: Tween<Offset>(
                              begin: const Offset(0, .015), end: Offset.zero)
                          .animate(a),
                      child: child),
                ),
                child: KeyedSubtree(key: ValueKey(_i), child: _page()),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Sidebar row: hover highlight, animated pill and a gold marker on the active page.
class NavTile extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const NavTile(
      {super.key,
      required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});
  @override
  State<NavTile> createState() => _NavTileState();
}

class _NavTileState extends State<NavTile> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
          decoration: BoxDecoration(
            color: sel
                ? teal.withAlpha(46)
                : (_hover ? Colors.white.withAlpha(16) : Colors.transparent),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: sel ? teal.withAlpha(80) : Colors.transparent),
          ),
          child: Row(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 170),
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                  color: sel ? gold : Colors.transparent,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(width: 9),
            Icon(widget.icon,
                size: 18, color: sel ? Colors.white : Colors.white60),
            const SizedBox(width: 10),
            Expanded(
              child: Text(widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: sel ? Colors.white : Colors.white70,
                      fontSize: 13,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w500)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Loads data, shows a spinner / error, and rebuilds after [reload].
class Loader<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext, T, Future<void> Function() reload)
      builder;
  const Loader({super.key, required this.load, required this.builder});
  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  late Future<T> _f = widget.load();
  Future<void> _reload() async {
    setState(() {
      _f = widget.load();
    });
    await _f.catchError((_) => null as T);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: _f,
        builder: (c, s) {
          if (s.connectionState != ConnectionState.done)
            return const Center(child: CircularProgressIndicator());
          if (s.hasError)
            return Center(
                child: Text('${s.error}',
                    style: const TextStyle(color: Colors.red)));
          return widget.builder(c, s.data as T, _reload);
        },
      );
}

Widget pageTitle(String t, [String? sub]) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t,
            style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: ink,
                letterSpacing: -.4)),
        if (sub != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child:
                Text(sub, style: const TextStyle(color: muted, fontSize: 13)),
          ),
      ]),
    );

/// Small uppercase section header used inside the long forms.
Widget formSection(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        Container(
            width: 3,
            height: 13,
            decoration: BoxDecoration(
                color: teal, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(t.toUpperCase(),
            style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: muted,
                letterSpacing: .9)),
        const SizedBox(width: 12),
        const Expanded(child: Divider()),
      ]),
    );

double _share(List types, int i) {
  final total = types.fold<num>(0, (a, e) => a + ((e['n'] as num?) ?? 0));
  if (total <= 0) return 0;
  return (((types[i]['n'] as num?) ?? 0) / total).toDouble();
}

void snack(BuildContext c, String m) => ScaffoldMessenger.of(c).showSnackBar(
    SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));

Future<void> guarded(BuildContext c, Future<void> Function() f) async {
  try {
    await f();
  } catch (e) {
    if (c.mounted) snack(c, '$e');
  }
}

class Kpi extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  final int i;
  const Kpi(this.label, this.value, this.icon, this.color, this.i, {super.key});
  @override
  Widget build(BuildContext context) => FadeSlideIn(
        delay: Duration(milliseconds: 60 * i),
        child: HoverLift(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [color.withAlpha(36), color.withAlpha(12)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: color, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(value,
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: ink,
                                letterSpacing: -.2),
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(label,
                            style:
                                const TextStyle(color: muted, fontSize: 11.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ]),
                ),
              ]),
            ),
          ),
        ),
      );
}

/// Responsive KPI grid shared by Overview and Finance.
class KpiGrid extends StatelessWidget {
  final List<Widget> items;
  final int maxCols;
  const KpiGrid(this.items, {super.key, this.maxCols = 4});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (c, box) {
        final cols = box.maxWidth > 1180
            ? maxCols
            : (box.maxWidth > 860 ? 3 : (box.maxWidth > 560 ? 2 : 1));
        return GridView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisExtent: 92,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14),
          children: items,
        );
      });
}

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});
  @override
  Widget build(BuildContext context) => Loader<List>(
        load: () async => [
          await Api.get('/api/statistics'),
          await Api.get('/api/admin/finance')
        ],
        builder: (c, d, _) {
          final s = d[0], f = d[1];
          final kp = <Kpi>[
            Kpi('Pending listings', '${s['pending']}',
                Icons.pending_actions_rounded, Colors.orange, 0),
            Kpi('Approved', '${s['approved']}', Icons.check_circle_rounded,
                teal, 1),
            Kpi('Sold', '${s['sold']}', Icons.sell_rounded, Colors.blueGrey, 2),
            Kpi('Users', '${s['totalUsers']}', Icons.people_alt_rounded, navy,
                3),
            Kpi('Pending purchases', '${s['pendingPurchases']}',
                Icons.shopping_bag_rounded, Colors.deepOrange, 4),
            Kpi('Total sales', money(f['totalSales']), Icons.payments_rounded,
                teal, 5),
            Kpi('Commissions', money(f['totalCommissions']),
                Icons.account_balance_rounded, navy, 6),
            Kpi('Overdue installments', '${f['installmentsOverdueCount']}',
                Icons.warning_amber_rounded, Colors.red, 7),
          ];
          final types = (s['byType'] as List);
          return ListView(children: [
            pageTitle('Overview', 'Live numbers from the database'),
            KpiGrid(kp),
            const SizedBox(height: 20),
            FadeSlideIn(
                delay: const Duration(milliseconds: 500),
                child: Card(
                    child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Listings by type',
                                  style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              if (types.isEmpty) const Text('No listings yet'),
                              for (var ti = 0; ti < types.length; ti++)
                                Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 6),
                                    child: Row(children: [
                                      SizedBox(
                                          width: 120,
                                          child: Text('${types[ti]['type']}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13))),
                                      Expanded(
                                          child: AnimatedProgress(
                                              _share(types, ti),
                                              height: 12,
                                              delayMs: 60 * ti)),
                                      const SizedBox(width: 12),
                                      SizedBox(
                                          width: 36,
                                          child: Text('${types[ti]['n']}',
                                              textAlign: TextAlign.right,
                                              style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.w700))),
                                    ])),
                            ])))),
          ]);
        },
      );
}

class ListingsPage extends StatelessWidget {
  final bool pendingOnly;
  const ListingsPage({super.key, this.pendingOnly = false});

  Future<void> _reject(
      BuildContext c, Map p, Future<void> Function() reload) async {
    final ctl = TextEditingController();
    final ok = await showDialog<bool>(
        context: c,
        builder: (_) => AlertDialog(
                title: const Text('Reject listing'),
                content: TextField(
                    controller: ctl,
                    decoration: const InputDecoration(
                        labelText: 'Reason (shown to the seller)')),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Reject'))
                ]));
    if (ok == true && c.mounted) {
      await guarded(c, () async {
        await Api.post('/api/properties/update-status', {
          'propertyId': p['id'],
          'status': 'rejected',
          'reason': ctl.text.trim()
        });
        await reload();
      });
    }
  }

  Future<void> _add(BuildContext c, Future<void> Function() reload) async {
    final t = TextEditingController(),
        pr = TextEditingController(),
        ar = TextEditingController(),
        bd = TextEditingController(text: '2'),
        ba = TextEditingController(text: '1'),
        city = TextEditingController(),
        addr = TextEditingController(),
        desc = TextEditingController();
    final idown = TextEditingController(),
        imonths = TextEditingController(),
        itotal = TextEditingController();
    final images = <String>[];
    String type = 'Apartment';
    final key = GlobalKey<FormState>();
    Future<void> pickImages(void Function(void Function()) setD) async {
      final input = html.FileUploadInputElement()
        ..accept = 'image/*'
        ..multiple = true;
      input.onChange.listen((_) {
        for (final f in (input.files ?? []).take(5 - images.length)) {
          final r = html.FileReader();
          r.onLoadEnd.listen((_) {
            if (r.result is String)
              setD(() {
                images.add(r.result as String);
              });
          });
          r.readAsDataUrl(f);
        }
      });
      input.click();
    }

    String? inst(String? v) {
      final any = [idown, imonths, itotal].any((x) => x.text.trim().isNotEmpty);
      return any && (v ?? '').trim().isEmpty ? 'Fill all 3 or none' : null;
    }

    String? pos(String? v) => (double.tryParse((v ?? '').trim()) ?? 0) > 0
        ? null
        : 'Enter a number above 0';
    final ok = await showDialog<bool>(
        context: c,
        builder: (_) => StatefulBuilder(builder: (ctx, setD) {
              final maxH = MediaQuery.of(ctx).size.height * 0.72;
              return AlertDialog(
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                titlePadding: const EdgeInsets.fromLTRB(26, 22, 26, 0),
                contentPadding: const EdgeInsets.fromLTRB(26, 16, 26, 8),
                actionsPadding: const EdgeInsets.fromLTRB(18, 4, 22, 18),
                title: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Add listing',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: ink)),
                      SizedBox(height: 4),
                      Text(
                          'Saved as Pending. Approve it from the list to publish.',
                          style: TextStyle(
                              color: muted,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w400)),
                    ]),
                content: SizedBox(
                  width: 600,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxH),
                    child: Form(
                      key: key,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(top: 2, bottom: 6),
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              formSection('Property details'),
                              TextFormField(
                                  controller: t,
                                  textInputAction: TextInputAction.next,
                                  decoration:
                                      const InputDecoration(labelText: 'Title'),
                                  validator: (v) => (v ?? '').trim().isEmpty
                                      ? 'Required'
                                      : null),
                              const SizedBox(height: 14),
                              DropdownButtonFormField<String>(
                                  initialValue: type,
                                  isExpanded: true,
                                  decoration:
                                      const InputDecoration(labelText: 'Type'),
                                  items: const [
                                    'Apartment',
                                    'Villa',
                                    'Office',
                                    'Land',
                                    'Commercial'
                                  ]
                                      .map((e) => DropdownMenuItem(
                                          value: e, child: Text(e)))
                                      .toList(),
                                  onChanged: (v) => setD(() {
                                        type = v ?? type;
                                      })),
                              const SizedBox(height: 14),
                              Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                        child: TextFormField(
                                            controller: pr,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                                labelText: 'Price',
                                                suffixText: 'EGP'),
                                            validator: pos)),
                                    const SizedBox(width: 16),
                                    Expanded(
                                        child: TextFormField(
                                            controller: ar,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                                labelText: 'Area',
                                                suffixText: 'm²'),
                                            validator: pos)),
                                  ]),
                              if (type != 'Land') ...[
                                const SizedBox(height: 14),
                                Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: TextFormField(
                                              controller: bd,
                                              keyboardType:
                                                  TextInputType.number,
                                              decoration: const InputDecoration(
                                                  labelText: 'Bedrooms'))),
                                      const SizedBox(width: 16),
                                      Expanded(
                                          child: TextFormField(
                                              controller: ba,
                                              keyboardType:
                                                  TextInputType.number,
                                              decoration: const InputDecoration(
                                                  labelText: 'Bathrooms'))),
                                    ]),
                              ],
                              const SizedBox(height: 14),
                              Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                        child: TextFormField(
                                            controller: city,
                                            decoration: const InputDecoration(
                                                labelText: 'City'),
                                            validator: (v) =>
                                                (v ?? '').trim().isEmpty
                                                    ? 'Required'
                                                    : null)),
                                    const SizedBox(width: 16),
                                    Expanded(
                                        child: TextFormField(
                                            controller: addr,
                                            decoration: const InputDecoration(
                                                labelText: 'Address'))),
                                  ]),
                              const SizedBox(height: 14),
                              TextFormField(
                                  controller: desc,
                                  maxLines: 3,
                                  decoration: const InputDecoration(
                                      labelText: 'Description',
                                      alignLabelWithHint: true)),
                              const SizedBox(height: 24),
                              formSection(
                                  'Installments (optional, seller terms)'),
                              Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                        child: TextFormField(
                                            controller: idown,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                                labelText: 'Down payment'),
                                            validator: inst)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: TextFormField(
                                            controller: imonths,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                                labelText: 'Months'),
                                            validator: inst)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: TextFormField(
                                            controller: itotal,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                                labelText: 'Total price'),
                                            validator: inst)),
                                  ]),
                              const SizedBox(height: 24),
                              formSection('Photos'),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      OutlinedButton.icon(
                                          onPressed: images.length >= 5
                                              ? null
                                              : () => pickImages(setD),
                                          icon: const Icon(
                                              Icons
                                                  .add_photo_alternate_outlined,
                                              size: 18),
                                          label: Text(
                                              'Photos (${images.length}/5)')),
                                      for (final im in images)
                                        ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            child: Image.network(im,
                                                width: 54,
                                                height: 54,
                                                fit: BoxFit.cover)),
                                    ]),
                              ),
                            ]),
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  FilledButton.icon(
                      onPressed: () {
                        if (key.currentState!.validate())
                          Navigator.pop(ctx, true);
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add listing')),
                ],
              );
            }));
    if (ok == true && c.mounted) {
      await guarded(c, () async {
        await Api.post('/api/properties/add', {
          'title': t.text.trim(),
          'propertyType': type,
          'price': double.parse(pr.text.trim()),
          'area': double.parse(ar.text.trim()),
          'bedrooms': int.tryParse(bd.text.trim()) ?? 0,
          'bathrooms': int.tryParse(ba.text.trim()) ?? 0,
          'city': city.text.trim(),
          'address': addr.text.trim(),
          'description': desc.text.trim(),
          'images': images,
          if (idown.text.trim().isNotEmpty) ...{
            'installmentDown': double.tryParse(idown.text.trim()),
            'installmentMonths': int.tryParse(imonths.text.trim()),
            'installmentTotal': double.tryParse(itotal.text.trim())
          }
        });
        await reload();
        if (c.mounted) snack(c, 'Listing added as Pending');
      });
    }
  }

  @override
  Widget build(BuildContext context) => Loader<List>(
        load: () async {
          final l = await Api.get('/api/properties/admin-all') as List;
          return pendingOnly
              ? l.where((p) => p['status'] == 'pending').toList()
              : l;
        },
        builder: (c, list, reload) =>
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: pageTitle(
                    pendingOnly ? 'Pending listings' : 'All listings',
                    '${list.length} listings')),
            FilledButton.icon(
                onPressed: () => _add(c, reload),
                icon: const Icon(Icons.add_home_work_rounded),
                label: const Text('Add listing')),
          ]),
          Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('Nothing here'))
                  : ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (c, i) {
                        final p = list[i] as Map;
                        final imgs = (p['images'] as List?) ?? [];
                        return HoverLift(
                            child: Card(
                                child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(children: [
                                      ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: SizedBox(
                                              width: 96,
                                              height: 72,
                                              child: imgs.isEmpty
                                                  ? Container(
                                                      color: tealTint,
                                                      child: const Icon(
                                                          Icons.image,
                                                          color: teal))
                                                  : Image.network(
                                                      '${imgs.first}',
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (_, __,
                                                              ___) =>
                                                          Container(
                                                              color: tealTint,
                                                              child: const Icon(
                                                                  Icons
                                                                      .broken_image,
                                                                  color:
                                                                      teal))))),
                                      const SizedBox(width: 14),
                                      Expanded(
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                            Text('${p['title']}',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16)),
                                            Text(
                                                '${p['propertyType']}  •  ${p['city']}  •  ${p['area']} m²  •  ${money(p['price'])}',
                                                style: const TextStyle(
                                                    color: Colors.black54)),
                                            Text(
                                                p['installmentMonths'] == null
                                                    ? 'Installments: not offered (cash only)'
                                                    : 'Installments (seller terms): down ${money(p['installmentDown'])}, ${p['installmentMonths']} months, total ${money(p['installmentTotal'])}',
                                                style: const TextStyle(
                                                    color: Colors.black54)),
                                            if (p['rejectReason'] != null)
                                              Text(
                                                  'Reason: ${p['rejectReason']}',
                                                  style: const TextStyle(
                                                      color: Colors.red,
                                                      fontSize: 12)),
                                          ])),
                                      statusChip('${p['status']}'),
                                      const SizedBox(width: 10),
                                      if (p['status'] != 'approved' &&
                                          p['status'] != 'sold')
                                        IconButton(
                                            tooltip: 'Approve',
                                            icon: const Icon(Icons.check_circle,
                                                color: Colors.green),
                                            onPressed: () =>
                                                guarded(c, () async {
                                                  await Api.post(
                                                      '/api/properties/update-status',
                                                      {
                                                        'propertyId': p['id'],
                                                        'status': 'approved'
                                                      });
                                                  await reload();
                                                })),
                                      if (p['status'] != 'rejected' &&
                                          p['status'] != 'sold')
                                        IconButton(
                                            tooltip: 'Reject',
                                            icon: const Icon(Icons.cancel,
                                                color: Colors.red),
                                            onPressed: () =>
                                                _reject(c, p, reload)),
                                      IconButton(
                                          tooltip: 'Delete',
                                          icon:
                                              const Icon(Icons.delete_outline),
                                          onPressed: () async {
                                            final ok = await showDialog<bool>(
                                                context: c,
                                                builder: (_) => AlertDialog(
                                                        title: const Text(
                                                            'Delete listing?'),
                                                        content: Text(
                                                            '${p['title']}'),
                                                        actions: [
                                                          TextButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                      c, false),
                                                              child: const Text(
                                                                  'Cancel')),
                                                          FilledButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                      c, true),
                                                              child: const Text(
                                                                  'Delete'))
                                                        ]));
                                            if (ok == true && c.mounted)
                                              await guarded(c, () async {
                                                await Api.delete(
                                                    '/api/property/${p['id']}');
                                                await reload();
                                              });
                                          }),
                                    ]))));
                      })),
        ]),
      );
}

class PurchasesPage extends StatelessWidget {
  const PurchasesPage({super.key});
  @override
  Widget build(BuildContext context) => Loader<List>(
        load: () async => await Api.get('/api/purchases') as List,
        builder: (c, list, reload) =>
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          pageTitle('Purchases',
              'Approving marks the property sold, records the sale and builds the installment schedule'),
          Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('No purchase requests'))
                  : ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (c, i) {
                        final p = list[i] as Map;
                        final inst = p['paymentMethod'] == 'installment';
                        return Card(
                            child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          title: Text(
                              '${p['propertyTitle']}  •  ${money(p['propertyPrice'])}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              '${p['buyerName']} • ${p['buyerPhone']} • ${p['buyerEmail']}\n' +
                                  (inst
                                      ? 'Installment: total ${money(p['installmentTotal'] ?? p['propertyPrice'])}, down ${money(p['downPayment'])}, ${p['installmentMonths']} months x ${money(p['monthlyAmount'])} (last installment absorbs rounding)'
                                      : 'Cash')),
                          isThreeLine: true,
                          trailing:
                              Row(mainAxisSize: MainAxisSize.min, children: [
                            statusChip('${p['status']}'),
                            if (p['hasIdImage'] == 1 || p['hasIdImage'] == true)
                              IconButton(
                                  icon: const Icon(Icons.badge_outlined),
                                  tooltip: 'View buyer ID (private)',
                                  onPressed: () => guarded(c, () async {
                                        final r = await Api.get(
                                                '/api/purchases/${p['id']}/id-image')
                                            as Map;
                                        final data = (r['image'] as String)
                                            .split(',')
                                            .last;
                                        if (!c.mounted) return;
                                        await showDialog(
                                            context: c,
                                            builder: (_) => AlertDialog(
                                                    title: const Text(
                                                        'Buyer ID (private, for request review only)'),
                                                    content: InteractiveViewer(child: Image.memory(base64Decode(data))),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(c),
                                                          child: const Text(
                                                              'Close'))
                                                    ]));
                                      })),
                            if (p['status'] == 'approved' && !inst)
                              ..._cashReceipt(c, p, reload),
                            if (p['status'] == 'pending') ...[
                              IconButton(
                                  icon: const Icon(Icons.check_circle,
                                      color: Colors.green),
                                  tooltip: 'Approve',
                                  onPressed: () => guarded(c, () async {
                                        await Api.post(
                                            '/api/purchases/${p['id']}/decision',
                                            {'action': 'approve'});
                                        await reload();
                                      })),
                              IconButton(
                                  icon: const Icon(Icons.cancel,
                                      color: Colors.red),
                                  tooltip: 'Reject',
                                  onPressed: () => guarded(c, () async {
                                        await Api.post(
                                            '/api/purchases/${p['id']}/decision',
                                            {'action': 'reject'});
                                        await reload();
                                      })),
                            ],
                          ]),
                        ));
                      })),
        ]),
      );
}

/// Cash receipt confirmation. Needs backend support: the purchase JSON must
/// carry `cashReceivedAt` (null until confirmed) and the server must accept
/// POST /api/purchases/{id}/cash-received. Until the backend returns that
/// field, only an info icon is shown and nothing is faked.
List<Widget> _cashReceipt(
    BuildContext c, Map p, Future<void> Function() reload) {
  if (!p.containsKey('cashReceivedAt')) {
    return [
      const Tooltip(
          message:
              'Cash receipt tracking is not available on this server yet (backend update needed)',
          child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.info_outline, size: 20, color: Colors.grey)))
    ];
  }
  if (p['cashReceivedAt'] != null) {
    return [
      Tooltip(
          message: 'Cash received ${p['cashReceivedAt']}',
          child: statusChip('cash received'))
    ];
  }
  return [
    TextButton.icon(
      icon: const Icon(Icons.payments_outlined, size: 18),
      label: const Text('Confirm cash received'),
      onPressed: () async {
        final ok = await showDialog<bool>(
            context: c,
            builder: (_) => AlertDialog(
                    title: const Text('Confirm cash received'),
                    content: Text(
                        'Confirm that the full amount (${money(p['propertyPrice'])}) was received for "${p['propertyTitle']}"?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('Yes, received')),
                    ]));
        if (ok == true && c.mounted) {
          await guarded(c, () async {
            await Api.post('/api/purchases/${p['id']}/cash-received');
            await reload();
          });
        }
      },
    )
  ];
}

class InstallmentsPage extends StatelessWidget {
  const InstallmentsPage({super.key});
  @override
  Widget build(BuildContext context) => Loader<List>(
        load: () async => await Api.get('/api/installments') as List,
        builder: (c, list, reload) =>
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          pageTitle('Installments',
              'Mark an installment paid after the money is received. The customer app schedules its reminders from this data.'),
          Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('No installment plans'))
                  : ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (c, i) {
                        final p = list[i] as Map;
                        final paid = p['paidMonths'] as int;
                        final total = p['months'] as int;
                        return Card(
                            child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        Expanded(
                                            child: Text(
                                                '${p['propertyName']}  •  ${p['customerName']}',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16))),
                                        statusChip('${p['status']}'),
                                        const SizedBox(width: 8),
                                        FilledButton.icon(
                                            onPressed: p['status'] ==
                                                    'completed'
                                                ? null
                                                : () => guarded(c, () async {
                                                      await Api.post(
                                                          '/api/installments/${p['id']}/pay');
                                                      await reload();
                                                    }),
                                            icon: const Icon(Icons.check),
                                            label: const Text('Mark next paid'),
                                            style: FilledButton.styleFrom(
                                                backgroundColor: teal)),
                                      ]),
                                      const SizedBox(height: 8),
                                      Text(
                                          '${money(p['monthlyAmount'])} / month  •  next due ${p['nextDueDate'] ?? '-'}  •  total ${money(p['totalPrice'])}, down ${money(p['downPayment'])}',
                                          style: const TextStyle(
                                              color: Colors.black54)),
                                      const SizedBox(height: 10),
                                      AnimatedProgress(
                                          total == 0 ? 0 : paid / total,
                                          height: 10),
                                      const SizedBox(height: 4),
                                      Text('$paid / $total paid'),
                                    ])));
                      })),
        ]),
      );
}

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});
  @override
  Widget build(BuildContext context) => Loader<List>(
        load: () async => await Api.get('/api/users') as List,
        builder: (c, list, reload) =>
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          pageTitle('Users', '${list.length} accounts'),
          Expanded(
              child: Card(
                  child: ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (c, i) {
                        final u = list[i] as Map;
                        return ListTile(
                          leading: CircleAvatar(
                              backgroundColor: tealTint,
                              child: Text(
                                  '${u['username']}'.isEmpty
                                      ? '?'
                                      : '${u['username']}'[0].toUpperCase(),
                                  style: const TextStyle(color: teal))),
                          title: Text('${u['username']}'),
                          subtitle:
                              Text('${u['email']}  •  ${u['phone'] ?? ''}'),
                          trailing:
                              Row(mainAxisSize: MainAxisSize.min, children: [
                            if (u['emailVerified'] == true)
                              const Tooltip(
                                  message: 'Email verified',
                                  child: Icon(Icons.verified, color: teal)),
                            const SizedBox(width: 8),
                            Text('${u['role']}'),
                            if (u['role'] != 'admin')
                              IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  tooltip: 'Delete user',
                                  onPressed: () => guarded(c, () async {
                                        await Api.delete(
                                            '/api/users/${u['id']}');
                                        await reload();
                                      })),
                          ]),
                        );
                      }))),
        ]),
      );
}

class FinancePage extends StatelessWidget {
  const FinancePage({super.key});
  @override
  Widget build(BuildContext context) => Loader<List>(
        load: () async {
          final f = await Api.get('/api/admin/finance');
          final sales = await Api.get('/api/sales');
          // The monthly series is the same endpoint the Sales report uses. If it
          // fails for any reason the chart is simply empty; the page still loads.
          List<Map> months = const [];
          try {
            final r = await Api.get(
                    '/api/admin/reports/sales?from=${ymMonthsAgo(5)}&to=${ymMonthsAgo(0)}')
                as Map;
            months = (r['rows'] as List).cast<Map>();
          } catch (_) {
            months = const [];
          }
          return [f, sales, months];
        },
        builder: (c, d, _) {
          final f = d[0];
          final sales = d[1] as List;
          final chrono = (d[2] as List).reversed.toList();
          final pts = [
            for (final m in chrono)
              ChartPoint(
                  monthShort('${m['month']}'), (m['salesValue'] as num?) ?? 0,
                  note: '${m['soldCount']} sold'),
          ];
          final change = chrono.isEmpty
              ? null
              : (chrono.last['salesValueChangePct'] as num?);
          return ListView(children: [
            pageTitle('Finance',
                'Commission rate in use: ${(f['commissionRate'] * 100).toStringAsFixed(1)}% (server setting)'),
            KpiGrid([
              Kpi('Total sales', money(f['totalSales']), Icons.payments_rounded,
                  teal, 0),
              Kpi('Commissions', money(f['totalCommissions']),
                  Icons.account_balance_rounded, navy, 1),
              Kpi('This month', money(f['monthCommissions']),
                  Icons.today_rounded, gold, 2),
              Kpi('Installments collected', money(f['installmentsCollected']),
                  Icons.savings_rounded, const Color(0xFF1E9E5A), 3),
              Kpi('Outstanding', money(f['installmentsOutstanding']),
                  Icons.hourglass_bottom_rounded, const Color(0xFFD98700), 4),
              Kpi('Overdue', money(f['installmentsOverdue']),
                  Icons.warning_amber_rounded, const Color(0xFFD93F3F), 5),
            ]),
            const SizedBox(height: 14),
            FadeSlideIn(
              delay: const Duration(milliseconds: 200),
              child: SalesChartCard(
                title: 'Company sales',
                subtitle: 'Sales value per month, last ${pts.length} months',
                points: pts,
                changePct: change,
                height: 230,
              ),
            ),
            const SizedBox(height: 14),
            FadeSlideIn(
              delay: const Duration(milliseconds: 300),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Sales',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ink)),
                        const SizedBox(height: 6),
                        if (sales.isEmpty)
                          const Padding(
                              padding: EdgeInsets.all(12),
                              child: Text('No sales yet',
                                  style: TextStyle(color: muted))),
                        for (final s in sales)
                          ListTile(
                            dense: true,
                            title: Text('${s['propertyTitle']}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(
                                '${s['buyer']} • ${s['paymentMethod']} • ${s['createdAt']}',
                                style: const TextStyle(
                                    fontSize: 12, color: muted)),
                            trailing: Text(
                                '${money(s['price'])}  (commission ${money(s['commissionAmount'])})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ),
                      ]),
                ),
              ),
            ),
          ]);
        },
      );
}

class MapPage extends StatelessWidget {
  const MapPage({super.key});
  @override
  Widget build(BuildContext context) => Loader<List>(
        load: () async => (await Api.get('/api/properties/admin-all') as List)
            .where((p) => p['latitude'] != null && p['longitude'] != null)
            .toList(),
        builder: (c, list, _) =>
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          pageTitle('Listings map',
              '${list.length} listings with a pin (OpenStreetMap, demo use)'),
          Expanded(
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: FlutterMap(
                      options: MapOptions(
                          initialCenter: list.isEmpty
                              ? const LatLng(30.0444, 31.2357)
                              : LatLng(
                                  (list.first['latitude'] as num).toDouble(),
                                  (list.first['longitude'] as num).toDouble()),
                          initialZoom: 6),
                      children: [
                        // OSM tile policy: standard tile URL, attribution, own user agent, no prefetch.
                        TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName:
                                'com.realestatemaven.admin/1.0'),
                        MarkerLayer(markers: [
                          for (final p in list)
                            Marker(
                                point: LatLng((p['latitude'] as num).toDouble(),
                                    (p['longitude'] as num).toDouble()),
                                width: 44,
                                height: 44,
                                alignment: Alignment.topCenter,
                                child: Tooltip(
                                    message: '${p['title']} (${p['status']})',
                                    child: GestureDetector(
                                        onTap: () => launchUrl(Uri.parse(
                                            'https://www.google.com/maps/search/?api=1&query=${p['latitude']},${p['longitude']}')),
                                        child: const Icon(Icons.location_on,
                                            color: Color(0xFFE53935),
                                            size: 44))))
                        ]),
                        const RichAttributionWidget(attributions: [
                          TextSourceAttribution('© OpenStreetMap contributors')
                        ]),
                      ]))),
        ]),
      );
}

Color _hex(String h, Color fb) {
  final m = RegExp(r'^#([0-9A-Fa-f]{6})$').firstMatch(h.trim());
  return m == null ? fb : Color(int.parse('FF${m.group(1)}', radix: 16));
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Future<dynamic> _f = Api.get('/api/admin/settings');
  final _rate = TextEditingController(),
      _pri = TextEditingController(),
      _acc = TextEditingController();
  bool _init = false, _busy = false;
  static const _presets = [
    '#0B2545',
    '#1A3C6E',
    '#0F4C5C',
    '#4A235A',
    '#1B5E20',
    '#13A89E',
    '#0E9F8E',
    '#E65100'
  ];

  void _fill(Map s) {
    _rate.text = ((s['commissionRate'] as num) * 100)
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'\.?0+$'), '');
    _pri.text = s['primaryColor'];
    _acc.text = s['accentColor'];
  }

  Future<void> _save() async {
    final pct = double.tryParse(_rate.text.trim().replaceAll(',', '.'));
    if (pct == null) {
      snack(context, 'Commission must be a number');
      return;
    }
    setState(() => _busy = true);
    try {
      final rate = (pct / 100);
      await Api.post('/api/admin/settings', {
        'commissionRate': double.parse(rate.toStringAsFixed(4)),
        'primaryColor': _pri.text.trim(),
        'accentColor': _acc.text.trim()
      });
      _init = false;
      setState(() {
        _f = Api.get('/api/admin/settings');
      });
      if (mounted)
        snack(context,
            'Saved. The mobile app applies it next time it opens or refreshes. Existing sales keep their old commission.');
    } catch (e) {
      if (mounted) snack(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _colorField(String label, TextEditingController c) => Row(children: [
        SizedBox(
            width: 160,
            child: TextField(
                controller: c,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                    labelText: label,
                    hintText: '#RRGGBB',
                    border: const OutlineInputBorder()))),
        const SizedBox(width: 12),
        Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: _hex(c.text, Colors.grey),
                borderRadius: BorderRadius.circular(10))),
        const SizedBox(width: 12),
        Expanded(
            child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in _presets)
            InkWell(
                onTap: () => setState(() => c.text = p),
                child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                        color: _hex(p, Colors.grey),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black12)))),
        ])),
      ]);

  @override
  Widget build(BuildContext context) => FutureBuilder<dynamic>(
        future: _f,
        builder: (c, s) {
          if (s.connectionState != ConnectionState.done)
            return const Center(child: CircularProgressIndicator());
          if (s.hasError)
            return Center(
                child: Text('${s.error}',
                    style: const TextStyle(color: Colors.red)));
          final d = s.data as Map;
          if (!_init) {
            _fill(d);
            _init = true;
          }
          final audit = d['audit'] as List;
          return ListView(children: [
            pageTitle('Settings',
                'Commission rate and the colors of the mobile app. Only admins can change these.'),
            if (d['commissionConfigured'] != true)
              Card(
                  color: const Color(0xFFFFF3E0),
                  child: const Padding(
                      padding: EdgeInsets.all(14),
                      child: Row(children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.orange),
                        SizedBox(width: 10),
                        Expanded(
                            child: Text(
                                'Commission not confirmed yet. Sales cannot be approved until you press Save with the commission rate you want (10% shown is only the old default).')),
                      ]))),
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Commission',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          const Text(
                              'Applies to NEW approved sales only. Past sales keep the rate they were recorded with. Allowed 0% to 30%.',
                              style: TextStyle(color: Colors.black54)),
                          const SizedBox(height: 12),
                          SizedBox(
                              width: 160,
                              child: TextField(
                                  controller: _rate,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                      labelText: 'Rate',
                                      suffixText: '%',
                                      border: OutlineInputBorder()))),
                          const SizedBox(height: 24),
                          const Text('Mobile app colors',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          const Text(
                              'Colors only (not layout). The primary color must be dark enough for white text. The app picks it up on open or refresh.',
                              style: TextStyle(color: Colors.black54)),
                          const SizedBox(height: 12),
                          _colorField('Primary', _pri),
                          const SizedBox(height: 12),
                          _colorField('Accent', _acc),
                          const SizedBox(height: 12),
                          Container(
                              height: 48,
                              width: 360,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: _hex(_pri.text, navy),
                                  borderRadius: BorderRadius.circular(12)),
                              child: Text('Preview',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                            color: _hex(_acc.text, teal),
                                            blurRadius: 0,
                                            offset: const Offset(0, 0))
                                      ]))),
                          const SizedBox(height: 20),
                          FilledButton.icon(
                              onPressed: _busy ? null : _save,
                              icon: const Icon(Icons.save_rounded),
                              label:
                                  Text(_busy ? 'Saving...' : 'Save settings')),
                        ]))),
            const SizedBox(height: 16),
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Change history',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          if (audit.isEmpty)
                            const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text(
                                    'No changes yet. Initial values are defaults, not an admin decision.',
                                    style: TextStyle(color: Colors.black54))),
                          for (final a in audit)
                            ListTile(
                                dense: true,
                                title: Text(
                                    '${a['setting']}: ${a['oldValue']} to ${a['newValue']}'),
                                subtitle:
                                    Text('${a['admin']}  ${a['createdAt']}')),
                        ]))),
          ]);
        },
      );
}

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});
  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  late final List<String> _months;
  late String _from, _to;
  Future<Map>? _f;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _months = [
      for (var k = 0; k < 24; k++)
        () {
          final d = DateTime(n.year, n.month - k, 1);
          return '${d.year}-${d.month.toString().padLeft(2, '0')}';
        }()
    ];
    _to = _months.first;
    _from = _months[5];
    _load();
  }

  void _load() => setState(() {
        _f = Api.get('/api/admin/reports/sales?from=$_from&to=$_to')
            .then((v) => v as Map);
      });

  Future<void> _export() async {
    final r = await Api.get('/api/admin/reports/sales-xlsx?from=$_from&to=$_to')
        as Map;
    final bytes = base64Decode(r['base64'] as String);
    final blob = html.Blob([bytes],
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final a = html.AnchorElement(href: url)..download = r['filename'] as String;
    a.click();
    html.Url.revokeObjectUrl(url);
  }

  String _pct(dynamic v) =>
      v == null ? '-' : '${(v as num) > 0 ? '+' : ''}${v.toStringAsFixed(1)}%';

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      pageTitle('Sales report',
          'Monthly sold properties and sales value. Sales value is not the same as cash collected from installments.'),
      Row(children: [
        const Text('From '),
        const SizedBox(width: 8),
        DropdownButton<String>(
            value: _from,
            items: [
              for (final m in _months.reversed)
                DropdownMenuItem(value: m, child: Text(m))
            ],
            onChanged: (v) {
              _from = v!;
              if (_from.compareTo(_to) > 0) _to = _from;
              _load();
            }),
        const SizedBox(width: 24),
        const Text('To '),
        const SizedBox(width: 8),
        DropdownButton<String>(
            value: _to,
            items: [
              for (final m in _months.reversed)
                DropdownMenuItem(value: m, child: Text(m))
            ],
            onChanged: (v) {
              _to = v!;
              if (_from.compareTo(_to) > 0) _from = _to;
              _load();
            }),
        const Spacer(),
        FilledButton.icon(
            onPressed: () => guarded(context, _export),
            icon: const Icon(Icons.download_rounded),
            label: const Text('Export Excel (printable)')),
      ]),
      const SizedBox(height: 16),
      Expanded(
          child: FutureBuilder<Map>(
              future: _f,
              builder: (c, snap) {
                if (!snap.hasData)
                  return snap.hasError
                      ? Center(child: Text('${snap.error}'))
                      : const Center(child: CircularProgressIndicator());
                final rows = (snap.data!['rows'] as List).cast<Map>();
                final t = snap.data!['totals'] as Map;
                final chrono = rows.reversed.toList();
                final pts = [
                  for (final r in chrono)
                    ChartPoint(monthShort('${r['month']}'),
                        (r['salesValue'] as num?) ?? 0,
                        note: '${r['soldCount']} sold'),
                ];
                final lastChange = chrono.isEmpty
                    ? null
                    : (chrono.last['salesValueChangePct'] as num?);
                return SingleChildScrollView(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      SalesChartCard(
                        title: 'Sales value by month',
                        subtitle: '$_from to $_to',
                        points: pts,
                        changePct: lastChange,
                        height: 220,
                      ),
                      const SizedBox(height: 16),
                      Card(
                          child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: DataTable(
                                            columnSpacing: 24,
                                            columns: const [
                                              DataColumn(label: Text('Month')),
                                              DataColumn(
                                                  label:
                                                      Text('Properties sold'),
                                                  numeric: true),
                                              DataColumn(
                                                  label: Text('Sales value'),
                                                  numeric: true),
                                              DataColumn(
                                                  label: Text(
                                                      'Change vs prev. month'),
                                                  numeric: true),
                                              DataColumn(
                                                  label: Text('Commission'),
                                                  numeric: true),
                                              DataColumn(
                                                  label: Text(
                                                      'Installment cash collected'),
                                                  numeric: true)
                                            ],
                                            rows: [
                                              for (final r in rows.reversed)
                                                DataRow(cells: [
                                                  DataCell(
                                                      Text('${r['month']}')),
                                                  DataCell(Text(
                                                      '${r['soldCount']}')),
                                                  DataCell(Text(
                                                      money(r['salesValue']))),
                                                  DataCell(Text(_pct(r[
                                                      'salesValueChangePct']))),
                                                  DataCell(Text(
                                                      money(r['commission']))),
                                                  DataCell(Text(money(r[
                                                      'installmentCollected'])))
                                                ]),
                                              DataRow(cells: [
                                                const DataCell(Text('Total',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold))),
                                                DataCell(Text(
                                                    '${t['soldCount']}',
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold))),
                                                DataCell(Text(
                                                    money(t['salesValue']),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold))),
                                                const DataCell(Text('')),
                                                DataCell(Text(
                                                    money(t['commission']),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold))),
                                                DataCell(Text(
                                                    money(t[
                                                        'installmentCollected']),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold)))
                                              ]),
                                            ])),
                                    const SizedBox(height: 12),
                                    Text('${snap.data!['note']}',
                                        style: const TextStyle(
                                            color: muted, fontSize: 12)),
                                  ]))),
                    ]));
              })),
    ]);
  }
}
