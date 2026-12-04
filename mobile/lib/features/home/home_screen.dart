import 'package:flutter/material.dart';

import '../../core/app_store.dart';
import '../../core/app_theme.dart';
import '../../core/commodity_assets.dart';
import '../../core/market_data.dart';
import '../../core/widgets.dart';
import '../seasons/season_screens.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store, required this.openTab});
  final AppStore store;
  final ValueChanged<int> openTab;

  @override
  Widget build(BuildContext context) {
    final firstName = 'nhà nông';
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/branding/logo.png',
                width: 42,
                height: 42,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nông Sản Việt',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    'Cập nhật giá mỗi ngày',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Thông báo',
            onPressed: () => _showNotice(context),
            icon: const Badge(
              smallSize: 8,
              child: Icon(Icons.notifications_none_rounded),
            ),
          ),
        ],
      ),
      body: ScreenBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Chào buổi sáng, $firstName 👋',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Cùng xem nhanh thị trường và mùa vụ của bạn.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => openTab(1),
              borderRadius: BorderRadius.circular(15),
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: AppColors.muted),
                    SizedBox(width: 10),
                    Text(
                      'Tìm nông sản, khu vực...',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 17),
            _HomeMarketPanel(onTap: () => openTab(1)),
            const SectionTitle('Truy cập nhanh'),
            Row(
              children: [
                _QuickAction(
                  icon: Icons.receipt_long_rounded,
                  label: 'Bảng giá',
                  color: AppColors.green,
                  onTap: () => openTab(1),
                ),
                _QuickAction(
                  icon: Icons.show_chart_rounded,
                  label: 'Biểu đồ',
                  color: AppColors.darkGold,
                  onTap: () => openTab(2),
                ),
                _QuickAction(
                  icon: Icons.grass_rounded,
                  label: 'Mùa vụ',
                  color: AppColors.green,
                  onTap: () => openTab(3),
                ),
                _QuickAction(
                  icon: Icons.calculate_outlined,
                  label: 'Tiện ích',
                  color: AppColors.darkGold,
                  onTap: () => openTab(4),
                ),
              ],
            ),
            const SectionTitle('Mùa vụ của bạn', trailing: 'Mở mùa vụ'),
            _HomeSeasonCard(store: store, openTab: openTab),
            const SizedBox(height: 16),
            const _PriceDisclaimer(),
          ],
        ),
      ),
    );
  }

  void _showNotice(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => const SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 8, 22, 28),
        child: EmptyState(
          title: 'Bạn đã cập nhật',
          message: 'Thông báo giá và nhắc lịch sẽ xuất hiện tại đây khi được bật trong ứng dụng.',
          icon: Icons.notifications_none_rounded,
        ),
      ),
    ),
  );
}

class _HomeMarketPanel extends StatefulWidget {
  const _HomeMarketPanel({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_HomeMarketPanel> createState() => _HomeMarketPanelState();
}

class _HomeMarketPanelState extends State<_HomeMarketPanel> {
  final _repository = MarketDataRepository();
  List<CommodityQuote> _quotes = enableDemoData ? demoQuotes : const [];
  bool _loading = true;
  bool _requestFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    final result = await _repository.loadLatest();
    if (mounted) {
      setState(() {
        _quotes = result.quotes;
        _requestFailed = result.requestFailed;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (_quotes.isEmpty)
        Card(
          color: AppColors.darkGreen,
          child: InkWell(
            onTap: _loading ? null : _load,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GIÁ THỊ TRƯỜNG',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Theo dõi giá nông sản',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _loading
                              ? 'Đang lấy giá mới nhất…'
                              : _requestFailed
                              ? 'Không kết nối được. Chạm để thử lại.'
                              : 'Chưa có giá được đồng bộ. Chạm để tải lại.',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_loading)
                    const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.gold,
                      ),
                    )
                  else
                    const Icon(
                      Icons.refresh_rounded,
                      color: AppColors.gold,
                      size: 30,
                    ),
                ],
              ),
            ),
          ),
        )
      else
        _MarketSummaryHero(quote: _quotes.first, onTap: widget.onTap),
      SectionTitle(
        'Giá nông sản nổi bật',
        trailing: 'Xem tất cả',
        onTap: widget.onTap,
      ),
      if (_quotes.isEmpty)
        Card(
          child: Column(
            children: [
              EmptyState(
                title: _requestFailed
                    ? 'Không tải được giá'
                    : 'Chưa có giá trong hệ thống',
                message: _requestFailed ? 'Giữ kết nối mạng và thử tải lại.' : 'Giá sẽ hiện tại đây sau khi nguồn được đồng bộ vào Atlas.',
                icon: _requestFailed
                    ? Icons.cloud_off_outlined
                    : Icons.price_change_outlined,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : _load,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Tải lại giá'),
                ),
              ),
            ],
          ),
        )
      else
        _HomeQuoteRows(quotes: _quotes.take(4).toList()),
    ],
  );
}

