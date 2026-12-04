import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/app_store.dart';
import '../../core/app_theme.dart';
import '../../core/calculations.dart';
import '../../core/commodity_assets.dart';
import '../../core/widgets.dart';

class SeasonListScreen extends StatelessWidget {
  const SeasonListScreen({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Sổ mùa vụ'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: FilledButton.tonalIcon(
            onPressed: () => _openSeasonForm(context, store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Thêm vụ'),
          ),
        ),
      ],
    ),
    body: AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final active = store.seasons
            .where((season) => season.phase != 'Đã xong')
            .toList();
        final completed = store.seasons.length - active.length;
        return ScreenBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const IconTile(Icons.eco_rounded, size: 43),
                          const SizedBox(width: 11),
                          const Expanded(
                            child: Text(
                              'Tổng quan sản xuất',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          if (enableDemoData) const DemoBadge(text: 'Mẫu'),
                        ],
                      ),
                      const SizedBox(height: 17),
                      Row(
                        children: [
                          _OverviewNumber(
                            value: '${active.length}',
                            label: 'Vụ đang làm',
                          ),
                          _OverviewNumber(
                            value: '$completed',
                            label: 'Vụ đã xong',
                          ),
                          _OverviewNumber(
                            value: active.isEmpty ? '—' : '${active.length} ha',
                            label: 'Diện tích',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    '${store.seasons.length} mùa vụ',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    tooltip: 'Bộ lọc',
                    icon: const Icon(Icons.filter_list_rounded),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'all', child: Text('Tất cả mùa vụ')),
                      PopupMenuItem(
                        value: 'active',
                        child: Text('Đang sản xuất'),
                      ),
                      PopupMenuItem(
                        value: 'done',
                        child: Text('Đã hoàn thành'),
                      ),
                    ],
                    onSelected: (_) {},
                  ),
                ],
              ),
              if (store.seasons.isEmpty)
                Card(
                  child: Column(
                    children: [
                      const EmptyState(
                        title: 'Chưa có mùa vụ nào',
                        message: 'Thêm vườn hoặc mùa vụ đầu tiên để bắt đầu lưu nhật ký và chi phí.',
                        icon: Icons.grass_outlined,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                        child: FilledActionButton(
                          label: 'Thêm mùa vụ',
                          icon: Icons.add_rounded,
                          onPressed: () => _openSeasonForm(context, store),
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final season in store.seasons) ...[
                  _SeasonCard(season: season, store: store),
                  const SizedBox(height: 11),
                ],
              const SectionTitle('Quản lý mùa vụ'),
              Card(
                child: Column(
                  children: [
                    _SeasonMenuRow(
                      icon: Icons.menu_book_outlined,
                      title: 'Nhật ký canh tác',
                      subtitle: 'Hoạt động, ảnh và ghi chú',
                      onTap: () => _openFirstSeason(context, store, 'diary'),
                    ),
                    const Divider(height: 1, indent: 55),
                    _SeasonMenuRow(
                      icon: Icons.event_available_outlined,
                      title: 'Lịch công việc',
                      subtitle: 'Việc cần làm và nhắc lịch',
                      onTap: () => _openFirstSeason(context, store, 'task'),
                    ),
                    const Divider(height: 1, indent: 55),
                    _SeasonMenuRow(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Chi phí và báo cáo',
                      subtitle: 'Theo dõi khoản chi, doanh thu, lợi nhuận',
                      onTap: () => _openFirstSeason(context, store, 'expense'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _OverviewNumber extends StatelessWidget {
  const _OverviewNumber({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 21,
            color: AppColors.green,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
      ],
    ),
  );
}

class _SeasonCard extends StatelessWidget {
  const _SeasonCard({required this.season, required this.store});
  final Season season;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final totalDays = season.harvestAt.difference(season.sowingAt).inDays;
    final elapsed = DateTime.now()
        .difference(season.sowingAt)
        .inDays
        .clamp(0, totalDays);
    final progress = totalDays <= 0 ? 0.0 : elapsed / totalDays;
    final daysLeft = season.harvestAt.difference(DateTime.now()).inDays;
    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SeasonDetailScreen(store: store, season: season),
        ),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CommodityImage(
                    name: season.crop,
                    fallbackIcon: _cropIcon(season.crop),
                    size: 47,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          season.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${season.crop} • ${season.region}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.muted,
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Wrap(
                spacing: 7,
                children: [
                  _StatusPill(season.phase),
                  Text(
                    '${formatNumber(season.area)} ${season.areaUnit}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Dự kiến ${formatNumber(season.expectedKg)} kg',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Text(
                    daysLeft >= 0 ? 'Còn $daysLeft ngày' : 'Đã qua dự kiến',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  color: AppColors.freshGreen,
                  backgroundColor: AppColors.softGreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Gieo trồng ${formatDate(season.sowingAt)}  •  Thu hoạch ${formatDate(season.harvestAt)}',
                style: const TextStyle(fontSize: 10, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: label == 'Đã xong' ? AppColors.softGreen : AppColors.lightGold,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: label == 'Đã xong' ? AppColors.green : AppColors.darkGold,
      ),
    ),
  );
}

class _SeasonMenuRow extends StatelessWidget {
  const _SeasonMenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: Icon(icon, color: AppColors.green),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
    trailing: const Icon(Icons.chevron_right_rounded),
  );
}

void _openFirstSeason(BuildContext context, AppStore store, String action) {
  if (store.seasons.isEmpty) {
    _openSeasonForm(context, store);
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SeasonDetailScreen(
        store: store,
        season: store.seasons.first,
        initialAction: action,
      ),
    ),
  );
}

Future<void> _openSeasonForm(
  BuildContext context,
  AppStore store, {
  Season? season,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SeasonFormSheet(store: store, season: season),
  );
}

class _SeasonFormSheet extends StatefulWidget {
  const _SeasonFormSheet({required this.store, this.season});
  final AppStore store;
  final Season? season;
  @override
  State<_SeasonFormSheet> createState() => _SeasonFormSheetState();
}

class _SeasonFormSheetState extends State<_SeasonFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _area = TextEditingController();
  final _expected = TextEditingController();
  String _crop = 'Cà phê Robusta';
  String _region = 'Đắk Lắk';
  DateTime _sowing = DateTime.now();
  DateTime _harvest = DateTime.now().add(const Duration(days: 210));

  @override
  void initState() {
    super.initState();
    final season = widget.season;
    if (season == null) return;
    _name.text = season.name;
    _area.text = season.area.toString();
    _expected.text = season.expectedKg.toString();
    _crop = season.crop;
    _region = season.region;
    _sowing = season.sowingAt;
    _harvest = season.harvestAt;
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _expected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      4,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 22,
    ),
    child: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.season == null ? 'Thêm mùa vụ' : 'Chỉnh sửa mùa vụ',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            const Text(
              'Thông tin được lưu trên thiết bị của bạn.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              initialValue: _crop,
              decoration: const InputDecoration(labelText: 'Loại nông sản *'),
              items:
                  const [
                        'Cà phê Robusta',
                        'Cà phê Arabica',
                        'Hồ tiêu',
                        'Lúa',
                        'Sầu riêng',
                        'Cao su',
                        'Khác',
                      ]
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _crop = value;
                    if (_name.text.isEmpty) {
                      _name.text = '$value ${DateTime.now().year}';
                    }
                  });
                }
              },
            ),
            const SizedBox(height: 11),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Tên mùa vụ *',
                hintText: 'Ví dụ: Vụ cà phê 2026',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nhập tên mùa vụ'
                  : null,
            ),
            const SizedBox(height: 11),
            DropdownButtonFormField<String>(
              initialValue: _region,
              decoration: const InputDecoration(
                labelText: 'Địa điểm / khu vực',
              ),
              items:
                  const [
                        'Đắk Lắk',
                        'Gia Lai',
                        'Lâm Đồng',
                        'Đồng Nai',
                        'Cần Thơ',
                        'Khác',
                      ]
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
              onChanged: (value) => setState(() => _region = value ?? _region),
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: _DateField(
                    label: 'Ngày bắt đầu',
                    value: _sowing,
                    onPick: (date) => setState(() => _sowing = date),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _DateField(
                    label: 'Ngày thu hoạch',
                    value: _harvest,
                    onPick: (date) => setState(() => _harvest = date),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _area,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Diện tích *',
                      suffixText: 'ha',
                    ),
                    validator: _positiveNumber,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: TextFormField(
                    controller: _expected,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Sản lượng dự kiến',
                      suffixText: 'kg',
                    ),
                    validator: _nonNegativeNumber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 17),
            FilledActionButton(
              label: widget.season == null ? 'Lưu mùa vụ' : 'Lưu thay đổi',
              icon: Icons.download_done_rounded,
              onPressed: _save,
            ),
          ],
        ),
      ),
    ),
  );

  String? _positiveNumber(String? value) {
    final parsed = double.tryParse((value ?? '').replaceAll(',', '.'));
    return parsed == null || parsed <= 0 ? 'Nhập số lớn hơn 0' : null;
  }

  String? _nonNegativeNumber(String? value) {
    if ((value ?? '').isEmpty) return null;
    final parsed = double.tryParse(value!.replaceAll(',', '.'));
    return parsed == null || parsed < 0 ? 'Số liệu chưa hợp lệ' : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_harvest.isAfter(_sowing)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ngày thu hoạch cần sau ngày bắt đầu.')),
      );
      return;
    }
    final oldSeason = widget.season;
    final updated = Season(
      id: oldSeason?.id,
      name: _name.text.trim().isEmpty
          ? '${_crop.split(' ').first} ${DateTime.now().year}'
          : _name.text.trim(),
      crop: _crop,
      region: _region,
      area: double.parse(_area.text.replaceAll(',', '.')),
      sowingAt: _sowing,
      harvestAt: _harvest,
      phase: oldSeason?.phase ?? 'Đang sản xuất',
      expectedKg: double.tryParse(_expected.text.replaceAll(',', '.')) ?? 0,
    );
    if (oldSeason == null) {
      await widget.store.addSeason(updated);
    } else {
      await widget.store.updateSeason(updated);
    }
    if (mounted) {
      Navigator.pop(context);
    }
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onPick,
  });
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onPick;
  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: value,
        firstDate: DateTime(2020),
        lastDate: DateTime(2040),
        helpText: label,
      );
      if (picked != null) onPick(picked);
    },
    style: OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      alignment: Alignment.centerLeft,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Icon(Icons.calendar_month_outlined, size: 16),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                formatDate(value),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class SeasonDetailScreen extends StatefulWidget {
  const SeasonDetailScreen({
    super.key,
    required this.store,
    required this.season,
    this.initialAction,
  });
  final AppStore store;
  final Season season;
  final String? initialAction;
  @override
  State<SeasonDetailScreen> createState() => _SeasonDetailScreenState();
}

