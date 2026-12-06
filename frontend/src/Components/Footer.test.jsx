import { describe, it, expect } from 'vitest'
import { render, screen } from '@testing-library/react'
import Footer from './Footer'

describe('Footer', () => {
  it('renders the copyright and developer information', () => {
    render(<Footer />)

    expect(screen.getByText(/Flight Reservation System/)).toBeInTheDocument()
    expect(screen.getByText(/Cloudblitz/)).toBeInTheDocument()
    expect(screen.getByText(/All rights reserved/)).toBeInTheDocument()
  })
})