class _MarketSummaryHero extends StatelessWidget {
  const _MarketSummaryHero({required this.quote, required this.onTap});
  final CommodityQuote quote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkGreen, AppColors.green],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3328643C),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'GIÁ THỊ TRƯỜNG',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          letterSpacing: .7,
                        ),
                      ),
                    ),
                    if (quote.isDemo) const DemoBadge(text: 'Giá minh họa'),
                    if (quote.isCached) const DemoBadge(text: 'Đã lưu'),
                    if (!quote.isDemo && !quote.isCached)
                      DemoBadge(
                        text: quote.source.isEmpty ? 'Giá API' : quote.source,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  quote.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${formatNumber(quote.price)} đ/${quote.unit}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (quote.hasChange) ...[
                  const SizedBox(height: 5),
                  PriceMovement(
                    value:
                        '${quote.change > 0 ? '+' : '−'}${formatNumber(quote.change.abs())}',
                    positive: quote.positive,
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  '${formatMarketLabel(quote.market)} • ${formatDate(quote.observedAt ?? DateTime.now())}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Xem bảng giá  →',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CommodityImage(
            id: quote.id,
            name: quote.name,
            fallbackIcon: quote.icon,
            size: 72,
            radius: 16,
          ),
        ],
      ),
    ),
  );
}

class _HomeQuoteRows extends StatelessWidget {
  const _HomeQuoteRows({required this.quotes});
  final List<CommodityQuote> quotes;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (var i = 0; i < quotes.length; i++) ...[
          ListTile(
            minVerticalPadding: 5,
            leading: CommodityImage(
              id: quotes[i].id,
              name: quotes[i].name,
              fallbackIcon: quotes[i].icon,
              size: 48,
            ),
            title: Text(
              quotes[i].name,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: Text(
              quotes[i].isDemo
                  ? 'Dữ liệu minh họa • không phải giá giao dịch'
                  : '${formatMarketLabel(quotes[i].market)} • ${quotes[i].source.isEmpty ? 'Nguồn chưa rõ' : quotes[i].source} • ${formatDate(quotes[i].observedAt ?? DateTime.now())}${quotes[i].isCached ? ' • Đã lưu' : ''}',
              style: const TextStyle(fontSize: 11),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${formatNumber(quotes[i].price)} đ/${quotes[i].unit}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                if (quotes[i].hasChange)
                  PriceMovement(
                    value:
                        '${quotes[i].change > 0 ? '+' : '−'}${formatNumber(quotes[i].change.abs())}',
                    positive: quotes[i].positive,
                  ),
              ],
            ),
          ),
          if (i != quotes.length - 1) const Divider(height: 1, indent: 58),
        ],
      ],
    ),
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.only(right: 7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Column(
              children: [
                Icon(icon, color: color, size: 25),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _HomeSeasonCard extends StatelessWidget {
  const _HomeSeasonCard({required this.store, required this.openTab});
  final AppStore store;
  final ValueChanged<int> openTab;

  @override
  Widget build(BuildContext context) {
    if (store.seasons.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const EmptyState(
                title: 'Bắt đầu quản lý mùa vụ',
                message: 'Tạo mùa vụ để ghi nhật ký, chi phí, thu hoạch và bán hàng.',
              ),
              FilledButton.icon(
                onPressed: () => openTab(3),
                icon: const Icon(Icons.add),
                label: const Text('Tạo mùa vụ đầu tiên'),
              ),
            ],
          ),
        ),
      );
    }
    final season = store.seasons.first;
    final remaining = season.harvestAt.difference(DateTime.now()).inDays;
    final totalDays = season.harvestAt.difference(season.sowingAt).inDays;
    final elapsed = DateTime.now()
        .difference(season.sowingAt)
        .inDays
        .clamp(0, totalDays);
    final progress = totalDays <= 0 ? 0.0 : elapsed / totalDays;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SeasonDetailScreen(store: store, season: season),
        ),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CommodityImage(
                    name: season.crop,
                    fallbackIcon: Icons.eco_rounded,
                    size: 44,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          season.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '${season.crop} • ${season.region}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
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
              const SizedBox(height: 15),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 9,
                  backgroundColor: AppColors.softGreen,
                  color: AppColors.freshGreen,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '$remaining ngày đến thu hoạch dự kiến',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceDisclaimer extends StatelessWidget {
  const _PriceDisclaimer();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: AppColors.lightGold.withValues(alpha: .72),
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Text(
      'Nông Sản Việt cung cấp thông tin giá tham khảo. Giá thực tế có thể thay đổi theo địa phương, chất lượng và thời điểm giao dịch.',
      style: TextStyle(color: AppColors.darkGold, fontSize: 11, height: 1.4),
    ),
  );
}