class _SeasonDetailScreenState extends State<SeasonDetailScreen> {
  String _section = 'Tổng quan';
  bool _didRunInitialAction = false;
  static const _sections = [
    'Tổng quan',
    'Nhật ký',
    'Chi phí',
    'Thu hoạch',
    'Bán hàng',
    'Tồn kho',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didRunInitialAction && widget.initialAction != null) {
      _didRunInitialAction = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final action = widget.initialAction!;
        final types = {
          'diary': 'Nhật ký',
          'task': 'Lịch việc',
          'expense': 'Chi phí',
        };
        if (types.containsKey(action)) {
          setState(() => _section = types[action]!);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Chi tiết mùa vụ'),
      actions: [
        IconButton(
          tooltip: 'Chỉnh sửa mùa vụ',
          onPressed: () =>
              _openSeasonForm(context, widget.store, season: widget.season),
          icon: const Icon(Icons.edit_outlined),
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'report') setState(() => _section = 'Báo cáo');
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'report', child: Text('Báo cáo mùa vụ')),
          ],
        ),
      ],
    ),
    body: AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) => FutureBuilder<List<FarmRecord>>(
        future: widget.store.recordsFor(widget.season.id!),
        builder: (context, snapshot) {
          final records = snapshot.data ?? const <FarmRecord>[];
          final expenses = records
              .where((r) => r.type == 'expense')
              .fold<double>(0, (sum, r) => sum + r.amount);
          final sales = records
              .where((r) => r.type == 'sale')
              .fold<double>(0, (sum, r) => sum + r.amount);
          final harvest = records
              .where((r) => r.type == 'harvest')
              .fold<double>(0, (sum, r) => sum + r.quantity);
          final sold = records
              .where((r) => r.type == 'sale')
              .fold<double>(0, (sum, r) => sum + r.quantity);
          return ScreenBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SeasonHero(season: widget.season),
                const SizedBox(height: 11),
                _SeasonTimeline(season: widget.season),
                const SizedBox(height: 12),
                _ProgressCard(season: widget.season, harvested: harvest),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = (constraints.maxWidth - 8) / 2;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: width,
                          child: MetricCard(
                            label: 'Sản lượng dự kiến',
                            value:
                                '${formatNumber(widget.season.expectedKg)} kg',
                            icon: Icons.grass_rounded,
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: MetricCard(
                            label: 'Đã thu hoạch',
                            value: '${formatNumber(harvest)} kg',
                            icon: Icons.shopping_basket_outlined,
                            tint: AppColors.lightGold,
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: MetricCard(
                            label: 'Tổng chi phí',
                            value: formatVnd(expenses),
                            icon: Icons.savings_outlined,
                            tint: AppColors.lightGold,
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: MetricCard(
                            label: 'Doanh thu bán',
                            value: formatVnd(sales),
                            icon: Icons.point_of_sale_outlined,
                          ),
                        ),
                        SizedBox(
                          width: constraints.maxWidth,
                          child: MetricCard(
                            label: 'Lợi nhuận thực nhận',
                            value: formatVnd(sales - expenses),
                            icon: Icons.trending_up_rounded,
                            valueColor: sales - expenses >= 0
                                ? AppColors.positive
                                : AppColors.negative,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SectionTitle('Ghi nhanh'),
                _QuickRecordActions(onSelect: _startRecord),
                const SectionTitle('Nội dung mùa vụ'),
                SizedBox(
                  height: 43,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount:
                        _sections.length +
                        (_sections.contains('Lịch việc') ? 1 : 2),
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final sections = [
                        ..._sections,
                        if (!_sections.contains('Lịch việc')) 'Lịch việc',
                        'Báo cáo',
                      ];
                      final label = sections[index];
                      return ChoiceChip(
                        label: Text(label),
                        selected: _section == label,
                        onSelected: (_) => setState(() => _section = label),
                      );
                    },
                  ),
                ),
                if (_section == 'Báo cáo')
                  _SeasonReport(records: records, costs: expenses, sales: sales)
                else if (_section == 'Tồn kho')
                  _InventoryCard(harvested: harvest, sold: sold)
                else if (_section == 'Lịch việc')
                  _RecordList(
                    records: records.where((r) => r.type == 'task').toList(),
                    store: widget.store,
                    emptyTitle: 'Chưa có lịch việc',
                    emptyMessage:
                        'Thêm việc cần làm để theo dõi công việc sắp tới.',
                    onTap: _viewRecord,
                  )
                else
                  _RecordList(
                    records: records
                        .where(
                          (r) => switch (_section) {
                            'Nhật ký' => r.type == 'diary',
                            'Chi phí' => r.type == 'expense',
                            'Thu hoạch' => r.type == 'harvest',
                            'Bán hàng' => r.type == 'sale',
                            _ => true,
                          },
                        )
                        .toList(),
                    store: widget.store,
                    emptyTitle: switch (_section) {
                      'Nhật ký' => 'Chưa có nhật ký',
                      'Chi phí' => 'Chưa ghi chi phí',
                      'Thu hoạch' => 'Chưa có bản ghi thu hoạch',
                      'Bán hàng' => 'Chưa ghi nhận bán hàng',
                      _ => 'Chưa có hoạt động',
                    },
                    emptyMessage:
                        'Các nội dung được lưu cục bộ trên thiết bị của bạn.',
                    onTap: _viewRecord,
                  ),
              ],
            ),
          );
        },
      ),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 7, 16, 10),
        child: FilledActionButton(
          label: _section == 'Nhật ký'
              ? 'Thêm nhật ký'
              : _section == 'Chi phí'
              ? 'Thêm chi phí'
              : _section == 'Thu hoạch'
              ? 'Ghi thu hoạch'
              : _section == 'Bán hàng'
              ? 'Ghi bán hàng'
              : _section == 'Lịch việc'
              ? 'Thêm việc cần làm'
              : 'Thêm ghi chép',
          icon: Icons.add_rounded,
          onPressed: () => _startRecord(_recordTypeForSection()),
        ),
      ),
    ),
  );

  String _recordTypeForSection() => switch (_section) {
    'Nhật ký' => 'diary',
    'Chi phí' => 'expense',
    'Thu hoạch' => 'harvest',
    'Bán hàng' => 'sale',
    'Lịch việc' => 'task',
    _ => 'diary',
  };

  Future<void> _startRecord(String type) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RecordFormSheet(
        store: widget.store,
        season: widget.season,
        type: type,
      ),
    );
  }

  void _viewRecord(FarmRecord record) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => _RecordDetailSheet(
      record: record,
      onDelete: record.id == null
          ? null
          : () async {
              await widget.store.removeRecord(record.id!);
              if (context.mounted) Navigator.pop(context);
            },
    ),
  );
}

