import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/screens/bus/widgets/bus_results.dart';
import 'package:smartbus/ui/screens/bus/widgets/bus_search_panel.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

class BusNumberScreen extends ConsumerStatefulWidget {
  const BusNumberScreen({super.key, this.initialQuery});
  final String? initialQuery;

  @override
  ConsumerState<BusNumberScreen> createState() => _BusNumberScreenState();
}

class _BusNumberScreenState extends ConsumerState<BusNumberScreen> {
  late final _controller = TextEditingController(text: widget.initialQuery ?? '');
  DateTime _date = Fmt.todayIst();
  Future<List<BusWithTrips>>? _future;

  @override
  void initState() {
    super.initState();
    if ((widget.initialQuery ?? '').trim().length >= 2) _search();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    final q = _controller.text.trim();
    if (q.length < 2) {
      AppToast.info(context, 'Type at least 2 letters or digits of the bus number.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _future = ref.read(catalogRepositoryProvider).busesByNumber(q, date: Fmt.ymd(_date));
    });
  }

  Future<void> _pickDate() async {
    final today = Fmt.todayIst();
    final horizon = ref.read(configProvider).horizonDays;
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: today,
      lastDate: today.add(Duration(days: horizon > 0 ? horizon - 1 : 0)),
    );
    if (d != null) {
      setState(() => _date = d);
      if (_future != null) _search();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search by bus number')),
      body: Column(
        children: [
          BusSearchPanel(
            controller: _controller,
            date: _date,
            autofocus: widget.initialQuery == null,
            onSearch: _search,
            onPickDate: _pickDate,
          ),
          Expanded(child: BusResults(future: _future, onRetry: _search)),
        ],
      ),
    );
  }
}
