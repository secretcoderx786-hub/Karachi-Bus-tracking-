export type NetworkRoute = {
  id: string
  code: string
  nameEn: string
  nameUr: string
  isDemo: boolean
  unverified: boolean
  stopCount: number
}

export type NetworkStop = {
  id: string
  code: string
  nameEn: string
  nameUr: string
  latitude: number
  longitude: number
  isDemo: boolean
  unverified: boolean
}

export type NetworkData = {
  routes: NetworkRoute[]
  stops: NetworkStop[]
  source: 'supabase' | 'demo'
  message: string
}
