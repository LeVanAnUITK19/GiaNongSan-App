import 'package:flutter/material.dart';

import '../../core/app_store.dart';
import '../../core/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.store});
  final AppStore store;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  String _region = 'Đắk Lắk';
  final Set<String> _commodities = {'Cà phê', 'Hồ tiêu'};

  static const _headings = [
    'Giá nông sản\nmỗi ngày',
    'Theo sát mùa vụ\ncủa gia đình',
    'Nhắc lịch chăm sóc\nđúng lúc',
  ];
  static const _captions = [
    'Tham khảo biến động giá và so sánh các khu vực thuận tiện hơn.',
    'Ghi nhật ký, theo dõi chi phí, thu hoạch và kết quả sản xuất ngay trên điện thoại.',
    'Tạo việc cần làm và nhắc chăm sóc theo lịch bạn lựa chọn.',
  ];
  static const _icons = [
    Icons.show_chart_rounded,
    Icons.grass_rounded,
    Icons.notifications_active_outlined,
  ];

  Future<void> _finish() => widget.store.finishOnboarding();

  void _next() {
    if (_page == 2) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/backgrounds/onboarding-coffee.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: .03),
                  Colors.white.withValues(alpha: .16),
                  const Color(0xFFF8F7E9).withValues(alpha: .93),
                ],
                stops: const [0, .38, 1],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .86),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Image.asset(
                          'assets/branding/logo.png',
                          width: 38,
                          height: 38,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Nông Sản Việt',
                          style: TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _finish,
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: .78),
                          foregroundColor: AppColors.darkGreen,
                        ),
                        child: const Text('Bỏ qua'),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: size.height * .25),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: 3,
                    onPageChanged: (index) => setState(() => _page = index),
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(22, 23, 22, 20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .94),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: Colors.white),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x22304220),
                                blurRadius: 28,
                                offset: Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.softGreen,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Icon(
                                      _icons[index],
                                      color: AppColors.green,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '0${index + 1} / 03',
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 17),
                              Text(
                                _headings[index],
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      height: 1.12,
                                      color: AppColors.darkGreen,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _captions[index],
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      height: 1.45,
                                      color: AppColors.muted,
                                    ),
                              ),
                              if (index == 2) ...[
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  initialValue: _region,
                                  decoration: const InputDecoration(
                                    labelText: 'Khu vực quan tâm (tùy chọn)',
                                    prefixIcon: Icon(
                                      Icons.location_on_outlined,
                                    ),
                                  ),
                                  items:
                                      const [
                                            'Đắk Lắk',
                                            'Gia Lai',
                                            'Lâm Đồng',
                                            'Đồng Nai',
                                            'Cần Thơ',
                                          ]
                                          .map(
                                            (value) => DropdownMenuItem(
                                              value: value,
                                              child: Text(value),
                                            ),
                                          )
                                          .toList(),
                                  onChanged: (value) => setState(
                                    () => _region = value ?? _region,
                                  ),
                                ),
                                const SizedBox(height: 13),
                                const Text(
                                  'Nông sản bạn quan tâm',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 5),
                                Wrap(
                                  spacing: 6,
                                  children:
                                      [
                                        'Cà phê',
                                        'Hồ tiêu',
                                        'Lúa gạo',
                                        'Sầu riêng',
                                      ].map((name) {
                                        final selected = _commodities.contains(
                                          name,
                                        );
                                        return FilterChip(
                                          label: Text(name),
                                          selected: selected,
                                          onSelected: (value) => setState(() {
                                            value
                                                ? _commodities.add(name)
                                                : _commodities.remove(name);
                                          }),
                                        );
                                      }).toList(),
                                ),
                              ],
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Row(
                                    children: List.generate(
                                      3,
                                      (dot) => AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        width: dot == _page ? 22 : 7,
                                        height: 7,
                                        margin: const EdgeInsets.only(right: 5),
                                        decoration: BoxDecoration(
                                          color: dot == _page
                                              ? AppColors.green
                                              : AppColors.border,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  FilledButton.icon(
                                    onPressed: _next,
                                    icon: Icon(
                                      _page == 2
                                          ? Icons.arrow_forward_rounded
                                          : Icons.chevron_right_rounded,
                                    ),
                                    label: Text(
                                      _page == 2 ? 'Bắt đầu' : 'Tiếp tục',
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.green,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(140, 50),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