class _SeasonHero extends StatelessWidget {
  const _SeasonHero({required this.season});
  final Season season;

  @override
  Widget build(BuildContext context) {
    final background = CommodityAssets.seasonBackgroundPath(season.crop);
    return Container(
      height: 150,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            background ?? 'assets/backgrounds/onboarding-coffee.png',
            fit: BoxFit.cover,
            alignment: const Alignment(0, .87),
            errorBuilder: (context, error, stackTrace) => Image.asset(
              'assets/backgrounds/onboarding-coffee.png',
              fit: BoxFit.cover,
              alignment: const Alignment(0, .87),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  AppColors.darkGreen.withValues(alpha: .86),
                  AppColors.darkGreen.withValues(alpha: .38),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  season.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${season.crop}  •  ${season.region}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    const Icon(
                      Icons.grass_rounded,
                      color: Color(0xFFC6F08D),
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    _StatusPill(season.phase),
                    const SizedBox(width: 8),
                    Text(
                      'Diện tích ${formatNumber(season.area)} ${season.areaUnit}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (enableDemoData)
            const Positioned(right: 11, top: 11, child: DemoBadge(text: 'Mẫu')),
        ],
      ),
    );
  }
}

class _SeasonTimeline extends StatelessWidget {
  const _SeasonTimeline({required this.season});
  final Season season;
  @override
  Widget build(BuildContext context) {
    final days = season.harvestAt.difference(DateTime.now()).inDays;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 9),
        child: Row(
          children: [
            _TimelineCell(
              icon: Icons.event_available_outlined,
              label: 'Bắt đầu',
              value: formatDate(season.sowingAt),
            ),
            const _VerticalDivider(),
            _TimelineCell(
              icon: Icons.calendar_month_outlined,
              label: 'Thu hoạch',
              value: formatDate(season.harvestAt),
            ),
            const _VerticalDivider(),
            _TimelineCell(
              icon: Icons.timelapse_rounded,
              label: 'Còn lại',
              value: days >= 0 ? '$days ngày' : 'Đã qua',
            ),
          ],
        ),
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();
  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 45,
    color: AppColors.border,
    margin: const EdgeInsets.symmetric(horizontal: 4),
  );
}

