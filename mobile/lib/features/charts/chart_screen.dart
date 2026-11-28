import 'package:flutter/material.dart';

import '../../core/app_store.dart';
import '../../core/app_theme.dart';
import '../../core/market_data.dart';
import '../../core/widgets.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});
  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  CommodityQuote _quote = demoQuotes.first;
  List<CommodityQuote> _quotes = enableDemoData ? demoQuotes : const [];
  final MarketDataRepository _repository = MarketDataRepository();
  late Future<List<PricePoint>> _history;
  String _period = '30 ngày';
  bool _salePrice = false;
  bool _loading = true;
  bool _requestFailed = false;
  MarketDataSource _dataSource = enableDemoData
      ? MarketDataSource.demo
      : MarketDataSource.empty;

  @override
  void initState() {
    super.initState();
    _history = _loadHistory();
    _loadQuotes();
  }

  Future<void> _loadQuotes() async {
    if (mounted) setState(() => _loading = true);
    final result = await _repository.loadLatest();
    if (!mounted) return;
    setState(() {
      _quotes = result.quotes;
      _dataSource = result.source;
      _requestFailed = result.requestFailed;
      if (_quotes.isNotEmpty) _quote = _quotes.first;
      _history = _loadHistory();
      _loading = false;
    });
  }

  Future<List<PricePoint>> _loadHistory() => _quote.isDemo
      ? Future.value(const <PricePoint>[])
      : _repository.history(
          commodityId: _quote.id,
          market: _quote.market,
          days: _daysFor(_period),
        );

  static int _daysFor(String period) => switch (period) {
    '7 ngày' => 7,
    '3 tháng' => 90,
    '1 năm' => 365,
    _ => 30,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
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
        IconButton(
          tooltip: 'Tùy chỉnh biểu đồ',
          onPressed: _showSettings,
          icon: const Icon(Icons.tune_rounded),
        ),
      ],
    ),
    body: ScreenBody(
      child: _quotes.isEmpty
          ? _loading
                ? const Center(child: CircularProgressIndicator())
                : Card(
                    child: Column(
                      children: [
                        EmptyState(
                          title: _requestFailed
                              ? 'Không tải được giá'
                              : 'Chưa có dữ liệu giá',
                          message: _requestFailed
                              ? 'Kiểm tra mạng rồi thử tải lại.'
                              : 'Giá sẽ xuất hiện sau khi backend đồng bộ dữ liệu.',
                          icon: _requestFailed
                              ? Icons.cloud_off_outlined
                              : Icons.show_chart_rounded,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: OutlinedButton.icon(
                            onPressed: _loadQuotes,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Thử lại'),
                          ),
                        ),
                      ],
                    ),
                  )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<CommodityQuote>(
                        value: _quote,
                        isExpanded: true,
                        items: _quotes
                            .map(
                              (quote) => DropdownMenuItem(
                                value: quote,
                                child: Row(
                                  children: [
                                    Icon(
                                      quote.icon,
                                      size: 20,
                                      color: AppColors.darkGold,
                                    ),
                                    const SizedBox(width: 9),
                                    Text(quote.name),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => setState(() {
                          _quote = value ?? _quote;
                          _history = _loadHistory();
                        }),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            DemoBadge(
                              text: switch (_dataSource) {
                                MarketDataSource.live =>
                                  _quote.source.isEmpty
                                      ? 'Giá cập nhật'
                                      : _quote.source,
                                MarketDataSource.cached => 'Đã lưu trên máy',
                                MarketDataSource.demo => 'Giá minh họa',
                                MarketDataSource.empty => 'Chưa có dữ liệu',
                                MarketDataSource.unavailable => 'Mất kết nối',
                              },
                            ),
                            const Spacer(),
                            if (_quote.isDemo)
                              PopupMenuButton<String>(
                                initialValue: _salePrice ? 'Bán' : 'Mua',
                                onSelected: (value) =>
                                    setState(() => _salePrice = value == 'Bán'),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'Mua',
                                    child: Text('Giá thu mua'),
                                  ),
                                  PopupMenuItem(
                                    value: 'Bán',
                                    child: Text('Giá bán tham khảo'),
                                  ),
                                ],
                                child: Row(
                                  children: [
                                    Text(
                                      _salePrice
                                          ? 'Giá bán minh họa'
                                          : 'Giá thu mua',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                    ),
                                  ],
                                ),
                              )
                            else
                              const Text(
                                'Giá thu mua',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                          ],
                        ),
                        const SizedBox(height: 13),
                        Text(
                          '${formatNumber(_quote.price + (_salePrice && _quote.isDemo ? 500 : 0))} đ/${_quote.unit}',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        _quote.isDemo && _quote.hasChange
                            ? const PriceMovement(
                                value: '+8.500 (+9,44%) trong 30 ngày',
                              )
                            : !_quote.hasChange
                            ? const Text(
                                'Nguồn chưa cung cấp mức tăng/giảm',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              )
                            : PriceMovement(
                                value:
                                    '${_quote.change > 0 ? '+' : '−'}${formatNumber(_quote.change.abs())} đ',
                                positive: _quote.positive,
                              ),
                        const SizedBox(height: 18),
                        if (_quote.isDemo)
                          SizedBox(
                            height: 235,
                            child: _HistoricalChart(
                              seed: _quote.price.toDouble(),
                            ),
                          )
                        else
                          SizedBox(
                            height: 235,
                            child: FutureBuilder<List<PricePoint>>(
                              future: _history,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                final points =
                                    snapshot.data ?? const <PricePoint>[];
                                if (points.length > 1) {
                                  return _ActualHistoryChart(points: points);
                                }
                                return Center(
                                  child: EmptyState(
                                    title: points.length == 1
                                        ? 'Mới có một mốc giá'
                                        : 'Chưa có chuỗi lịch sử',
                                    message: points.length == 1
                                        ? 'Cần thêm các mốc giá theo thời gian để vẽ biểu đồ.'
                                        : 'Giá hiện tại vẫn được hiển thị; chưa có đủ mốc lịch sử để vẽ.',
                                    icon: Icons.show_chart_rounded,
                                  ),
                                );
                              },
                            ),
                          ),
                        if (_quote.isDemo)
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '01/11',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                '07/11',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                '13/11',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                '19/11',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                '25/11',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 7,
                  children: ['7 ngày', '30 ngày', '3 tháng', '1 năm']
                      .map(
                        (period) => ChoiceChip(
                          label: Text(period),
                          selected: _period == period,
                          onSelected: (_) => setState(() {
                            _period = period;
                            _history = _loadHistory();
                          }),
                        ),
                      )
                      .toList(),
                ),
                const SectionTitle('Thống kê biến động'),
                Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        label: 'Cao nhất',
                        value: '—',
                        icon: Icons.north_rounded,
                        tint: AppColors.softGreen,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MetricCard(
                        label: 'Thấp nhất',
                        value: '—',
                        icon: Icons.south_rounded,
                        tint: AppColors.lightGold,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        label: 'Thời gian',
                        value: _period,
                        icon: Icons.calendar_month_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MetricCard(
                        label: 'Xu hướng',
                        value: _quote.isDemo
                            ? 'Tăng nhẹ'
                            : _quote.change > 0
                            ? 'Tăng'
                            : _quote.change < 0
                            ? 'Giảm'
                            : 'Chưa đủ dữ liệu',
                        icon: Icons.trending_up_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => const SafeArea(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: EmptyState(
                          title: 'Lịch sử giá dạng bảng',
                          message: 'Bảng dữ liệu theo ngày sẽ xuất hiện sau khi kết nối nguồn lịch sử giá.',
                          icon: Icons.table_chart_outlined,
                        ),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.table_chart_outlined),
                  label: const Text('Xem lịch sử dạng bảng'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              ],
            ),
    ),
  );

  void _showSettings() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setModalState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tùy chỉnh biểu đồ',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 15),
              const Text('Khoảng thời gian'),
              const SizedBox(height: 5),
              Wrap(
                spacing: 6,
                children: ['7 ngày', '30 ngày', '3 tháng', '1 năm']
                    .map(
                      (period) => ChoiceChip(
                        label: Text(period),
                        selected: _period == period,
                        onSelected: (_) => setModalState(
                          () => setState(() {
                            _period = period;
                            _history = _loadHistory();
                          }),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Hiển thị giá bán tham khảo'),
                value: _salePrice,
                onChanged: (value) =>
                    setModalState(() => setState(() => _salePrice = value)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _HistoricalChart extends StatelessWidget {
  const _HistoricalChart({required this.seed});
  final double seed;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _ChartPainter(seed), child: const SizedBox.expand());
}

class _ActualHistoryChart extends StatelessWidget {
  const _ActualHistoryChart({required this.points});
  final List<PricePoint> points;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ActualHistoryPainter(points),
    child: const SizedBox.expand(),
  );
}

class _ActualHistoryPainter extends CustomPainter {
  const _ActualHistoryPainter(this.points);
  final List<PricePoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var index = 0; index < 5; index++) {
      final y = size.height * index / 4;
      canvas.drawLine(Offset(38, y), Offset(size.width, y), grid);
    }
    final values = points.map((point) => point.price).toList();
    final minimum = values.reduce((a, b) => a < b ? a : b);
    final maximum = values.reduce((a, b) => a > b ? a : b);
    final span = maximum == minimum
        ? maximum.abs() * .04 + 1
        : maximum - minimum;
    final low = minimum - span * .05;
    final chartPoints = <Offset>[];
    for (var index = 0; index < points.length; index++) {
      chartPoints.add(
        Offset(
          40 + (size.width - 45) * index / (points.length - 1),
          size.height *
              (1 - ((points[index].price - low) / (span * 1.1))).clamp(
                .04,
                .96,
              ),
        ),
      );
    }
    final path = Path()..moveTo(chartPoints.first.dx, chartPoints.first.dy);
    for (final point in chartPoints.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    final area = Path.from(path)
      ..lineTo(chartPoints.last.dx, size.height)
      ..lineTo(chartPoints.first.dx, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x8865A64E), Color(0x0565A64E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.freshGreen
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(chartPoints.last, 5, Paint()..color = AppColors.green);
  }

  @override
  bool shouldRepaint(covariant _ActualHistoryPainter oldDelegate) =>
      oldDelegate.points != points;
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter(this.seed);
  final double seed;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    final labels = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < 5; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(40, y), Offset(size.width, y), grid);
      labels.text = TextSpan(
        text: '${100 - i * 2}.000',
        style: const TextStyle(color: AppColors.muted, fontSize: 9),
      );
      labels.layout();
      labels.paint(canvas, Offset(0, y - 6));
    }
    const history = [
      .78,
      .68,
      .73,
      .57,
      .63,
      .43,
      .53,
      .36,
      .48,
      .29,
      .38,
      .2,
      .26,
      .1,
      .18,
      .04,
    ];
    final points = <Offset>[];
    for (var index = 0; index < history.length; index++) {
      final noise = ((seed.toInt() + index * 5) % 9 - 4) / 200;
      points.add(
        Offset(
          46 + (size.width - 52) * index / (history.length - 1),
          size.height * (history[index] + noise).clamp(.03, .9),
        ),
      );
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      final mid = (a.dx + b.dx) / 2;
      path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    final fill = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x8865A64E), Color(0x0565A64E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.freshGreen
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(points.last, 5, Paint()..color = AppColors.green);
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
