import { Schema, model } from 'mongoose';

const priceObservationSchema = new Schema(
  {
    commodityId: { type: String, required: true, index: true },
    price: { type: Number, required: true, min: 0 },
    currency: { type: String, required: true, enum: ['VND'], default: 'VND' },
    unit: { type: String, required: true, default: 'kg' },
    market: { type: String, required: true, trim: true },
    provinceCode: { type: String, default: null, index: true },
    source: { type: String, required: true, trim: true },
    sourceRecordId: { type: String, required: true, trim: true },
    observedAt: { type: Date, required: true, index: true },
    fetchedAt: { type: Date, required: true },
    quality: { type: String, enum: ['unknown', 'standard', 'premium'], default: 'unknown' },
    notes: { type: String, default: '' },
  },
  { timestamps: true, versionKey: false },
);

priceObservationSchema.index({ source: 1, sourceRecordId: 1 }, { unique: true });
priceObservationSchema.index({ commodityId: 1, market: 1, observedAt: -1 });

export const PriceObservationModel = model('PriceObservation', priceObservationSchema);
