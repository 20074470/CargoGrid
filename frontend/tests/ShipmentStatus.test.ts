import { describe, it, expect } from 'vitest'
import { mount } from '@vue/test-utils'
import ShipmentStatus from '../components/ShipmentStatus.vue'

describe('ShipmentStatus', () => {
  it('shows a readable label for a known status', () => {
    const wrapper = mount(ShipmentStatus, { props: { status: 'in_transit' } })
    expect(wrapper.text()).toBe('In transit')
  })

  it('falls back to Unknown for an unrecognised status', () => {
    const wrapper = mount(ShipmentStatus, { props: { status: 'lost_at_sea' } })
    expect(wrapper.text()).toBe('Unknown')
  })
})