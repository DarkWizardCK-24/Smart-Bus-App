import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/place.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Opens a type-ahead picker for a stop or city.
Future<Place?> pickPlace(BuildContext context, {required String title}) {
  return showModalBottomSheet<Place>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.9,
      child: _StopPicker(title: title),
    ),
  );
}

class _StopPicker extends ConsumerStatefulWidget {
  const _StopPicker({required this.title});
  final String title;

  @override
  ConsumerState<_StopPicker> createState() => _StopPickerState();
}

class _StopPickerState extends ConsumerState<_StopPicker> {
  final _controller = TextEditingController();
  Timer? _debounce;
  StopSearchResult _result = const StopSearchResult();
  bool _loading = false;
  String? _error;
  int _seq = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 280), () => _search(q));
  }

  Future<void> _search(String q) async {
    final query = q.trim();
    if (query.length < 2) {
      setState(() {
        _result = const StopSearchResult();
        _error = null;
      });
      return;
    }
    final seq = ++_seq;
    setState(() => _loading = true);
    try {
      final r = await ref.read(catalogRepositoryProvider).searchStops(query);
      if (!mounted || seq != _seq) return;
      setState(() {
        _result = r;
        _error = null;
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() => _error = ApiException.from(e).message);
    } finally {
      if (mounted && seq == _seq) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final q = _controller.text.trim();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            child: Text(widget.title, style: t.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.all(Space.md),
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Type a city or bus stop',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _loading
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: _error != null
                ? Center(child: Text(_error!, style: t.bodyMedium?.copyWith(color: AppColors.error)))
                : q.length < 2
                    ? Center(
                        child: Text('Type at least 2 letters',
                            style: t.bodyMedium?.copyWith(color: AppColors.textMuted)),
                      )
                    : (!_loading && _result.cities.isEmpty && _result.stops.isEmpty)
                        ? Center(
                            child: Text('No stops or cities match "$q"',
                                style: t.bodyMedium?.copyWith(color: AppColors.textMuted)),
                          )
                        : ListView(
                            children: [
                              for (final city in _result.cities)
                                ListTile(
                                  leading: const _LeadIcon(Icons.location_city_rounded),
                                  title: Text(city, style: t.titleSmall),
                                  subtitle: const Text('City · all stops'),
                                  onTap: () => Navigator.pop(context, Place.city(city)),
                                ),
                              for (final s in _result.stops)
                                ListTile(
                                  leading: const _LeadIcon(Icons.signpost_outlined),
                                  title: Text(s.name, style: t.titleSmall),
                                  subtitle: Text([s.city, if (s.served == false) 'no buses yet'].join(' · ')),
                                  onTap: () => Navigator.pop(context, Place.stop(s)),
                                ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }
}

class _LeadIcon extends StatelessWidget {
  const _LeadIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: AppColors.softBlue, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: AppColors.royal, size: 20),
      );
}
