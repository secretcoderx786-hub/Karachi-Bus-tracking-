import type { NetworkData, NetworkRoute, NetworkStop } from '@/types/network'

const demoStops: NetworkStop[] = [
  { id: 'demo-r9-1', code: 'R9-GULSHAN-E-Hadeed', nameEn: 'Gulshan-e-Hadeed', nameUr: 'گلشنِ حدید', latitude: 24.813, longitude: 67.17, isDemo: true, unverified: true },
  { id: 'demo-r9-2', code: 'R9-STEEL-TOWN', nameEn: 'Steel Town', nameUr: 'اسٹیل ٹاؤن', latitude: 24.82, longitude: 67.15, isDemo: true, unverified: true },
  { id: 'demo-r9-3', code: 'R9-MALIR-HALT', nameEn: 'Malir Halt', nameUr: 'ملیر ہالٹ', latitude: 24.885, longitude: 67.187, isDemo: true, unverified: true },
  { id: 'demo-r9-4', code: 'R9-DRIGH-ROAD', nameEn: 'Drigh Road', nameUr: 'ڈرگ روڈ', latitude: 24.879, longitude: 67.101, isDemo: true, unverified: true },
  { id: 'demo-r9-5', code: 'R9-NURSERY', nameEn: 'Nursery', nameUr: 'نرسری', latitude: 24.862, longitude: 67.064, isDemo: true, unverified: true },
  { id: 'demo-r9-6', code: 'R9-SADDAR', nameEn: 'Saddar', nameUr: 'صدر', latitude: 24.854, longitude: 67.025, isDemo: true, unverified: true },
  { id: 'demo-r9-7', code: 'R9-TOWER', nameEn: 'Tower', nameUr: 'ٹاور', latitude: 24.85, longitude: 66.999, isDemo: true, unverified: true },
  { id: 'demo-r2-1', code: 'R2-POWER-HOUSE', nameEn: 'Power House', nameUr: 'پاور ہاؤس', latitude: 24.982, longitude: 67.064, isDemo: true, unverified: true },
  { id: 'demo-r2-2', code: 'R2-NIPA', nameEn: 'NIPA', nameUr: 'نیپا', latitude: 24.916, longitude: 67.114, isDemo: true, unverified: true },
  { id: 'demo-r2-3', code: 'R2-SHAH-FAISAL', nameEn: 'Shah Faisal Colony', nameUr: 'شاہ فیصل کالونی', latitude: 24.876, longitude: 67.167, isDemo: true, unverified: true },
  { id: 'demo-r2-4', code: 'R2-KORANGI', nameEn: 'Korangi', nameUr: 'کورنگی', latitude: 24.823, longitude: 67.129, isDemo: true, unverified: true },
  { id: 'demo-r2-5', code: 'R2-INDUS', nameEn: 'Indus Hospital', nameUr: 'انڈس ہسپتال', latitude: 24.806, longitude: 67.118, isDemo: true, unverified: true },
  { id: 'demo-green-1', code: 'GREEN-SURJANI', nameEn: 'Surjani', nameUr: 'سرجانی', latitude: 24.987, longitude: 67.066, isDemo: true, unverified: true },
  { id: 'demo-green-2', code: 'GREEN-NORTH-KARACHI', nameEn: 'North Karachi', nameUr: 'نارتھ کراچی', latitude: 24.981, longitude: 67.091, isDemo: true, unverified: true },
  { id: 'demo-green-3', code: 'GREEN-NAGAN', nameEn: 'Nagan Chowrangi', nameUr: 'ناگن چورنگی', latitude: 24.951, longitude: 67.069, isDemo: true, unverified: true },
  { id: 'demo-green-4', code: 'GREEN-NAZIMABAD', nameEn: 'Nazimabad', nameUr: 'ناظم آباد', latitude: 24.923, longitude: 67.041, isDemo: true, unverified: true },
  { id: 'demo-green-5', code: 'GREEN-LIAQUATABAD', nameEn: 'Liaquatabad', nameUr: 'لیاقت آباد', latitude: 24.905, longitude: 67.056, isDemo: true, unverified: true },
  { id: 'demo-green-6', code: 'GREEN-NUMAISH', nameEn: 'Numaish', nameUr: 'نمائش', latitude: 24.873, longitude: 67.03, isDemo: true, unverified: true },
]

const demoRoutes: NetworkRoute[] = [
  { id: 'demo-r9', code: 'R9', nameEn: 'Gulshan-e-Hadeed – Tower', nameUr: 'گلشنِ حدید – ٹاور', isDemo: true, unverified: true, stopCount: 7 },
  { id: 'demo-r2', code: 'R2', nameEn: 'Power House – Indus Hospital', nameUr: 'پاور ہاؤس – انڈس ہسپتال', isDemo: true, unverified: true, stopCount: 5 },
  { id: 'demo-green', code: 'GREEN', nameEn: 'Surjani – Numaish', nameUr: 'سرجانی – نمائش', isDemo: true, unverified: true, stopCount: 6 },
]

export const demoNetwork: NetworkData = {
  routes: demoRoutes,
  stops: demoStops,
  source: 'demo',
  message: 'Supabase is not connected, so this screen is showing bundled DEMO data.',
}
