import { describe, it, expect } from 'vitest'
import reducer, { setUser, signOut } from './UserSlice'

describe('UserSlice', () => {
  it('sets user details and marks the user as logged in', () => {
    const user = {
      email: 'test@example.com',
      token: 'test-token',
      roles: ['ROLE_USER'],
      id: 1,
      username: 'testuser',
    }

    const state = reducer(undefined, setUser(user))

    expect(state.isLoggedIn).toBe(true)
    expect(state.email).toBe(user.email)
    expect(state.token).toBe(user.token)
    expect(state.roles).toEqual(user.roles)
    expect(state.id).toBe(user.id)
    expect(state.username).toBe(user.username)
  })

  it('clears user details when signing out', () => {
    const loggedInState = reducer(undefined, setUser({
      email: 'test@example.com',
      token: 'test-token',
      roles: ['ROLE_USER'],
      id: 1,
      username: 'testuser',
    }))

    const state = reducer(loggedInState, signOut())

    expect(state.isLoggedIn).toBe(false)
    expect(state.email).toBeNull()
    expect(state.token).toBeNull()
    expect(state.roles).toEqual([])
    expect(state.id).toBeNull()
    expect(state.username).toBeNull()
  })
})