class _TimelineCell extends StatelessWidget {
  const _TimelineCell({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Icon(icon, size: 20, color: AppColors.green),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.muted),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.season, required this.harvested});
  final Season season;
  final double harvested;
  @override
  Widget build(BuildContext context) {
    final percent = season.expectedKg == 0
        ? 0.0
        : (harvested / season.expectedKg).clamp(0.0, 1.0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Tiến độ thu hoạch',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  '${(percent * 100).round()}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: LinearProgressIndicator(
                value: percent,
                minHeight: 9,
                color: AppColors.freshGreen,
                backgroundColor: AppColors.softGreen,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              '${formatNumber(harvested)} / ${formatNumber(season.expectedKg)} kg đã thu hoạch',
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickRecordActions extends StatelessWidget {
  const _QuickRecordActions({required this.onSelect});
  final ValueChanged<String> onSelect;
  static const _actions = [
    ('Chi phí', Icons.savings_outlined, 'expense'),
    ('Thu hoạch', Icons.shopping_basket_outlined, 'harvest'),
    ('Bán hàng', Icons.point_of_sale_outlined, 'sale'),
    ('Nhật ký', Icons.menu_book_outlined, 'diary'),
    ('Lịch việc', Icons.event_note_outlined, 'task'),
  ];
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final action in _actions)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: () => onSelect(action.$3),
              borderRadius: BorderRadius.circular(14),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 2,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        action.$2,
                        color: action.$3 == 'expense'
                            ? AppColors.darkGold
                            : AppColors.green,
                        size: 22,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        action.$1,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _RecordList extends StatelessWidget {
  const _RecordList({
    required this.records,
    required this.store,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onTap,
  });
  final List<FarmRecord> records;
  final AppStore store;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<FarmRecord> onTap;
  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return Card(
        child: EmptyState(
          title: emptyTitle,
          message: emptyMessage,
          icon: Icons.book_outlined,
        ),
      );
    }
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < records.length; i++) ...[
            ListTile(
              onTap: () => onTap(records[i]),
              leading: IconTile(
                _recordIcon(records[i].type),
                size: 40,
                background: records[i].type == 'expense'
                    ? AppColors.lightGold
                    : AppColors.softGreen,
                color: records[i].type == 'expense'
                    ? AppColors.darkGold
                    : AppColors.green,
              ),
              title: Text(
                records[i].title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(
                '${records[i].category} • ${formatDate(records[i].occurredAt)}',
                style: const TextStyle(fontSize: 10),
              ),
              trailing: records[i].amount > 0
                  ? Text(
                      '${records[i].type == 'expense' ? '−' : '+'}${formatVnd(records[i].amount)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: records[i].type == 'expense'
                            ? AppColors.negative
                            : AppColors.positive,
                      ),
                    )
                  : records[i].quantity > 0
                  ? Text(
                      '${formatNumber(records[i].quantity)} ${records[i].unit}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    )
                  : const Icon(Icons.chevron_right_rounded),
            ),
            if (i != records.length - 1) const Divider(height: 1, indent: 59),
          ],
        ],
      ),
    );
  }
}

