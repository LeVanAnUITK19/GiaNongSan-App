export type Commodity = {
  id: string;
  name: string;
  category: string;
  unit: 'kg';
  enabled: boolean;
};

export const commodities: Commodity[] = [
  { id: 'coffee-robusta', name: 'Cà phê Robusta', category: 'Cà phê', unit: 'kg', enabled: true },
  { id: 'coffee-arabica', name: 'Cà phê Arabica', category: 'Cà phê', unit: 'kg', enabled: true },
  { id: 'black-pepper', name: 'Hồ tiêu đen', category: 'Hồ tiêu', unit: 'kg', enabled: true },
  { id: 'white-pepper', name: 'Hồ tiêu trắng', category: 'Hồ tiêu', unit: 'kg', enabled: true },
  { id: 'live-hog', name: 'Heo hơi', category: 'Chăn nuôi', unit: 'kg', enabled: true },
  { id: 'paddy-rice', name: 'Lúa', category: 'Lúa gạo', unit: 'kg', enabled: true },
  { id: 'milled-rice', name: 'Gạo', category: 'Lúa gạo', unit: 'kg', enabled: true },
  { id: 'durian', name: 'Sầu riêng', category: 'Trái cây', unit: 'kg', enabled: true },
  { id: 'rubber', name: 'Cao su', category: 'Nguyên liệu', unit: 'kg', enabled: true },
  { id: 'cashew', name: 'Hạt điều', category: 'Hạt', unit: 'kg', enabled: true },
  { id: 'cacao', name: 'Ca cao', category: 'Hạt', unit: 'kg', enabled: true },
  { id: 'dragon-fruit', name: 'Thanh long', category: 'Trái cây', unit: 'kg', enabled: true },
  { id: 'mango', name: 'Xoài', category: 'Trái cây', unit: 'kg', enabled: true },
];
