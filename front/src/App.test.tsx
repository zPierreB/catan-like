import { render, screen } from '@testing-library/react'
import { afterEach, expect, test, vi } from 'vitest'
import App from './App.tsx'

afterEach(() => {
  vi.unstubAllGlobals()
})

test('shows which services respond', async () => {
  vi.stubGlobal(
    'fetch',
    vi.fn(async (url: string) => new Response(null, { status: url === '/api/parties/up' ? 200 : 500 })),
  )

  render(<App />)

  expect(await screen.findByText('Parties : en ligne')).toBeDefined()
  expect(await screen.findByText('Classement : injoignable')).toBeDefined()
})

test('shows a service as unreachable when the network fails', async () => {
  vi.stubGlobal('fetch', vi.fn().mockRejectedValue(new TypeError('Failed to fetch')))

  render(<App />)

  expect(await screen.findByText('Parties : injoignable')).toBeDefined()
})
