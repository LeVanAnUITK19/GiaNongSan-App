import 'package:flutter/material.dart';

import '../../core/app_store.dart';
import '../../core/app_theme.dart';
import '../../core/commodity_assets.dart';
import '../../core/market_data.dart';
import '../../core/widgets.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});
  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  String _group = 'Tất cả';
  String _region = 'Toàn quốc';
  String _query = '';
  bool _international = false;
  final Set<String> _compare = {};
  final MarketDataRepository _repository = MarketDataRepository();
  List<CommodityQuote> _quotes = enableDemoData ? demoQuotes : const [];
  bool _loading = true;
  bool _requestFailed = false;
  MarketDataSource _dataSource = enableDemoData
      ? MarketDataSource.demo
      : MarketDataSource.empty;

  @override
  void initState() {
    super.initState();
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
      if (_region != 'Toàn quốc' &&
          !_quotes.any((quote) => quote.market == _region)) {
        _region = 'Toàn quốc';
      }
      _loading = false;
    });
  }

  List<CommodityQuote> get _filtered => _quotes.where((quote) {
    final groupMatch = _group == 'Tất cả' || quote.group == _group;
    final regionMatch =
        _region == 'Toàn quốc' ||
        quote.market == _region ||
        quote.market == 'Toàn quốc';
    final queryMatch = quote.name.toLowerCase().contains(
      _query.toLowerCase().trim(),
    );
    return groupMatch && regionMatch && queryMatch;
  }).toList();

  List<String> get _regions => [
    'Toàn quốc',
    ...(_quotes
        .map((quote) => quote.market)
        .where((market) => market.isNotEmpty && market != 'Toàn quốc')
        .toSet()
        .toList()
      ..sort()),
  ];

  String get _sourceLabel => switch (_dataSource) {
    MarketDataSource.live => 'Giá từ Nông Sản 360',
    MarketDataSource.cached => 'Đã lưu trên máy',
    MarketDataSource.demo => 'Giá minh họa',
    MarketDataSource.empty => 'Chưa có dữ liệu',
    MarketDataSource.unavailable => 'Mất kết nối',
  };

  @override
  Widget build(BuildContext context) {
    final groups = [
      'Tất cả',
      'Cà phê',
      'Hồ tiêu',
      'Lúa gạo',
      'Trái cây',
      'Chăn nuôi',
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bảng giá nông sản'),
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
            tooltip: 'So sánh giá',
            onPressed: _openComparison,
            icon: Badge(
              label: Text('${_compare.length}'),
              isLabelVisible: _compare.isNotEmpty,
              child: const Icon(Icons.compare_arrows_rounded),
            ),
          ),
        ],
      ),
      body: ScreenBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Trong nước'),
                  icon: Icon(Icons.flag_outlined),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Thế giới'),
                  icon: Icon(Icons.public_rounded),
                ),
              ],
              selected: {_international},
              onSelectionChanged: (value) =>
                  setState(() => _international = value.first),
            ),
            const SizedBox(height: 14),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Tìm nông sản...',
                prefixIcon: Icon(Icons.search_rounded),
                suffixIcon: Icon(Icons.tune_rounded),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 11),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: groups.length,
                separatorBuilder: (_, _) => const SizedBox(width: 7),
                itemBuilder: (context, index) => ChoiceChip(
                  label: Text(groups[index]),
                  selected: _group == groups[index],
                  onSelected: (_) => setState(() => _group = groups[index]),
                ),
              ),
            ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 8,
              runSpacing: 5,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: AppColors.green,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Khu vực',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _region,
                      isDense: true,
                      underline: const SizedBox.shrink(),
                      items: _regions
                          .map(
                            (region) => DropdownMenuItem(
                              value: region,
                              child: Text(formatMarketLabel(region)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _region = value ?? _region);
                      },
                    ),
                  ],
                ),
                DemoBadge(text: _sourceLabel),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Nông sản',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Text(
                  'Giá tham khảo',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_loading && _quotes.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 35),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_international)
              const Card(
                child: EmptyState(
                  title: 'Chưa kết nối giá quốc tế',
                  message: 'Giá quốc tế sẽ hiển thị khi backend có nguồn dữ liệu đã được cấp quyền.',
                  icon: Icons.public_rounded,
                ),
              )
            else if (_quotes.isEmpty)
              Card(
                child: Column(
                  children: [
                    EmptyState(
                      title: _requestFailed
                          ? 'Chưa kết nối được nguồn giá'
                          : 'Chưa có giá được đồng bộ',
                      message: _requestFailed
                          ? 'Kiểm tra kết nối mạng rồi thử tải lại.'
                          : 'Giá sẽ xuất hiện sau khi API đồng bộ dữ liệu vào Atlas.',
                      icon: _requestFailed
                          ? Icons.cloud_off_outlined
                          : Icons.price_change_outlined,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                      child: OutlinedButton.icon(
                        onPressed: _loading ? null : _loadQuotes,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Thử tải lại'),
                      ),
                    ),
                  ],
                ),
              )
            else if (_filtered.isEmpty)
              Card(
                child: EmptyState(
                  title: _query.isEmpty
                      ? 'Chưa có giá ở khu vực này'
                      : 'Không tìm thấy nông sản',
                  message: _query.isEmpty
                      ? 'Nguồn hiện chưa có bản ghi cho $_region.'
                      : 'Thử từ khóa hoặc nhóm nông sản khác.',
                  icon: Icons.search_off_rounded,
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < _filtered.length; i++) ...[
                      _QuoteRow(
                        quote: _filtered[i],
                        comparing: _compare.contains(_filtered[i].name),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CommodityDetailScreen(
                              quote: _filtered[i],
                              region: _filtered[i].market,
                            ),
                          ),
                        ),
                        onCompare: () => setState(() {
                          final name = _filtered[i].name;
                          _compare.contains(name)
                              ? _compare.remove(name)
                              : _compare.add(name);
                        }),
                      ),
                      if (i != _filtered.length - 1)
                        const Divider(height: 1, indent: 16),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Text(
              _quotes.any((quote) => quote.isDemo)
                  ? 'Thông tin giá trong màn hình này là dữ liệu minh họa, không phải báo giá giao dịch.'
                  : 'Giá thực tế có thể khác theo chất lượng, địa phương, thời điểm và điều kiện mua bán.',
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openComparison() {
    if (_compare.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chọn ít nhất 2 nông sản để so sánh.')),
      );
      return;
    }
    final selected = _quotes
        .where((quote) => _compare.contains(quote.name))
        .toList();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'So sánh giá • $_region',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              for (final quote in selected)
                ListTile(
                  leading: CommodityImage(
                    id: quote.id,
                    name: quote.name,
                    fallbackIcon: quote.icon,
                    size: 40,
                  ),
                  title: Text(
                    quote.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${formatNumber(quote.price)} đ/${quote.unit}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      if (quote.hasChange)
                        PriceMovement(
                          value:
                              '${quote.change > 0 ? '+' : ''}${formatNumber(quote.change)}',
                          positive: quote.positive,
                        )
                      else
                        const Text(
                          'Chưa có biến động',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              const Text(
                'Giá tham khảo theo dữ liệu đang có trong ứng dụng.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuoteRow extends StatelessWidget {
  const _QuoteRow({
    required this.quote,
    required this.comparing,
    required this.onTap,
    required this.onCompare,
  });
  final CommodityQuote quote;
  final bool comparing;
  final VoidCallback onTap;
  final VoidCallback onCompare;

  @override
  Widget build(BuildContext context) => ListTile(
    minVerticalPadding: 8,
    onTap: onTap,
    leading: CommodityImage(
      id: quote.id,
      name: quote.name,
      fallbackIcon: quote.icon,
      size: 48,
    ),
    title: Text(
      quote.name,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
    ),
    subtitle: Text(
      quote.isDemo
          ? 'Dữ liệu minh họa • không phải giá giao dịch'
          : '${formatMarketLabel(quote.market)} • ${quote.source.isEmpty ? 'Nguồn chưa rõ' : quote.source} • ${quote.isCached ? 'Đã lưu' : 'Cập nhật ${formatDate(quote.observedAt ?? DateTime.now())}'}',
      style: const TextStyle(fontSize: 11, color: AppColors.muted),
    ),
    trailing: SizedBox(
      width: 108,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${formatNumber(quote.price)} đ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                if (quote.hasChange)
                  PriceMovement(
                    value:
                        '${quote.change > 0 ? '+' : '−'}${formatNumber(quote.change.abs())}',
                    positive: quote.positive,
                  )
                else
                  const Text(
                    'Chưa có biến động',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: AppColors.muted),
                  ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: comparing ? 'Bỏ chọn so sánh' : 'So sánh',
            onPressed: onCompare,
            icon: Icon(
              comparing ? Icons.check_circle_rounded : Icons.add_circle_outline,
              color: comparing ? AppColors.green : AppColors.muted,
              size: 20,
            ),
          ),
        ],
      ),
    ),
  );
}

class CommodityDetailScreen extends StatefulWidget {
  const CommodityDetailScreen({
    super.key,
    required this.quote,
    required this.region,
  });
  final CommodityQuote quote;
  final String region;
  @override
  State<CommodityDetailScreen> createState() => _CommodityDetailScreenState();
}

class _CommodityDetailScreenState extends State<CommodityDetailScreen> {
  bool _favorite = false;
  int _range = 1;
  final _alertController = TextEditingController();
  final MarketDataRepository _repository = MarketDataRepository();
  late Future<List<PricePoint>> _history;

  @override
  void initState() {
    super.initState();
    _history = _loadHistory();
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    final favorites = await SavedMarketPreferences.favorites();
    if (mounted) {
      setState(() {
        _favorite = favorites.any(
          (item) =>
              item.id == widget.quote.id && item.market == widget.quote.market,
        );
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final saved = await SavedMarketPreferences.toggleFavorite(widget.quote);
    if (mounted) setState(() => _favorite = saved);
  }

  Future<List<PricePoint>> _loadHistory() => widget.quote.isDemo
      ? Future.value(const <PricePoint>[])
      : _repository.history(
          commodityId: widget.quote.id,
          market: widget.quote.market,
          days: _range == 0
              ? 7
              : _range == 1
              ? 30
              : 90,
        );

  @override
  void dispose() {
    _alertController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = widget.quote;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết nông sản'),
        actions: [
          IconButton(
            tooltip: 'Yêu thích',
            onPressed: _toggleFavorite,
            icon: Icon(
              _favorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: _favorite ? AppColors.negative : null,
            ),
          ),
          IconButton(
            tooltip: 'Tạo cảnh báo',
            onPressed: _createAlert,
            icon: const Icon(Icons.notifications_active_outlined),
          ),
        ],
      ),
      body: ScreenBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CommodityImage(
                          id: quote.id,
                          name: quote.name,
                          fallbackIcon: quote.icon,
                          size: 50,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                quote.name,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                              Text(
                                'Giá tham khảo • ${widget.region}',
                                style: const TextStyle(color: AppColors.muted),
                              ),
                            ],
                          ),
                        ),
                        if (quote.isDemo) const DemoBadge(text: 'Minh họa'),
                        if (quote.isCached) const DemoBadge(text: 'Đã lưu'),
                      ],
                    ),
                    const SizedBox(height: 21),
                    Text(
                      '${formatNumber(quote.price)} đ/${quote.unit}',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: AppColors.darkGreen,
                          ),
                    ),
                    const SizedBox(height: 6),
                    if (quote.hasChange)
                      PriceMovement(
                        value:
                            '${quote.change > 0 ? '+' : '−'}${formatNumber(quote.change.abs())} đ',
                        positive: quote.positive,
                      )
                    else
                      const Text(
                        'Nguồn chưa cung cấp mức tăng/giảm.',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _DetailInfo(
                            label: 'Khu vực',
                            value: formatMarketLabel(quote.market),
                          ),
                        ),
                        Expanded(
                          child: _DetailInfo(
                            label: 'Đơn vị',
                            value: 'đ/${quote.unit}',
                          ),
                        ),
                        Expanded(
                          child: _DetailInfo(
                            label: 'Nguồn',
                            value: quote.isDemo
                                ? 'Dữ liệu demo'
                                : quote.source.isEmpty
                                ? 'Chưa rõ'
                                : quote.source,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 15,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Thời điểm ghi nhận: ${formatDate(quote.observedAt ?? DateTime.now())}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SectionTitle('Biến động giá'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Giá theo thời gian',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        DropdownButton<int>(
                          value: _range,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 0, child: Text('7 ngày')),
                            DropdownMenuItem(value: 1, child: Text('30 ngày')),
                            DropdownMenuItem(value: 2, child: Text('3 tháng')),
                          ],
                          onChanged: (value) => setState(() {
                            _range = value ?? 1;
                            _history = _loadHistory();
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 190,
                      child: quote.isDemo
                          ? _DemoLineChart(seed: quote.price.toDouble())
                          : FutureBuilder<List<PricePoint>>(
                              future: _history,
                              builder: (context, snapshot) =>
                                  snapshot.data != null &&
                                      snapshot.data!.length > 1
                                  ? _ActualLineChart(points: snapshot.data!)
                                  : snapshot.connectionState ==
                                        ConnectionState.waiting
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : EmptyState(
                                      title: snapshot.data?.length == 1
                                          ? 'Mới có một mốc giá'
                                          : 'Chưa có chuỗi lịch sử',
                                      message: snapshot.data?.length == 1
                                          ? 'Cần thêm các mốc giá theo thời gian để vẽ biểu đồ.'
                                          : 'Giá hiện tại vẫn được hiển thị. Lịch sử sẽ xuất hiện khi nguồn có thêm bản ghi.',
                                      icon: Icons.show_chart_rounded,
                                    ),
                            ),
                    ),
                    if (quote.isDemo)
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
                            '10/11',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '20/11',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '30/11',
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
            const SectionTitle('Giá theo khu vực'),
            if (quote.isDemo)
              Card(
                child: Column(
                  children: [
                    for (final location in ['Đắk Lắk', 'Gia Lai', 'Lâm Đồng'])
                      ListTile(
                        leading: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.green,
                        ),
                        title: Text(location),
                        trailing: Text(
                          '${formatNumber(quote.price + (['Đắk Lắk', 'Gia Lai', 'Lâm Đồng'].indexOf(location) - 1) * 400)} đ/${quote.unit}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 15),
            Text(
              quote.isDemo
                  ? 'Giá minh họa dùng để xem bố cục. Giá giao dịch thực tế cần được xác nhận tại địa phương.'
                  : 'Giá tham khảo; xác nhận với đơn vị thu mua tại địa phương trước khi giao dịch.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.muted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createAlert() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cảnh báo giá'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nhắc khi giá ${widget.quote.name} cao hơn mức bạn chọn.'),
            const SizedBox(height: 13),
            TextField(
              controller: _alertController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Mức giá (đ/${widget.quote.unit})',
                prefixIcon: const Icon(Icons.notifications_active_outlined),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Ngưỡng sẽ lưu trên thiết bị. Nhắc khi giá thay đổi cần nguồn giá và thông báo hệ điều hành.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Lưu cảnh báo'),
          ),
        ],
      ),
    );
    if (result != true || !mounted) return;
    final threshold = int.tryParse(
      _alertController.text.replaceAll(RegExp(r'[, .]'), '').trim(),
    );
    if (threshold == null || threshold <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nhập mức giá hợp lệ lớn hơn 0.')),
      );
      return;
    }
    await SavedMarketPreferences.savePriceAlert(widget.quote, threshold);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã lưu ngưỡng trên thiết bị. Thông báo sẽ hoạt động khi nguồn giá và quyền thông báo được kết nối.',
          ),
        ),
      );
    }
  }
}

