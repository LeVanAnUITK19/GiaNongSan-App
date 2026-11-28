import 'package:flutter/material.dart';

import '../../core/app_store.dart';
import '../../core/app_theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.store});

  final AppStore store;

  static const _benefits = [
    'Cập nhật giá nông sản nhanh, chính xác',
    'Xem biểu đồ biến động theo thời gian',
    'Quản lý mùa vụ và nhật ký canh tác',
    'Công cụ tính toán, so sánh và dự báo',
    'Cảnh báo giá và biến động thị trường',
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/backgrounds/onboarding-coffee.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x1AFFFFFF),
                  Color(0x08FFFFFF),
                  Color(0x22FFFFFF),
                ],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(26, 20, 26, 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(height: 4),
                          Column(
                            children: [
                              Container(
                                width: 126,
                                height: 96,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: .9),
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x26304220),
                                      blurRadius: 18,
                                      offset: Offset(0, 7),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  'assets/branding/logo-mark.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 15),
                              Text(
                                'Nông Sản Việt',
                                textAlign: TextAlign.center,
                                style: textTheme.headlineMedium?.copyWith(
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -.5,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x66FFFFFF),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Giá nông sản hôm nay',
                                textAlign: TextAlign.center,
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.w600,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x66FFFFFF),
                                      blurRadius: 7,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 68,
                                height: 4,
                                margin: const EdgeInsets.only(top: 13),
                                decoration: BoxDecoration(
                                  color: AppColors.gold,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ],
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 390),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: _benefits
                                  .map(
                                    (benefit) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 5,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Padding(
                                            padding: EdgeInsets.only(top: 1),
                                            child: Icon(
                                              Icons.check_circle_rounded,
                                              size: 20,
                                              color: AppColors.positive,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              benefit,
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color: AppColors.text,
                                                    fontWeight: FontWeight.w600,
                                                    height: 1.3,
                                                    shadows: const [
                                                      Shadow(
                                                        color: Color(0x88FFFFFF),
                                                        blurRadius: 5,
                                                      ),
                                                    ],
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: store.finishOnboarding,
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: const Text('Bắt đầu sử dụng'),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.green,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(54),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