class _RecordFormSheet extends StatefulWidget {
  const _RecordFormSheet({
    required this.store,
    required this.season,
    required this.type,
  });
  final AppStore store;
  final Season season;
  final String type;
  @override
  State<_RecordFormSheet> createState() => _RecordFormSheetState();
}

class _RecordFormSheetState extends State<_RecordFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _category = TextEditingController();
  final _details = TextEditingController();
  final _amount = TextEditingController();
  final _quantity = TextEditingController();
  DateTime _date = DateTime.now();
  String? _imagePath;
  bool _saving = false;
  final _picker = ImagePicker();

  String get _titleText => switch (widget.type) {
    'diary' => 'Thêm nhật ký canh tác',
    'expense' => 'Thêm chi phí',
    'harvest' => 'Ghi thu hoạch',
    'sale' => 'Ghi nhận bán hàng',
    'task' => 'Thêm việc cần làm',
    _ => 'Thêm ghi chép',
  };
  String get _categoryHint => switch (widget.type) {
    'diary' => 'Hoạt động',
    'expense' => 'Danh mục chi phí',
    'harvest' => 'Phẩm cấp / đợt thu hoạch',
    'sale' => 'Người mua / đại lý',
    'task' => 'Loại công việc',
    _ => 'Danh mục',
  };

  @override
  void dispose() {
    _title.dispose();
    _category.dispose();
    _details.dispose();
    _amount.dispose();
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final needsAmount = widget.type == 'expense' || widget.type == 'sale';
    final needsQuantity = widget.type == 'harvest' || widget.type == 'sale';
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 18,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _titleText,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 5),
              Text(
                widget.season.name,
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 17),
              TextFormField(
                controller: _title,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: switch (widget.type) {
                    'expense' => 'Tên khoản chi *',
                    'harvest' => 'Tên lô thu hoạch *',
                    'sale' => 'Tên giao dịch *',
                    'task' => 'Việc cần làm *',
                    'diary' => 'Hoạt động *',
                    _ => 'Tiêu đề *',
                  },
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Vui lòng nhập nội dung'
                    : null,
              ),
              const SizedBox(height: 10),
              if (widget.type != 'task') ...[
                TextFormField(
                  controller: _category,
                  decoration: InputDecoration(
                    labelText: _categoryHint,
                    hintText: switch (widget.type) {
                      'expense' => 'Phân bón, nhân công...',
                      'diary' => 'Tưới nước, bón phân...',
                      _ => 'Nhập thông tin',
                    },
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (needsAmount || needsQuantity)
                Row(
                  children: [
                    if (needsQuantity)
                      Expanded(
                        child: TextFormField(
                          controller: _quantity,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: widget.type == 'sale'
                                ? 'Số lượng bán'
                                : 'Sản lượng',
                            suffixText: 'kg',
                          ),
                          validator: (value) =>
                              value != null &&
                                  value.isNotEmpty &&
                                  double.tryParse(value.replaceAll(',', '.')) ==
                                      null
                              ? 'Số liệu không hợp lệ'
                              : null,
                        ),
                      ),
                    if (needsQuantity && needsAmount) const SizedBox(width: 9),
                    if (needsAmount)
                      Expanded(
                        child: TextFormField(
                          controller: _amount,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Số tiền *',
                            suffixText: 'đ',
                          ),
                          validator: (value) {
                            final parsed = double.tryParse(
                              (value ?? '').replaceAll(',', ''),
                            );
                            return parsed == null || parsed < 0
                                ? 'Nhập số tiền hợp lệ'
                                : null;
                          },
                        ),
                      ),
                  ],
                ),
              if (needsAmount || needsQuantity) const SizedBox(height: 10),
              _DateField(
                label: widget.type == 'task' ? 'Ngày cần làm' : 'Ngày ghi nhận',
                value: _date,
                onPick: (date) => setState(() => _date = date),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _details,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú',
                  alignLabelWithHint: true,
                ),
              ),
              if (widget.type == 'diary') ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _chooseImage,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Đính kèm ảnh'),
                    ),
                    if (_imagePath != null) ...[
                      const SizedBox(width: 9),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(_imagePath!),
                          width: 48,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Bỏ ảnh',
                        onPressed: () => setState(() => _imagePath = null),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ],
                ),
                const Text(
                  'Ảnh được giữ cục bộ trên thiết bị.',
                  style: TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
              const SizedBox(height: 17),
              FilledActionButton(
                label: _saving ? 'Đang lưu...' : 'Lưu ghi chép',
                icon: Icons.save_outlined,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _chooseImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1800,
    );
    if (image != null && mounted) {
      final savedPath = await widget.store.database.keepAttachment(image.path);
      if (mounted) setState(() => _imagePath = savedPath);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.store.addRecord(
        FarmRecord(
          seasonId: widget.season.id!,
          type: widget.type,
          title: _title.text.trim(),
          category: _category.text.trim().isEmpty
              ? _categoryHint
              : _category.text.trim(),
          details: _details.text.trim(),
          amount: double.tryParse(_amount.text.replaceAll(',', '')) ?? 0,
          quantity: double.tryParse(_quantity.text.replaceAll(',', '.')) ?? 0,
          unit: 'kg',
          occurredAt: _date,
          imagePath: _imagePath,
        ),
      );
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Chưa lưu được ghi chép: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }
}

