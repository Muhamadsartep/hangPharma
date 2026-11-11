import { create } from 'zustand'
import { bindAuth, NetworkError } from '../../lib/api'
import { AUTH_REFRESH_LOCK } from '../../pwa/protocol'
import { loginRequest, logoutRequest, refreshRequest, USER_ROLES, type Credentials, type SessionResponse } from './auth.api'

export { USER_ROLES }
export type UserRole = (typeof USER_ROLES)[number]

export interface AuthUser {
  id: string
  email: string
  role: UserRole
  permissions: string[]
}

/** 'offline' = could not reach the server to restore the session; retried on reconnect. */
export type AuthStatus = 'initializing' | 'authenticated' | 'unauthenticated' | 'offline'

interface AuthState {
  user: AuthUser | null
  token: string | null
  expiresAt: number | null
  isAuthenticated: boolean
  status: AuthStatus
  initialize: () => Promise<void>
  login: (credentials: Credentials) => Promise<void>
  refresh: () => Promise<string | null>
  logout: () => Promise<void>
}

const REFRESH_LEEWAY_MS = 60_000
const EXPIRY_SKEW_MS = 5_000

type AuthBroadcast = { type: 'login' } | { type: 'logout' }
const channel = typeof BroadcastChannel === 'undefined' ? null : new BroadcastChannel('hp-auth')

let refreshTimer: ReturnType<typeof setTimeout> | undefined
let inflightRefresh: Promise<string | null> | null = null
let inflightInit: Promise<void> | null = null

/** Serialises refresh across tabs and the service worker so rotation never races into reuse detection. */
const withRefreshLock = <T,>(fn: () => Promise<T>): Promise<T> =>
  'locks' in navigator ? navigator.locks.request(AUTH_REFRESH_LOCK, fn) : fn()

const signedOut = { user: null, token: null, expiresAt: null, isAuthenticated: false } as const

export const useAuthStore = create<AuthState>()((set, get) => {
  const clearTimer = () => {
    if (refreshTimer !== undefined) clearTimeout(refreshTimer)
    refreshTimer = undefined
  }

  const applySession = (session: SessionResponse) => {
    const expiresAt = Date.now() + session.expiresIn * 1000
    set({ user: session.user, token: session.accessToken, expiresAt, isAuthenticated: true, status: 'authenticated' })
    clearTimer()
    refreshTimer = setTimeout(() => void get().refresh(), Math.max(session.expiresIn * 1000 - REFRESH_LEEWAY_MS, 10_000))
  }

  const clearSession = () => {
    clearTimer()
    set({ ...signedOut, status: 'unauthenticated' })
  }

  channel?.addEventListener('message', (event: MessageEvent<AuthBroadcast>) => {
    if (event.data.type === 'logout') clearSession()
    else if (event.data.type === 'login' && !get().isAuthenticated) void get().refresh()
  })

  return {
    ...signedOut,
    status: 'initializing',

    initialize: () => {
      inflightInit ??= (async () => {
        set({ status: 'initializing' })
        try {
          const session = await withRefreshLock(refreshRequest)
          if (session) applySession(session)
          else clearSession()
        } catch (err) {
          if (!(err instanceof NetworkError)) throw err
          set({ ...signedOut, status: 'offline' })
          window.addEventListener('online', () => void get().initialize(), { once: true })
        } finally {
          inflightInit = null
        }
      })()
      return inflightInit
    },

    login: async (credentials) => {
      applySession(await loginRequest(credentials))
      channel?.postMessage({ type: 'login' } satisfies AuthBroadcast)
    },

    refresh: () => {
      inflightRefresh ??= withRefreshLock(refreshRequest)
        .then((session) => {
          if (!session) {
            clearSession()
            return null
          }
          applySession(session)
          return session.accessToken
        })
        .catch((err: unknown) => {
          if (err instanceof NetworkError) return null
          throw err
        })
        .finally(() => {
          inflightRefresh = null
        })
      return inflightRefresh
    },

    logout: async () => {
      clearSession()
      channel?.postMessage({ type: 'logout' } satisfies AuthBroadcast)
      await logoutRequest().catch(() => undefined)
    },
  }
})

bindAuth({
  getToken: () => {
    const { token, expiresAt } = useAuthStore.getState()
    return token && expiresAt && expiresAt - EXPIRY_SKEW_MS > Date.now() ? token : null
  },
  getStaleToken: () => useAuthStore.getState().token,
  refresh: () => useAuthStore.getState().refresh(),
})