class _DetailInfo extends StatelessWidget {
  const _DetailInfo({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      const SizedBox(height: 4),
      Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
      ),
    ],
  );
}

class _DemoLineChart extends StatelessWidget {
  const _DemoLineChart({this.seed = 100});
  final double seed;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _LineChartPainter(color: AppColors.freshGreen, seed: seed),
    child: const SizedBox.expand(),
  );
}

class _ActualLineChart extends StatelessWidget {
  const _ActualLineChart({required this.points});
  final List<PricePoint> points;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ActualLinePainter(points),
    child: const SizedBox.expand(),
  );
}

class _ActualLinePainter extends CustomPainter {
  const _ActualLinePainter(this.points);
  final List<PricePoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var row = 0; row < 4; row++) {
      final y = size.height * row / 3;
      canvas.drawLine(Offset.zero.translate(0, y), Offset(size.width, y), grid);
    }
    final prices = points.map((point) => point.price).toList();
    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.reduce((a, b) => a > b ? a : b);
    final spread = maxPrice - minPrice;
    final range = spread == 0 ? (maxPrice.abs() * .02 + 1) : spread;
    final low = minPrice - (range * .08);
    final pointsOnCanvas = <Offset>[];
    for (var index = 0; index < points.length; index++) {
      final x = size.width * index / (points.length - 1);
      final normalized = (points[index].price - low) / (range * 1.16);
      pointsOnCanvas.add(
        Offset(x, size.height * (1 - normalized).clamp(0.04, .96)),
      );
    }
    final line = Path()
      ..moveTo(pointsOnCanvas.first.dx, pointsOnCanvas.first.dy);
    for (final point in pointsOnCanvas.skip(1)) {
      line.lineTo(point.dx, point.dy);
    }
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          colors: [
            AppColors.freshGreen.withValues(alpha: .25),
            AppColors.freshGreen.withValues(alpha: .02),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.freshGreen
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(pointsOnCanvas.last, 5, Paint()..color = AppColors.green);
  }

  @override
  bool shouldRepaint(covariant _ActualLinePainter oldDelegate) =>
      oldDelegate.points != points;
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({required this.color, required this.seed});
  final Color color;
  final double seed;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    const values = [
      .60,
      .54,
      .61,
      .48,
      .50,
      .38,
      .45,
      .35,
      .37,
      .24,
      .29,
      .17,
      .21,
      .08,
    ];
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final wiggle = ((seed.toInt() + i * 17) % 11 - 5) / 190;
      points.add(
        Offset(
          size.width * i / (values.length - 1),
          size.height * (values[i] + wiggle).clamp(.05, .92),
        ),
      );
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final next = points[i];
      final controlX = (previous.dx + next.dx) / 2;
      path.cubicTo(controlX, previous.dy, controlX, next.dy, next.dx, next.dy);
    }
    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          colors: [color.withValues(alpha: .28), color.withValues(alpha: .01)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(points.last, 5, Paint()..color = AppColors.green);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.color != color;
}