class _RecordDetailSheet extends StatelessWidget {
  const _RecordDetailSheet({required this.record, required this.onDelete});
  final FarmRecord record;
  final VoidCallback? onDelete;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 5, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(_recordIcon(record.type)),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  record.title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Xóa ghi chép',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.negative,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${record.category} • ${formatDate(record.occurredAt)}',
            style: const TextStyle(color: AppColors.muted),
          ),
          if (record.amount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                formatVnd(record.amount),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
            ),
          if (record.quantity > 0)
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Text('${formatNumber(record.quantity)} ${record.unit}'),
            ),
          if (record.details.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(record.details),
            ),
          if (record.imagePath != null) ...[
            const SizedBox(height: 13),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                File(record.imagePath!),
                height: 210,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const EmptyState(
                  title: 'Không mở được ảnh',
                  message: 'Ảnh có thể đã được xóa khỏi thiết bị.',
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _SeasonReport extends StatelessWidget {
  const _SeasonReport({
    required this.records,
    required this.costs,
    required this.sales,
  });
  final List<FarmRecord> records;
  final double costs;
  final double sales;
  @override
  Widget build(BuildContext context) {
    final expenses = records
        .where((record) => record.type == 'expense')
        .toList();
    final categories = <String, double>{};
    for (final record in expenses) {
      categories.update(
        record.category,
        (value) => value + record.amount,
        ifAbsent: () => record.amount,
      );
    }
    final colors = [
      AppColors.green,
      AppColors.gold,
      const Color(0xFFDB6B45),
      const Color(0xFF7D5AD2),
      const Color(0xFF6092E4),
    ];
    final total = costs == 0 ? 1.0 : costs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Kết quả mùa vụ'),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: 'Tổng chi phí',
                value: formatVnd(costs),
                icon: Icons.savings_outlined,
                tint: AppColors.lightGold,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetricCard(
                label: 'Doanh thu',
                value: formatVnd(sales),
                icon: Icons.point_of_sale_outlined,
              ),
            ),
          ],
        ),
        MetricCard(
          label: 'Lợi nhuận ghi nhận',
          value: formatVnd(sales - costs),
          icon: Icons.trending_up_rounded,
          valueColor: sales >= costs ? AppColors.positive : AppColors.negative,
        ),
        const SectionTitle('Cơ cấu chi phí'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                if (expenses.isEmpty)
                  const EmptyState(
                    title: 'Chưa có dữ liệu chi phí',
                    message: 'Các khoản chi sẽ được tổng hợp tại đây.',
                    icon: Icons.pie_chart_outline_rounded,
                  )
                else ...[
                  SizedBox(
                    height: 12,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        children: categories.entries.indexed
                            .map(
                              (entry) => Expanded(
                                flex: (entry.$2.value / total * 1000)
                                    .round()
                                    .clamp(1, 1000)
                                    .toInt(),
                                child: ColoredBox(
                                  color: colors[entry.$1 % colors.length],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final entry in categories.entries.indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: colors[entry.$1 % colors.length],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              entry.$2.key,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          Text(
                            '${formatVnd(entry.$2.value)} (${(entry.$2.value / total * 100).round()}%)',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Xuất PDF/CSV sẽ được kết nối ở bước hoàn thiện.'),
            ),
          ),
          icon: const Icon(Icons.ios_share_rounded),
          label: const Text('Xuất báo cáo'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
      ],
    );
  }
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({required this.harvested, required this.sold});
  final double harvested;
  final double sold;
  @override
  Widget build(BuildContext context) {
    final inventory = calculateInventory(harvestedKg: harvested, soldKg: sold);
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tồn kho hiện tại',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatNumber(inventory)} kg',
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(height: 12),
                _InventoryLine(
                  label: 'Tổng thu hoạch',
                  value: '${formatNumber(harvested)} kg',
                  icon: Icons.add_circle_outline,
                ),
                const Divider(height: 16),
                _InventoryLine(
                  label: 'Đã bán',
                  value: '${formatNumber(sold)} kg',
                  icon: Icons.remove_circle_outline,
                ),
                const Divider(height: 16),
                _InventoryLine(
                  label: 'Tồn kho cuối',
                  value: '${formatNumber(inventory)} kg',
                  icon: Icons.inventory_2_outlined,
                ),
              ],
            ),
          ),
        ),
        const Text(
          'Tồn kho được tính từ lượng thu hoạch trừ lượng bán đã ghi nhận.',
          style: TextStyle(fontSize: 11, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _InventoryLine extends StatelessWidget {
  const _InventoryLine({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: AppColors.green),
      const SizedBox(width: 8),
      Expanded(child: Text(label)),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
    ],
  );
}

IconData _recordIcon(String type) => switch (type) {
  'expense' => Icons.savings_outlined,
  'harvest' => Icons.shopping_basket_outlined,
  'sale' => Icons.point_of_sale_outlined,
  'diary' => Icons.menu_book_outlined,
  'task' => Icons.event_note_outlined,
  _ => Icons.receipt_long_outlined,
};

IconData _cropIcon(String crop) => crop.toLowerCase().contains('cà phê')
    ? Icons.coffee_rounded
    : crop.toLowerCase().contains('lúa')
    ? Icons.rice_bowl_rounded
    : crop.toLowerCase().contains('tiêu')
    ? Icons.grain_rounded
    : Icons.eco_rounded;
