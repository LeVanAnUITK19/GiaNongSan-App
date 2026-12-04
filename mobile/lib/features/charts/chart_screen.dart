import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_store.dart';
import '../../core/app_theme.dart';
import '../../core/commodity_assets.dart';
import '../../core/market_data.dart';
import '../../core/widgets.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  final MarketDataRepository _repository = MarketDataRepository();
  List<CommodityQuote> _quotes = enableDemoData ? demoQuotes : const [];
  String? _selectedCommodityId =
      enableDemoData ? demoQuotes.first.id : null;
  late Future<Map<String, List<PricePoint>>> _histories;
  String _period = '30 ngày';
  bool _loading = true;
  bool _requestFailed = false;
  MarketDataSource _dataSource = enableDemoData
      ? MarketDataSource.demo
      : MarketDataSource.empty;

  static const _periods = ['7 ngày', '30 ngày', '3 tháng', '1 năm'];

  @override
  void initState() {
    super.initState();
    _histories = _loadHistories();
    _loadQuotes();
  }

  static List<CommodityQuote> _uniqueCommodities(
    Iterable<CommodityQuote> quotes,
  ) {
    final byId = <String, CommodityQuote>{};
    for (final quote in quotes) {
      byId.putIfAbsent(quote.id, () => quote);
    }
    final result = byId.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return result;
  }

  List<CommodityQuote> get _commodityChoices => _uniqueCommodities(_quotes);

  List<CommodityQuote> get _selectedMarkets {
    final id = _selectedCommodityId;
    if (id == null) return const [];

    final byMarket = <String, CommodityQuote>{};
    for (final quote in _quotes.where((quote) => quote.id == id)) {
      byMarket.putIfAbsent(quote.market, () => quote);
    }
    final result = byMarket.values.toList()
      ..sort((a, b) => a.market.compareTo(b.market));
    return result;
  }

  CommodityQuote? get _selectedQuote =>
      _selectedMarkets.isEmpty ? null : _selectedMarkets.first;

  Future<void> _loadQuotes() async {
    if (mounted) setState(() => _loading = true);
    final previousId = _selectedCommodityId;
    final result = await _repository.loadLatest();
    if (!mounted) return;

    final choices = _uniqueCommodities(result.quotes);
    setState(() {
      _quotes = result.quotes;
      _dataSource = result.source;
      _requestFailed = result.requestFailed;
      _selectedCommodityId = choices.any((quote) => quote.id == previousId)
          ? previousId
          : choices.isEmpty
          ? null
          : choices.first.id;
      _histories = _loadHistories();
      _loading = false;
    });
  }

  Future<Map<String, List<PricePoint>>> _loadHistories() async {
    final markets = _selectedMarkets;
    if (markets.isEmpty) return <String, List<PricePoint>>{};

    final results = await Future.wait(
      markets.map((quote) async {
        final points = quote.isDemo
            ? _demoHistory(quote)
            : await _repository.history(
                commodityId: quote.id,
                market: quote.market,
                days: _daysFor(_period),
              );
        return MapEntry(quote.market, points);
      }),
    );
    return Map<String, List<PricePoint>>.fromEntries(results);
  }

  List<PricePoint> _demoHistory(CommodityQuote quote) {
    const wave = [
      .18,
      .26,
      .21,
      .34,
      .31,
      .43,
      .38,
      .51,
      .47,
      .61,
      .55,
      .72,
      .66,
      .81,
      .77,
      1.0,
    ];
    final days = _daysFor(_period);
    final now = DateTime.now();
    return [
      for (var index = 0; index < wave.length; index++)
        PricePoint(
          now.subtract(
            Duration(
              days: (days * (wave.length - index - 1)) ~/ (wave.length - 1),
            ),
          ),
          quote.price * (.92 + wave[index] * .08),
        ),
    ];
  }

  static int _daysFor(String period) => switch (period) {
    '7 ngày' => 7,
    '3 tháng' => 90,
    '1 năm' => 365,
    _ => 30,
  };

  void _selectCommodity(String? id) {
    if (id == null || id == _selectedCommodityId) return;
    setState(() {
      _selectedCommodityId = id;
      _histories = _loadHistories();
    });
  }

  void _selectPeriod(String period) {
    if (period == _period) return;
    setState(() {
      _period = period;
      _histories = _loadHistories();
    });
  }

  List<_ChartLine> _chartLines(Map<String, List<PricePoint>> histories) {
    final markets = _selectedMarkets;
    return [
      for (var index = 0; index < markets.length; index++)
        _ChartLine(
          market: markets[index].market,
          currentPrice: markets[index].price.toDouble(),
          unit: markets[index].unit,
          color: _chartColors[index % _chartColors.length],
          points: histories[markets[index].market] ?? const [],
        ),
    ];
  }

  String get _sourceLabel => switch (_dataSource) {
    MarketDataSource.live => 'Giá cập nhật',
    MarketDataSource.cached => 'Đã lưu trên máy',
    MarketDataSource.demo => 'Giá minh họa',
    MarketDataSource.empty => 'Chưa có dữ liệu',
    MarketDataSource.unavailable => 'Mất kết nối',
  };

  @override
  Widget build(BuildContext context) {
    final choices = _commodityChoices;
    final quote = _selectedQuote;
    final markets = _selectedMarkets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Biểu đồ giá'),
        actions: [
          IconButton(
            tooltip: 'Làm mới giá',
            onPressed: _loading ? null : _loadQuotes,
            icon: _loading
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ScreenBody(
        child: _quotes.isEmpty || quote == null
            ? _emptyState()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MẶT HÀNG',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                              letterSpacing: .7,
                            ),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCommodityId,
                              isExpanded: true,
                              icon: const Icon(Icons.expand_more_rounded),
                              selectedItemBuilder: (context) => choices
                                  .map(
                                    (item) => Row(
                                      children: [
                                        CommodityImage(
                                          id: item.id,
                                          name: item.name,
                                          fallbackIcon: item.icon,
                                          size: 42,
                                          radius: 13,
                                        ),
                                        const SizedBox(width: 11),
                                        Expanded(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              Text(
                                                '${_marketCount(item.id)} tỉnh / thị trường',
                                                style: const TextStyle(
                                                  color: AppColors.muted,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                  .toList(),
                              items: choices
                                  .map(
                                    (item) => DropdownMenuItem<String>(
                                      value: item.id,
                                      child: Row(
                                        children: [
                                          CommodityImage(
                                            id: item.id,
                                            name: item.name,
                                            fallbackIcon: item.icon,
                                            size: 34,
                                            radius: 10,
                                          ),
                                          const SizedBox(width: 9),
                                          Expanded(
                                            child: Text(
                                              item.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '${_marketCount(item.id)}',
                                            style: const TextStyle(
                                              color: AppColors.muted,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _selectCommodity,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _SourceBadge(
                                label: _sourceLabel,
                                isDemo: _dataSource == MarketDataSource.demo,
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.multiline_chart_rounded,
                                color: AppColors.green,
                                size: 21,
                              ),
                            ],
                          ),
                          const SizedBox(height: 13),
                          Text(
                            markets.length > 1
                                ? 'Khoảng giá mới nhất'
                                : 'Giá thu mua mới nhất',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _priceRange(markets),
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            markets.length > 1
                                ? 'Gộp ${markets.length} tỉnh / thị trường trong cùng biểu đồ'
                                : '${markets.first.market} • ${quote.unit}',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FutureBuilder<Map<String, List<PricePoint>>>(
                            future: _histories,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const SizedBox(
                                  height: 250,
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
                              final lines = _chartLines(
                                snapshot.data ?? const {},
                              );
                              final hasHistory = lines.any(
                                (line) => line.points.length > 1,
                              );
                              return Column(
                                children: [
                                  SizedBox(
                                    height: 250,
                                    child: hasHistory
                                        ? _MultiMarketChart(lines: lines)
                                        : const _NoHistoryChart(),
                                  ),
                                  const SizedBox(height: 14),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Wrap(
                                      spacing: 7,
                                      runSpacing: 7,
                                      children: lines
                                          .map((line) => _LegendChip(line: line))
                                          .toList(),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Mỗi màu là một tỉnh / thị trường. Giá bên cạnh tên là mức mới nhất.',
                                      style: TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 11,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  _PeriodSelector(
                    periods: _periods,
                    selected: _period,
                    onSelected: _selectPeriod,
                  ),
                  const SizedBox(height: 12),
                  _CurrentRangeStats(markets: markets, unit: quote.unit),
                  if (_requestFailed) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Không kết nối được nguồn giá mới nhất. Đang hiển thị dữ liệu đã lưu nếu có.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  int _marketCount(String commodityId) => _quotes
      .where((quote) => quote.id == commodityId)
      .map((quote) => quote.market)
      .toSet()
      .length;

  String _priceRange(List<CommodityQuote> markets) {
    final prices = markets.map((quote) => quote.price).toList();
    final low = prices.reduce((a, b) => a < b ? a : b);
    final high = prices.reduce((a, b) => a > b ? a : b);
    final value = low == high
        ? formatNumber(low)
        : '${formatNumber(low)} – ${formatNumber(high)}';
    return '$value đ/${markets.first.unit}';
  }

  Widget _emptyState() => Column(
    children: [
      Card(
        child: Column(
          children: [
            EmptyState(
              title: _loading
                  ? 'Đang tải giá'
                  : _requestFailed
                  ? 'Không tải được dữ liệu giá'
                  : 'Chưa có dữ liệu giá',
              message: _loading
                  ? 'Đang lấy các mặt hàng và thị trường mới nhất.'
                  : _requestFailed
                  ? 'Kiểm tra kết nối rồi thử tải lại.'
                  : 'Biểu đồ sẽ hiện khi có giá được đồng bộ vào hệ thống.',
              icon: _requestFailed
                  ? Icons.cloud_off_outlined
                  : Icons.show_chart_rounded,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: OutlinedButton.icon(
                onPressed: _loading ? null : _loadQuotes,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Tải lại giá'),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.label, required this.isDemo});

  final String label;
  final bool isDemo;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: isDemo ? AppColors.lightGold : AppColors.softGreen,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isDemo ? Icons.info_outline_rounded : Icons.check_circle_outline,
          size: 14,
          color: isDemo ? AppColors.darkGold : AppColors.green,
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: isDemo ? AppColors.darkGold : AppColors.green,
            fontWeight: FontWeight.w800,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({
    required this.periods,
    required this.selected,
    required this.onSelected,
  });

  final List<String> periods;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var index = 0; index < periods.length; index++)
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == periods.length - 1 ? 0 : 6,
            ),
            child: Material(
              color: selected == periods[index]
                  ? AppColors.softGreen
                  : Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(13),
              child: InkWell(
                borderRadius: BorderRadius.circular(13),
                onTap: () => onSelected(periods[index]),
                child: Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: selected == periods[index]
                          ? AppColors.freshGreen
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    periods[index],
                    maxLines: 1,
                    style: TextStyle(
                      color: selected == periods[index]
                          ? AppColors.darkGreen
                          : AppColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _CurrentRangeStats extends StatelessWidget {
  const _CurrentRangeStats({required this.markets, required this.unit});

  final List<CommodityQuote> markets;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final prices = markets.map((quote) => quote.price).toList();
    final low = prices.reduce((a, b) => a < b ? a : b);
    final high = prices.reduce((a, b) => a > b ? a : b);
    return Row(
      children: [
        Expanded(
          child: _RangeMetric(
            label: 'Thấp nhất',
            value: '${formatNumber(low)} đ/$unit',
            icon: Icons.south_west_rounded,
            tint: AppColors.lightGold,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _RangeMetric(
            label: 'Cao nhất',
            value: '${formatNumber(high)} đ/$unit',
            icon: Icons.north_east_rounded,
            tint: AppColors.softGreen,
          ),
        ),
      ],
    );
  }
}

class _RangeMetric extends StatelessWidget {
  const _RangeMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: AppColors.green),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppColors.muted, fontSize: 10),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.line});

  final _ChartLine line;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 145),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: line.color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                line.market,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${formatNumber(line.currentPrice)} đ/${line.unit}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ChartLine {
  const _ChartLine({
    required this.market,
    required this.currentPrice,
    required this.unit,
    required this.color,
    required this.points,
  });

  final String market;
  final double currentPrice;
  final String unit;
  final Color color;
  final List<PricePoint> points;
}

const _chartColors = <Color>[
  Color(0xFF27834B),
  Color(0xFFE09B21),
  Color(0xFF3776C5),
  Color(0xFFD65B52),
  Color(0xFF8054B8),
  Color(0xFF159E9A),
  Color(0xFFBD5B8D),
  Color(0xFF758E27),
  Color(0xFF4B5FA8),
  Color(0xFFE07232),
];

class _MultiMarketChart extends StatelessWidget {
  const _MultiMarketChart({required this.lines});

  final List<_ChartLine> lines;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _MultiMarketChartPainter(lines),
    child: const SizedBox.expand(),
  );
}

class _MultiMarketChartPainter extends CustomPainter {
  const _MultiMarketChartPainter(this.lines);

  final List<_ChartLine> lines;

  @override
  void paint(Canvas canvas, Size size) {
    final allPoints = lines.expand((line) => line.points).toList();
    if (allPoints.isEmpty) return;

    const left = 54.0;
    const right = 8.0;
    const top = 12.0;
    const bottom = 31.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      math.max(left + 30, size.width - right).toDouble(),
      math.max(top + 30, size.height - bottom).toDouble(),
    );

    var minPrice = allPoints.first.price;
    var maxPrice = allPoints.first.price;
    var minDate = allPoints.first.date;
    var maxDate = allPoints.first.date;
    for (final point in allPoints.skip(1)) {
      minPrice = math.min(minPrice, point.price).toDouble();
      maxPrice = math.max(maxPrice, point.price).toDouble();
      if (point.date.isBefore(minDate)) minDate = point.date;
      if (point.date.isAfter(maxDate)) maxDate = point.date;
    }
    if (minDate == maxDate) maxDate = minDate.add(const Duration(days: 1));

    final span = maxPrice - minPrice;
    final padding = span == 0
        ? math.max(maxPrice.abs() * .04, 1).toDouble()
        : span * .12;
    final low = minPrice - padding;
    final high = maxPrice + padding;
    final priceSpan = high - low;
    final dateSpan = maxDate.difference(minDate).inMilliseconds.toDouble();

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    final labelStyle = const TextStyle(color: AppColors.muted, fontSize: 9);
    for (var step = 0; step <= 4; step++) {
      final ratio = step / 4;
      final y = plot.top + plot.height * ratio;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      final value = high - priceSpan * ratio;
      final label = TextPainter(
        text: TextSpan(text: formatNumber(value.round()), style: labelStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        textAlign: TextAlign.right,
      )..layout(maxWidth: left - 8);
      label.paint(canvas, Offset(0, y - label.height / 2));
    }

    final xLabels = [
      minDate,
      minDate.add(maxDate.difference(minDate) ~/ 2),
      maxDate,
    ];
    for (var index = 0; index < xLabels.length; index++) {
      final date = xLabels[index];
      final text = _shortDate(date);
      final label = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        textAlign: TextAlign.center,
      )..layout(maxWidth: 52);
      final x = plot.left + plot.width * index / 2;
      label.paint(canvas, Offset(x - label.width / 2, plot.bottom + 7));
    }

    for (final line in lines) {
      if (line.points.isEmpty) continue;
      final points = [...line.points]
        ..sort((a, b) => a.date.compareTo(b.date));
      final chartPoints = points.map((point) {
        final dateRatio =
            point.date.difference(minDate).inMilliseconds / dateSpan;
        final priceRatio = (point.price - low) / priceSpan;
        return Offset(
          plot.left + plot.width * dateRatio,
          plot.bottom - plot.height * priceRatio,
        );
      }).toList();

      if (chartPoints.length == 1) {
        canvas.drawCircle(
          chartPoints.single,
          4,
          Paint()..color = line.color,
        );
        continue;
      }

      final path = Path()..moveTo(chartPoints.first.dx, chartPoints.first.dy);
      for (var index = 1; index < chartPoints.length; index++) {
        final previous = chartPoints[index - 1];
        final current = chartPoints[index];
        final middleX = (previous.dx + current.dx) / 2;
        path.cubicTo(
          middleX,
          previous.dy,
          middleX,
          current.dy,
          current.dx,
          current.dy,
        );
      }
      final area = Path.from(path)
        ..lineTo(chartPoints.last.dx, plot.bottom)
        ..lineTo(chartPoints.first.dx, plot.bottom)
        ..close();
      canvas.drawPath(
        area,
        Paint()..color = line.color.withValues(alpha: .055),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = line.color
          ..strokeWidth = 2.6
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawCircle(
        chartPoints.last,
        5,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        chartPoints.last,
        3.4,
        Paint()..color = line.color,
      );
    }
  }

  static String _shortDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';

  @override
  bool shouldRepaint(covariant _MultiMarketChartPainter oldDelegate) =>
      oldDelegate.lines != lines;
}

class _NoHistoryChart extends StatelessWidget {
  const _NoHistoryChart();

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(16),
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: _EmptyGridPainter())),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.softGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.multiline_chart_rounded,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Chưa đủ mốc lịch sử để vẽ đường giá',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Giá mới nhất theo từng tỉnh vẫn có trong phần chú giải.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _EmptyGridPainter extends CustomPainter {
  const _EmptyGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border.withValues(alpha: .75)
      ..strokeWidth = 1;
    for (var index = 1; index <= 4; index++) {
      final y = size.height * index / 5;
      canvas.drawLine(Offset(12, y), Offset(size.width - 12, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmptyGridPainter oldDelegate) => false;
}
