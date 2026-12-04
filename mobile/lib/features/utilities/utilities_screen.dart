import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/app_store.dart';
import '../../core/app_theme.dart';
import '../../core/calculations.dart';
import '../../core/market_data.dart';
import '../../core/widgets.dart';
import '../market/market_screen.dart';

class UtilitiesScreen extends StatelessWidget {
  const UtilitiesScreen({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final actions = <_UtilityAction>[
      _UtilityAction(
        'Tính tiền\nnông sản',
        Icons.calculate_outlined,
        AppColors.green,
        () => _open(context, const CalculatorScreen(mode: 'revenue')),
      ),
      _UtilityAction(
        'Tính lợi\nnhuận',
        Icons.trending_up_rounded,
        AppColors.green,
        () => _open(context, const CalculatorScreen(mode: 'profit')),
      ),
      _UtilityAction(
        'Giá hòa\nvốn',
        Icons.balance_rounded,
        AppColors.darkGold,
        () => _open(context, const CalculatorScreen(mode: 'breakEven')),
      ),
      _UtilityAction(
        'Quy đổi\nđơn vị',
        Icons.swap_horiz_rounded,
        AppColors.green,
        () => _open(context, const UnitConverterScreen()),
      ),
      _UtilityAction(
        'Tính năng\nsuất',
        Icons.agriculture_rounded,
        AppColors.green,
        () => _open(context, const CalculatorScreen(mode: 'yield')),
      ),
      _UtilityAction(
        'So sánh\ngiá',
        Icons.compare_arrows_rounded,
        AppColors.darkGold,
        () => _open(context, const PriceCompareUtilityScreen()),
      ),
      _UtilityAction(
        'Cảnh báo\ngiá',
        Icons.notifications_active_outlined,
        AppColors.darkGold,
        () => _open(context, const PriceAlertInfoScreen()),
      ),
      _UtilityAction(
        'Kế hoạch\nsản xuất',
        Icons.event_note_outlined,
        AppColors.green,
        () => _open(context, const ProductionPlanScreen()),
      ),
      _UtilityAction(
        'Kiến thức\nnông nghiệp',
        Icons.menu_book_outlined,
        AppColors.green,
        () => _open(context, const KnowledgeScreen()),
      ),
      _UtilityAction(
        'Yêu thích',
        Icons.favorite_border_rounded,
        AppColors.negative,
        () => _open(context, const FavoritesScreen()),
      ),
      _UtilityAction(
        'Sao lưu',
        Icons.backup_outlined,
        AppColors.green,
        () => _open(context, BackupInfoScreen(store: store)),
      ),
      _UtilityAction(
        'Cài đặt',
        Icons.settings_outlined,
        AppColors.muted,
        () => _open(context, SettingsScreen(store: store)),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Tiện ích')),
      body: ScreenBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Công cụ đồng hành trong sản xuất và kinh doanh.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 15),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 9.0;
                final width = (constraints.maxWidth - gap * 2) / 3;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: actions
                      .map(
                        (action) => SizedBox(
                          width: width,
                          height: 110,
                          child: _UtilityCard(action: action),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SectionTitle('Thông tin ứng dụng'),
            Card(
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/branding/logo.png',
                    width: 45,
                    height: 45,
                    fit: BoxFit.cover,
                  ),
                ),
                title: const Text(
                  'Nông Sản Việt',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: const Text(
                  'Cập nhật giá mỗi ngày – Đồng hành cùng nhà nông',
                  style: TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _open(context, const AboutScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

class _UtilityAction {
  const _UtilityAction(this.label, this.icon, this.color, this.onTap);
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _UtilityCard extends StatelessWidget {
  const _UtilityCard({required this.action});
  final _UtilityAction action;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: action.onTap,
    borderRadius: BorderRadius.circular(17),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(action.icon, size: 30, color: action.color),
            const SizedBox(height: 8),
            Text(
              action.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, required this.mode});
  final String mode;
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _quantity = TextEditingController();
  final _price = TextEditingController();
  final _costs = TextEditingController();
  final _area = TextEditingController();
  String _unit = 'kg';

  String get _title => switch (widget.mode) {
    'revenue' => 'Tính tiền nông sản',
    'profit' => 'Tính lợi nhuận',
    'breakEven' => 'Tính giá hòa vốn',
    'yield' => 'Tính năng suất',
    _ => 'Máy tính nông sản',
  };

  double _value(TextEditingController controller) =>
      double.tryParse(controller.text.replaceAll(',', '.')) ?? 0;

  @override
  void dispose() {
    _quantity.dispose();
    _price.dispose();
    _costs.dispose();
    _area.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enteredQuantity = _value(_quantity);
    final quantity =
        enteredQuantity *
        switch (_unit) {
          'Tấn' => 1000,
          'Tạ' => 100,
          _ => 1,
        };
    final price = _value(_price);
    final costs = _value(_costs);
    final area = _value(_area);
    final revenue = calculateRevenue(quantityKg: quantity, pricePerKg: price);
    final profit = calculateProfit(revenue: revenue, costs: costs);
    final breakEven = calculateBreakEvenPrice(
      costs: costs,
      quantityKg: quantity,
    );
    final yieldPerHa = calculateYieldPerHectare(
      quantityKg: quantity,
      areaHa: area,
    );
    final resultTitle = switch (widget.mode) {
      'revenue' => 'Thành tiền dự kiến',
      'profit' => 'Lợi nhuận dự kiến',
      'breakEven' => 'Giá hòa vốn / kg',
      'yield' => 'Năng suất ước tính',
      _ => 'Kết quả',
    };
    final result = switch (widget.mode) {
      'revenue' => formatVnd(revenue),
      'profit' => formatVnd(profit),
      'breakEven' => '${formatNumber(breakEven)} đ/kg',
      'yield' => '${formatNumber(yieldPerHa)} kg/ha',
      _ => '—',
    };
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: ScreenBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Row(
                children: [
                  Icon(Icons.offline_bolt_outlined, color: AppColors.green),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Công cụ hoạt động ngay cả khi không có mạng.',
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (widget.mode == 'yield') ...[
              _numberField(_quantity, 'Sản lượng thu hoạch', 'kg'),
              const SizedBox(height: 12),
              _numberField(_area, 'Diện tích canh tác', 'ha'),
            ] else ...[
              Row(
                children: [
                  Expanded(child: _numberField(_quantity, 'Số lượng', _unit)),
                  const SizedBox(width: 10),
                  DropdownButton<String>(
                    value: _unit,
                    items: const ['kg', 'tấn', 'tạ']
                        .map(
                          (unit) =>
                              DropdownMenuItem(value: unit, child: Text(unit)),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _unit = value ?? 'kg'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (widget.mode != 'breakEven')
                _numberField(_price, 'Giá bán / kg', 'đ'),
              if (widget.mode != 'revenue') ...[
                if (widget.mode != 'breakEven') const SizedBox(height: 12),
                _numberField(_costs, 'Tổng chi phí', 'đ'),
              ],
            ],
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resultTitle,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      result,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: widget.mode == 'profit' && profit < 0
                                ? AppColors.negative
                                : AppColors.green,
                          ),
                    ),
                    if (widget.mode == 'profit' ||
                        widget.mode == 'breakEven') ...[
                      const Divider(height: 25),
                      _CalculationLine(
                        label: 'Doanh thu dự kiến',
                        value: formatVnd(revenue),
                      ),
                      const SizedBox(height: 9),
                      _CalculationLine(
                        label: 'Tổng chi phí',
                        value: formatVnd(costs),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Kết quả chỉ mang tính tham khảo. Chi phí, chất lượng và giá thực nhận có thể thay đổi.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberField(
    TextEditingController controller,
    String label,
    String suffix,
  ) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(labelText: label, suffixText: suffix),
  );
}

class _CalculationLine extends StatelessWidget {
  const _CalculationLine({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(label, style: const TextStyle(color: AppColors.muted)),
      ),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
    ],
  );
}

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});
  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final _input = TextEditingController(text: '1');
  String _from = 'Tấn';
  String _to = 'Kg';
  String _category = 'Khối lượng';
  static const _mass = {'Kg': 1.0, 'Yến': 10.0, 'Tạ': 100.0, 'Tấn': 1000.0};
  static const _area = {'m²': 1.0, 'ha': 10000.0};

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final units = _category == 'Khối lượng' ? _mass : _area;
    final value = double.tryParse(_input.text.replaceAll(',', '.')) ?? 0;
    final converted = value * units[_from]! / units[_to]!;
    return Scaffold(
      appBar: AppBar(title: const Text('Quy đổi đơn vị')),
      body: ScreenBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Khối lượng', label: Text('Khối lượng')),
                ButtonSegment(value: 'Diện tích', label: Text('Diện tích')),
              ],
              selected: {_category},
              onSelectionChanged: (value) => setState(() {
                _category = value.first;
                _from = value.first == 'Khối lượng' ? 'Tấn' : 'ha';
                _to = value.first == 'Khối lượng' ? 'Kg' : 'm²';
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _input,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Số lượng',
                prefixIcon: Icon(Icons.numbers_rounded),
              ),
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: _unitMenu(
                    'Từ',
                    _from,
                    units.keys.toList(),
                    (v) => setState(() => _from = v),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    final old = _from;
                    _from = _to;
                    _to = old;
                  }),
                  icon: const Icon(
                    Icons.swap_horiz_rounded,
                    color: AppColors.green,
                  ),
                ),
                Expanded(
                  child: _unitMenu(
                    'Sang',
                    _to,
                    units.keys.toList(),
                    (v) => setState(() => _to = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 19),
            Card(
              color: AppColors.softGreen,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kết quả',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${formatNumber(converted)} $_to',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.green,
                        fontSize: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 13),
            const Text(
              'Quy đổi diện tích dùng hệ mét chuẩn. Sào và công có thể khác nhau theo địa phương.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _unitMenu(
    String label,
    String value,
    List<String> units,
    ValueChanged<String> onChanged,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      DropdownButton<String>(
        value: value,
        isExpanded: true,
        items: units
            .map((unit) => DropdownMenuItem(value: unit, child: Text(unit)))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    ],
  );
}

class PriceCompareUtilityScreen extends StatelessWidget {
  const PriceCompareUtilityScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('So sánh giá')),
    body: ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DemoBadge(text: 'Giá minh họa'),
          const SizedBox(height: 12),
          if (!enableDemoData)
            const Card(
              child: EmptyState(
                title: 'Chưa có giá để so sánh',
                message: 'Kết nối nguồn giá hợp lệ để sử dụng công cụ.',
                icon: Icons.compare_arrows_rounded,
              ),
            )
          else
            for (final quote in demoQuotes.take(5))
              Card(
                child: ListTile(
                  leading: Icon(quote.icon, color: AppColors.green),
                  title: Text(quote.name),
                  subtitle: Text(quote.group),
                  trailing: Text(
                    '${formatNumber(quote.price)} đ/kg',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
          const SizedBox(height: 12),
          const Text(
            'So sánh mức giá tham khảo; xác nhận trực tiếp với đơn vị thu mua trước giao dịch.',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

class PriceAlertInfoScreen extends StatefulWidget {
  const PriceAlertInfoScreen({super.key});
  @override
  State<PriceAlertInfoScreen> createState() => _PriceAlertInfoScreenState();
}

class _PriceAlertInfoScreenState extends State<PriceAlertInfoScreen> {
  late Future<List<Map<String, dynamic>>> _alerts;

  @override
  void initState() {
    super.initState();
    _alerts = SavedMarketPreferences.priceAlerts();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cảnh báo giá')),
    body: ScreenBody(
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _alerts,
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <Map<String, dynamic>>[];
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (items.isEmpty) {
            return const Card(
              child: EmptyState(
                title: 'Chưa có ngưỡng cảnh báo',
                message: 'Mở chi tiết nông sản trong Bảng giá và chọn biểu tượng chuông. Ngưỡng sẽ được lưu trên thiết bị.',
                icon: Icons.notifications_active_outlined,
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ngưỡng lưu trên thiết bị. Ứng dụng chưa gửi thông báo khi giá thay đổi.',
                style: TextStyle(color: AppColors.muted, height: 1.4),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      ListTile(
                        leading: const Icon(
                          Icons.notifications_active_outlined,
                          color: AppColors.darkGold,
                        ),
                        title: Text(
                          items[index]['name']?.toString() ?? 'Nông sản',
                        ),
                        subtitle: Text(
                          '${items[index]['market'] ?? 'Không rõ khu vực'} • Trên ${formatNumber(items[index]['threshold'] as num)} đ/${items[index]['unit'] ?? 'kg'}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Xóa cảnh báo',
                          onPressed: () async {
                            await SavedMarketPreferences.removePriceAlert(
                              items[index],
                            );
                            if (mounted) {
                              setState(
                                () => _alerts =
                                    SavedMarketPreferences.priceAlerts(),
                              );
                            }
                          },
                          icon: const Icon(Icons.delete_outline_rounded),
                        ),
                      ),
                      if (index != items.length - 1)
                        const Divider(height: 1, indent: 55),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class ProductionPlanScreen extends StatefulWidget {
  const ProductionPlanScreen({super.key});
  @override
  State<ProductionPlanScreen> createState() => _ProductionPlanScreenState();
}

class _ProductionPlanScreenState extends State<ProductionPlanScreen> {
  final _area = TextEditingController();
  final _yield = TextEditingController(text: '1500');
  final _cost = TextEditingController();
  @override
  void dispose() {
    _area.dispose();
    _yield.dispose();
    _cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final area = double.tryParse(_area.text) ?? 0;
    final yieldPerHa = double.tryParse(_yield.text) ?? 0;
    final costs = double.tryParse(_cost.text) ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Kế hoạch sản xuất')),
      body: ScreenBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ước tính quy mô sản lượng và chi phí dự kiến.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            _field(_area, 'Diện tích', 'ha'),
            const SizedBox(height: 11),
            _field(_yield, 'Năng suất dự kiến', 'kg/ha'),
            const SizedBox(height: 11),
            _field(_cost, 'Chi phí dự kiến', 'đ'),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _CalculationLine(
                      label: 'Sản lượng dự kiến',
                      value: '${formatNumber(area * yieldPerHa)} kg',
                    ),
                    const Divider(height: 23),
                    _CalculationLine(
                      label: 'Chi phí trên mỗi kg',
                      value: area * yieldPerHa == 0
                          ? '—'
                          : '${formatNumber(costs / (area * yieldPerHa))} đ/kg',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 11),
            const Text(
              'Đây là ước tính do bạn nhập, không phải khuyến nghị kỹ thuật về canh tác hoặc sử dụng vật tư.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String suffix,
  ) => TextField(
    controller: controller,
    onChanged: (_) => setState(() {}),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label, suffixText: suffix),
  );
}

class KnowledgeScreen extends StatelessWidget {
  const KnowledgeScreen({super.key});
  static const articles = [
    (
      'Ghi chép mùa vụ hiệu quả',
      Icons.menu_book_outlined,
      'Ghi lại ngày thực hiện, khu vực, lượng vật tư, thời tiết quan sát được và kết quả. Nhật ký đều đặn giúp bạn đối chiếu chi phí giữa các vụ.',
    ),
    (
      'Đối chiếu giá trước khi bán',
      Icons.compare_arrows_rounded,
      'Tham khảo nhiều điểm thu mua, hỏi rõ cách phân loại chất lượng, trọng lượng, vận chuyển và thời hạn thanh toán.',
    ),
    (
      'Quản lý sổ chi phí',
      Icons.savings_outlined,
      'Tách chi phí theo nhóm như phân bón, lao động, tưới tiêu và thu hoạch. Lưu hóa đơn hoặc ghi chú để dễ đối chiếu.',
    ),
    (
      'Bảo quản bản ghi',
      Icons.backup_outlined,
      'Dữ liệu mùa vụ trên thiết bị có thể mất khi gỡ ứng dụng hoặc đổi điện thoại. Hãy tạo bản sao lưu ngoại tuyến thường xuyên.',
    ),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kiến thức nông nghiệp')),
    body: ScreenBody(
      child: Column(
        children: [
          for (final article in articles)
            Card(
              child: ListTile(
                leading: IconTile(article.$2),
                title: Text(
                  article.$1,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (_) => SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 25),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            article.$1,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 12),
                          Text(article.$3, style: const TextStyle(height: 1.5)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.all(10),
            child: Text(
              'Nội dung mang tính tham khảo, không thay thế hướng dẫn chuyên môn hoặc nhãn sử dụng sản phẩm nông nghiệp.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<CommodityQuote>> _favorites;

  @override
  void initState() {
    super.initState();
    _favorites = SavedMarketPreferences.favorites();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nông sản yêu thích')),
    body: ScreenBody(
      child: FutureBuilder<List<CommodityQuote>>(
        future: _favorites,
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <CommodityQuote>[];
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (items.isEmpty) {
            return const Card(
              child: EmptyState(
                title: 'Chưa có mục yêu thích',
                message:
                    'Mở chi tiết nông sản và chạm biểu tượng trái tim để lưu.',
                icon: Icons.favorite_border_rounded,
              ),
            );
          }
          return Card(
            child: Column(
              children: [
                for (var index = 0; index < items.length; index++) ...[
                  ListTile(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CommodityDetailScreen(
                          quote: items[index],
                          region: items[index].market,
                        ),
                      ),
                    ),
                    leading: IconTile(
                      items[index].icon,
                      size: 43,
                      background: AppColors.lightGold,
                      color: AppColors.darkGold,
                    ),
                    title: Text(items[index].name),
                    subtitle: Text(
                      '${items[index].isDemo ? 'Giá minh họa' : 'Giá đã lưu'} • ${formatMarketLabel(items[index].market)} • ${items[index].observedAt == null ? 'chưa rõ ngày' : formatDate(items[index].observedAt!)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      tooltip: 'Bỏ yêu thích',
                      onPressed: () async {
                        await SavedMarketPreferences.removeFavorite(
                          items[index],
                        );
                        if (mounted) {
                          setState(
                            () =>
                                _favorites = SavedMarketPreferences.favorites(),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.negative,
                      ),
                    ),
                  ),
                  if (index != items.length - 1)
                    const Divider(height: 1, indent: 60),
                ],
              ],
            ),
          );
        },
      ),
    ),
  );
}

class BackupInfoScreen extends StatefulWidget {
  const BackupInfoScreen({super.key, required this.store});
  final AppStore store;
  @override
  State<BackupInfoScreen> createState() => _BackupInfoScreenState();
}

class _BackupInfoScreenState extends State<BackupInfoScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sao lưu dữ liệu')),
    body: ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.green,
                    size: 30,
                  ),
                  SizedBox(height: 9),
                  Text(
                    'Dữ liệu mùa vụ lưu trên thiết bị',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Nhật ký, ảnh và tài chính không tự động tải lên máy chủ. Khi sao lưu, hãy giữ tệp ở nơi riêng tư và bảo mật.',
                    style: TextStyle(color: AppColors.muted, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledActionButton(
            label: _busy ? 'Đang xử lý...' : 'Tạo bản sao lưu',
            icon: Icons.backup_outlined,
            onPressed: _busy ? null : _exportBackup,
          ),
          const SizedBox(height: 9),
          OutlinedButton.icon(
            onPressed: _busy ? null : _restoreBackup,
            icon: const Icon(Icons.restore_rounded),
            label: const Text('Khôi phục bản sao lưu'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 49),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _exportBackup() async {
    setState(() => _busy = true);
    try {
      final data = await widget.store.database.createBackup();
      final bytes = Uint8List.fromList(utf8.encode(jsonEncode(data)));
      if (bytes.length > 50 * 1024 * 1024) {
        throw const FormatException('Tệp sao lưu lớn hơn giới hạn 50 MB.');
      }
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      final location = await FilePicker.saveFile(
        dialogTitle: 'Lưu bản sao lưu Nông Sản Việt',
        fileName: 'nong_san_viet_$stamp.json',
        mimeType: 'application/json',
        bytes: bytes,
      );
      if (mounted) {
        _message(
          location == null ? 'Đã hủy lưu bản sao lưu.' : 'Đã tạo tệp sao lưu.',
        );
      }
    } catch (error) {
      if (mounted) _message('Chưa tạo được bản sao lưu: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: 'Chọn bản sao lưu Nông Sản Việt',
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 50 * 1024 * 1024) {
        throw const FormatException('Tệp sao lưu lớn hơn giới hạn 50 MB.');
      }
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map) {
        throw const FormatException('Cấu trúc JSON không hợp lệ.');
      }
      final backup = Map<String, dynamic>.from(decoded);
      if (backup['format'] != 'nong-san-viet-backup' ||
          backup['version'] != 1) {
        throw const FormatException(
          'Tệp không phải bản sao lưu Nông Sản Việt hỗ trợ.',
        );
      }
      final seasons = backup['seasons'];
      final records = backup['records'];
      if (seasons is! List || records is! List) {
        throw const FormatException('Thiếu danh sách mùa vụ hoặc ghi chép.');
      }
      final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Khôi phục dữ liệu?'),
          content: Text(
            'Thao tác này thay toàn bộ dữ liệu mùa vụ hiện có bằng ${seasons.length} mùa vụ và ${records.length} ghi chép trong tệp đã chọn.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Khôi phục'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (accepted != true) return;
      setState(() => _busy = true);
      await widget.store.database.restoreBackup(backup);
      await widget.store.refreshSeasons();
      if (mounted) _message('Đã khôi phục dữ liệu mùa vụ và ảnh đính kèm.');
    } catch (error) {
      if (mounted) _message('Chưa khôi phục được dữ liệu: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});
  final AppStore store;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cài đặt')),
    body: ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Giao diện'),
          RadioGroup<ThemeMode>(
            groupValue: store.themeMode,
            onChanged: (value) {
              if (value != null) store.setTheme(value);
            },
            child: Card(
              child: Column(
                children: [
                  _ThemeOption(
                    store: store,
                    mode: ThemeMode.system,
                    icon: Icons.brightness_auto_outlined,
                    label: 'Theo hệ thống',
                  ),
                  const Divider(height: 1, indent: 55),
                  _ThemeOption(
                    store: store,
                    mode: ThemeMode.light,
                    icon: Icons.light_mode_outlined,
                    label: 'Sáng',
                  ),
                  const Divider(height: 1, indent: 55),
                  _ThemeOption(
                    store: store,
                    mode: ThemeMode.dark,
                    icon: Icons.dark_mode_outlined,
                    label: 'Tối',
                  ),
                ],
              ),
            ),
          ),
          const SectionTitle('Dữ liệu và quyền riêng tư'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.wifi_off_rounded,
                    color: AppColors.green,
                  ),
                  title: const Text('Dữ liệu mùa vụ lưu cục bộ'),
                  subtitle: const Text('Không tải lên máy chủ'),
                  trailing: const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.positive,
                  ),
                ),
                const Divider(height: 1, indent: 55),
                ListTile(
                  leading: const Icon(Icons.cleaning_services_outlined),
                  title: const Text('Xóa bộ nhớ đệm giá'),
                  subtitle: const Text('Không xóa mùa vụ hoặc nhật ký'),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Chưa có bộ nhớ đệm giá cần xóa.'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Hỗ trợ'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Quyền riêng tư'),
                  onTap: () => _showPolicy(context),
                ),
                const Divider(height: 1, indent: 55),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('Giới thiệu ứng dụng'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  void _showPolicy(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const AlertDialog(
      title: Text('Quyền riêng tư'),
      content: Text(
        'Dữ liệu mùa vụ và hình ảnh được lưu trên thiết bị. Không có thông tin cá nhân hoặc tài chính nào được gửi đi trong bản dựng hiện tại.',
      ),
    ),
  );
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.store,
    required this.mode,
    required this.icon,
    required this.label,
  });
  final AppStore store;
  final ThemeMode mode;
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => RadioListTile<ThemeMode>(
    value: mode,
    secondary: Icon(icon, color: AppColors.green),
    title: Text(label),
    contentPadding: const EdgeInsets.symmetric(horizontal: 11),
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Giới thiệu')),
    body: ScreenBody(
      child: Column(
        children: [
          const SizedBox(height: 16),
          Image.asset('assets/branding/logo.png', width: 150, height: 150),
          const SizedBox(height: 10),
          Text(
            'Nông Sản Việt',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Cập nhật giá mỗi ngày – Đồng hành cùng nhà nông',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Nông Sản Việt cung cấp thông tin giá nông sản tham khảo và các công cụ quản lý sản xuất. Giá thực tế có thể thay đổi theo địa phương, chất lượng, thời điểm và điều kiện giao dịch. Người dùng nên xác nhận giá với đơn vị thu mua trước khi giao dịch.\n\nNhật ký canh tác là công cụ ghi chép hoạt động sản xuất của người dùng, không thay thế hướng dẫn chuyên môn hoặc hướng dẫn sử dụng sản phẩm nông nghiệp.',
                style: TextStyle(height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Phiên bản 1.0.0 • Bản phát triển',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}
