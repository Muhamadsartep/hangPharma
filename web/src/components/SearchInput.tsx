import { Loader2, Search, X } from 'lucide-react'
import { cn } from '../lib/cn'

interface SearchInputProps {
  value: string
  onChange: (value: string) => void
  onClear?: () => void
  placeholder?: string
  loading?: boolean
  disabled?: boolean
  ariaLabel?: string
  className?: string
  inputClassName?: string
}

export function SearchInput({
  value,
  onChange,
  onClear,
  placeholder = 'Search...',
  loading = false,
  disabled = false,
  ariaLabel,
  className,
  inputClassName,
}: SearchInputProps) {
  const handleClear = () => {
    if (onClear) onClear()
    else onChange('')
  }

  return (
    <div className={cn('relative flex-1', className)}>
      <Search
        className="pointer-events-none absolute start-3.5 top-1/2 size-4 -translate-y-1/2 text-slate-400"
        aria-hidden
      />
      <input
        type="search"
        value={value}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        aria-label={ariaLabel}
        disabled={disabled}
        autoComplete="off"
        spellCheck={false}
        enterKeyHint="search"
        className={cn(
          'block h-11 w-full rounded-xl border border-slate-200/80 bg-slate-50/70 ps-10 pe-10 text-[16px] sm:text-sm text-slate-900 placeholder:text-slate-400 outline-none transition-all focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 disabled:opacity-60',
          loading && value && 'pe-16',
          inputClassName,
        )}
      />
      {loading && (
        <Loader2
          className={cn(
            'pointer-events-none absolute top-1/2 size-4 -translate-y-1/2 animate-spin text-slate-400',
            value ? 'end-9' : 'end-3.5',
          )}
          aria-hidden
        />
      )}
      {value && (
        <button
          type="button"
          onClick={handleClear}
          aria-label="Clear search"
          className="absolute end-2.5 top-1/2 -translate-y-1/2 rounded-lg p-1 text-slate-400 hover:text-slate-600 transition"
        >
          <X className="size-4" aria-hidden />
        </button>
      )}
    </div>
  )
}
