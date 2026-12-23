import { describe, expect, it } from 'vitest'
import { demoNetwork } from '@/data/demo-network'

describe('demo network safety labels', () => {
  it('keeps every bundled route and stop marked as demo and unverified', () => {
    expect(demoNetwork.routes).toHaveLength(3)
    expect(demoNetwork.routes.every((route) => route.isDemo && route.unverified)).toBe(true)
    expect(demoNetwork.stops.every((stop) => stop.isDemo && stop.unverified)).toBe(true)
  })
})
