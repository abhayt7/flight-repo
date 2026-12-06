import { describe, it, expect } from 'vitest'
import { render, screen } from '@testing-library/react'
import { Provider } from 'react-redux'
import { configureStore, createSlice } from '@reduxjs/toolkit'
import { MemoryRouter, Routes, Route, useLocation } from 'react-router-dom'
import Authenticate from './Authenticate'

function LocationDisplay() {
  const location = useLocation()
  return <p data-testid="current-path">{location.pathname}</p>
}

function renderWithAuth(isLoggedIn) {
  const userSlice = createSlice({
    name: 'user',
    initialState: { isLoggedIn },
    reducers: {},
  })

  const store = configureStore({
    reducer: { user: userSlice.reducer },
  })

  return render(
    <Provider store={store}>
      <MemoryRouter initialEntries={['/protected']}>
        <LocationDisplay />
        <Routes>
          <Route path="/" element={<p>Home page</p>} />
          <Route
            path="/protected"
            element={
              <Authenticate>
                <p>Protected page</p>
              </Authenticate>
            }
          />
        </Routes>
      </MemoryRouter>
    </Provider>
  )
}

describe('Authenticate', () => {
  it('renders protected content for logged-in users', () => {
    renderWithAuth(true)

    expect(screen.getByText('Protected page')).toBeInTheDocument()
    expect(screen.getByTestId('current-path')).toHaveTextContent('/protected')
  })

  it('redirects logged-out users to the home page', () => {
    renderWithAuth(false)

    expect(screen.getByText('Home page')).toBeInTheDocument()
    expect(screen.getAllByTestId('current-path').some(element => element.textContent === '/')).toBe(true)
  })
})
