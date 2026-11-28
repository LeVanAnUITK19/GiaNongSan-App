import { Schema, model } from 'mongoose';

const commoditySchema = new Schema(
  {
    commodityId: { type: String, required: true, unique: true, index: true, trim: true },
    name: { type: String, required: true, trim: true },
    category: { type: String, required: true, trim: true },
    unit: { type: String, required: true, default: 'kg' },
    currency: { type: String, required: true, default: 'VND' },
    isActive: { type: Boolean, default: true, index: true },
  },
  { timestamps: true, versionKey: false },
);

export const CommodityModel = model('Commodity', commoditySchema);
