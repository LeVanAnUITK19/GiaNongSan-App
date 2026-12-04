import 'package:flutter/material.dart';

import 'app_theme.dart';

abstract final class CommodityAssets {
  static const _slugs = [
    'lua',
    'ngo',
    'san',
    'mia',
    'dau_phong',
    'dau_nanh',
    'ca_phe',
    'ho_tieu',
    'cao_su',
    'dieu',
    'ca_cao',
    'che',
    'mac_ca',
    'dua',
    'sau_rieng',
    'mit',
    'xoai',
    'thanh_long',
    'chuoi',
    'dua_hau',
    'cam',
    'quyt',
    'buoi',
    'chanh',
    'chanh_day',
    'oi',
    'nhan',
    'chom_chom',
    'vai',
    'bo',
    'kiwi',
    'na',
    'mang_cau_xiem',
    'dua_thom',
    'du_du',
    'mang_cut',
    'sapo_che',
    'tao',
    'vu_sua',
    'dau_tay',
    'rau_an_la',
    'rau_an_qua',
    'rau_an_cu',
    'khoai_lang',
    'khoai_tay',
    'hanh_toi',
    'heo_hoi',
    'bo_trau',
    'ga',
    'vit',
  ];

  static final _slugsById = <String, String>{
    for (final slug in _slugs) slug: slug,
    'coffee-robusta': 'ca_phe',
    'coffee-arabica': 'ca_phe',
    'black-pepper': 'ho_tieu',
    'white-pepper': 'ho_tieu',
    'live-hog': 'heo_hoi',
    'paddy-rice': 'lua',
    'milled-rice': 'lua',
    'durian': 'sau_rieng',
    'rubber': 'cao_su',
    'cashew': 'dieu',
    'cacao': 'ca_cao',
    'dragon-fruit': 'thanh_long',
    'mango': 'xoai',
  };

  static const _slugsByName = <String, String>{
    'lúa': 'lua',
    'gạo': 'lua',
    'ngô': 'ngo',
    'bắp': 'ngo',
    'sắn': 'san',
    'khoai mì': 'san',
    'mía': 'mia',
    'đậu phộng': 'dau_phong',
    'lạc': 'dau_phong',
    'đậu nành': 'dau_nanh',
    'đậu tương': 'dau_nanh',
    'cà phê': 'ca_phe',
    'hồ tiêu': 'ho_tieu',
    'tiêu': 'ho_tieu',
    'cao su': 'cao_su',
    'điều': 'dieu',
    'ca cao': 'ca_cao',
    'cacao': 'ca_cao',
    'chè': 'che',
    'trà': 'che',
    'mắc ca': 'mac_ca',
    'dừa': 'dua',
    'sầu riêng': 'sau_rieng',
    'mít': 'mit',
    'xoài': 'xoai',
    'thanh long': 'thanh_long',
    'chuối': 'chuoi',
    'dưa hấu': 'dua_hau',
    'cam': 'cam',
    'quýt': 'quyt',
    'bưởi': 'buoi',
    'chanh dây': 'chanh_day',
    'chanh': 'chanh',
    'ổi': 'oi',
    'nhãn': 'nhan',
    'chôm chôm': 'chom_chom',
    'vải': 'vai',
    'bơ': 'bo',
    'kiwi': 'kiwi',
    'mãng cầu xiêm': 'mang_cau_xiem',
    'mãng cầu ta': 'na',
    'na': 'na',
    'dứa': 'dua_thom',
    'thơm': 'dua_thom',
    'đu đủ': 'du_du',
    'măng cụt': 'mang_cut',
    'sa pô chê': 'sapo_che',
    'hồng xiêm': 'sapo_che',
    'táo': 'tao',
    'vú sữa': 'vu_sua',
    'dâu tây': 'dau_tay',
    'rau ăn lá': 'rau_an_la',
    'rau ăn quả': 'rau_an_qua',
    'rau ăn củ': 'rau_an_cu',
    'khoai lang': 'khoai_lang',
    'khoai tây': 'khoai_tay',
    'hành': 'hanh_toi',
    'tỏi': 'hanh_toi',
    'heo': 'heo_hoi',
    'lợn': 'heo_hoi',
    'bò': 'bo_trau',
    'trâu': 'bo_trau',
    'gà': 'ga',
    'vịt': 'vit',
  };

  static final _orderedNames = _slugsByName.entries.toList()
    ..sort((a, b) => b.key.length.compareTo(a.key.length));

  static String? _slugFor({String? id, required String name}) {
    final idSlug = _slugsById[id?.toLowerCase()];
    if (idSlug != null) return idSlug;

    final label = name.trim().toLowerCase();
    for (final entry in _orderedNames) {
      if (_containsName(label, entry.key)) return entry.value;
    }
    return null;
  }

  static bool _containsName(String label, String name) {
    var start = label.indexOf(name);
    while (start >= 0) {
      final end = start + name.length;
      final beforeIsBoundary = start == 0 || _isBoundary(label[start - 1]);
      final afterIsBoundary = end == label.length || _isBoundary(label[end]);
      if (beforeIsBoundary && afterIsBoundary) return true;
      start = label.indexOf(name, start + 1);
    }
    return false;
  }

  static bool _isBoundary(String character) =>
      character.trim().isEmpty || '(),./_-'.contains(character);

  static String? avatarPath({String? id, required String name}) {
    final slug = _slugFor(id: id, name: name);
    return slug == null ? null : 'assets/commodities/$slug.webp';
  }

  static String? seasonBackgroundPath(String crop) {
    final slug = _slugFor(name: crop);
    return slug == null ? null : 'assets/season_backgrounds/$slug.webp';
  }
}

class CommodityImage extends StatelessWidget {
  const CommodityImage({
    super.key,
    this.id,
    required this.name,
    required this.fallbackIcon,
    this.size = 44,
    this.radius = 13,
  });

  final String? id;
  final String name;
  final IconData fallbackIcon;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final path = CommodityAssets.avatarPath(id: id, name: name);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: path == null
            ? _fallback()
            : Image.asset(
                path,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _fallback(),
              ),
      ),
    );
  }

  Widget _fallback() => ColoredBox(
    color: AppColors.softGreen,
    child: Center(child: Icon(fallbackIcon, color: AppColors.green)),
  );
}
