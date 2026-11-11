import { zodResolver } from '@hookform/resolvers/zod'
import { Eye, EyeOff, Loader2 } from 'lucide-react'
import { useState } from 'react'
import { useForm } from 'react-hook-form'
import { Navigate, useLocation } from 'react-router'
import { z } from 'zod'
import { useAuthStore } from '../features/auth/auth.store'
import { ApiError, NetworkError } from '../lib/api'
import { cn } from '../lib/cn'

const loginFormSchema = z.object({
  email: z.string().trim().min(1, 'Email is required').pipe(z.email('Enter a valid email address')),
  password: z.string().min(1, 'Password is required').max(1024),
})

type LoginForm = z.infer<typeof loginFormSchema>

function errorMessage(err: unknown): string {
  if (err instanceof NetworkError) return 'You appear to be offline. Check your connection and try again.'
  if (err instanceof ApiError) {
    if (err.code === 'INVALID_CREDENTIALS') return 'Invalid email or password.'
    if (err.status === 429) return 'Too many sign-in attempts. Wait a few minutes and try again.'
    if (err.status >= 500) return 'The server is unavailable. Try again shortly.'
    return err.message
  }
  return 'Sign-in failed unexpectedly. Try again.'
}

/** Only same-app relative paths; blocks open redirects such as "//evil.example". */
function safeRedirect(from: unknown): string {
  return typeof from === 'string' && from.startsWith('/') && !from.startsWith('//') && from !== '/login' ? from : '/'
}

export default function LoginPage() {
  const status = useAuthStore((s) => s.status)
  const login = useAuthStore((s) => s.login)
  const location = useLocation()
  const [showPassword, setShowPassword] = useState(false)

  const {
    register,
    handleSubmit,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<LoginForm>({
    resolver: zodResolver(loginFormSchema),
    defaultValues: { email: '', password: '' },
    mode: 'onSubmit',
    reValidateMode: 'onChange',
  })

  const state: unknown = location.state
  const redirectTo = safeRedirect(state && typeof state === 'object' && 'from' in state ? state.from : undefined)
  if (status === 'authenticated') return <Navigate to={redirectTo} replace />
  if (status === 'initializing') {
    return (
      <div role="status" className="flex min-h-dvh items-center justify-center bg-slate-50">
        <Loader2 className="size-8 animate-spin text-emerald-600" aria-label="Restoring session" />
      </div>
    )
  }

  const onSubmit = handleSubmit(async (values) => {
    try {
      await login(values)
    } catch (err) {
      setError('root', { message: errorMessage(err) })
    }
  })

  return (
    <main className="flex min-h-dvh items-center justify-center bg-slate-50 px-4 py-8 sm:px-6">
      <div className="w-full max-w-md">
        {/* Clean, Pure Logo & Header */}
        <div className="mb-6 text-center">
          <img src="/logo.png" alt="Hang Pharma" className="h-20 w-auto mx-auto mb-4" />
          <h1 className="text-2xl font-bold tracking-tight text-slate-900">Sign in to Hang Pharma</h1>
          <p className="mt-1 text-sm text-slate-500">Pharmacy Order Management & Procurement</p>
        </div>

        {/* Minimalist White Card */}
        <div className="rounded-2xl border border-slate-200/80 bg-white p-6 shadow-xl sm:p-8">
          <form
            noValidate
            onSubmit={onSubmit}
            className="space-y-4"
            aria-describedby={errors.root ? 'login-error' : undefined}
          >
            {errors.root?.message && (
              <div
                id="login-error"
                role="alert"
                className="rounded-xl border border-red-200 bg-red-50 p-3 text-sm text-red-700"
              >
                {errors.root.message}
              </div>
            )}

            {/* Email Field */}
            <div>
              <label htmlFor="email" className="mb-1.5 block text-sm font-medium text-slate-700">
                Email
              </label>
              <input
                id="email"
                type="email"
                inputMode="email"
                autoComplete="username"
                autoCapitalize="none"
                spellCheck={false}
                autoFocus
                placeholder="name@example.com"
                disabled={isSubmitting}
                className={cn(
                  'block h-11 w-full rounded-xl border bg-white px-3.5 text-sm text-slate-900 shadow-2xs outline-none transition',
                  'placeholder:text-slate-400 focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20',
                  'disabled:cursor-not-allowed disabled:bg-slate-50 disabled:text-slate-400',
                  errors.email ? 'border-red-400 bg-red-50/30' : 'border-slate-200',
                )}
                {...register('email')}
              />
              {errors.email?.message && (
                <p className="mt-1 text-xs text-red-600">{errors.email.message}</p>
              )}
            </div>

            {/* Password Field */}
            <div>
              <div className="mb-1.5 flex items-center justify-between">
                <label htmlFor="password" className="block text-sm font-medium text-slate-700">
                  Password
                </label>
              </div>
              <div className="relative">
                <input
                  id="password"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="current-password"
                  placeholder="••••••••"
                  disabled={isSubmitting}
                  className={cn(
                    'block h-11 w-full rounded-xl border bg-white px-3.5 pe-11 text-sm text-slate-900 shadow-2xs outline-none transition',
                    'placeholder:text-slate-400 focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20',
                    'disabled:cursor-not-allowed disabled:bg-slate-50 disabled:text-slate-400',
                    errors.password ? 'border-red-400 bg-red-50/30' : 'border-slate-200',
                  )}
                  {...register('password')}
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((v) => !v)}
                  aria-label={showPassword ? 'Hide password' : 'Show password'}
                  aria-pressed={showPassword}
                  tabIndex={-1}
                  className="absolute inset-y-0 end-0 flex items-center pe-3 text-slate-400 hover:text-slate-600 transition"
                >
                  {showPassword ? <EyeOff className="size-4" aria-hidden /> : <Eye className="size-4" aria-hidden />}
                </button>
              </div>
              {errors.password?.message && (
                <p className="mt-1 text-xs text-red-600">{errors.password.message}</p>
              )}
            </div>

            {/* Solid Clean Sign In Button */}
            <div className="pt-2">
              <button
                type="submit"
                disabled={isSubmitting}
                className="inline-flex h-11 w-full items-center justify-center gap-2 rounded-xl bg-emerald-600 text-sm font-semibold text-white shadow-sm transition hover:bg-emerald-700 focus:outline-none focus:ring-2 focus:ring-emerald-500 focus:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-60"
              >
                {isSubmitting && <Loader2 className="size-4 animate-spin text-white" aria-hidden />}
                <span>{isSubmitting ? 'Signing in…' : 'Sign In'}</span>
              </button>
            </div>
          </form>
        </div>
      </div>
    </main>
  )
}
