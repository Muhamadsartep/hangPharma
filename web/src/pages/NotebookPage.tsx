import {
  Check,
  CheckCircle2,
  ChevronDown,
  Circle,
  Filter,
  Loader2,
  Pencil,
  Plus,
  RotateCw,
  Search,
  Trash2,
  User as UserIcon,
  X,
} from 'lucide-react'
import { useEffect, useMemo, useRef, useState } from 'react'
import { ConfirmModal } from '../components/ConfirmModal'
import { PageHeader } from '../components/PageHeader'
import { toast } from '../components/toast.store'
import { useAuthStore } from '../features/auth/auth.store'
import { usePermissions } from '../features/auth/usePermissions'
import {
  createNote,
  deleteNote,
  listNotes,
  updateNote,
  type Note,
} from '../features/notes/notes.api'
import { StockBadge } from '../features/products/StockBadge'
import type { Product } from '../features/products/products.api'
import { useProductSearch } from '../features/products/useProductSearch'
import { listUsers, type StaffUser } from '../features/users/users.api'
import { useDebouncedValue } from '../hooks/useDebouncedValue'
import { ApiError, NetworkError } from '../lib/api'
import { cn } from '../lib/cn'

const errorText = (err: unknown, fallback: string): string =>
  err instanceof NetworkError ? 'Offline: this action needs a connection.' : err instanceof ApiError ? err.message : fallback

const formatWhen = (iso: string): string => {
  const d = new Date(iso)
  if (Number.isNaN(d.getTime())) return iso
  return new Intl.DateTimeFormat(undefined, {
    month: 'short',
    day: 'numeric',
    hour: 'numeric',
    minute: '2-digit',
  }).format(d)
}

export default function NotebookPage() {
  const user = useAuthStore((s) => s.user)
  const { hasPermission } = usePermissions()
  const isAdmin = user?.role === 'Admin'
  const canDelete = hasPermission('DELETE_RECORDS')

  const [notes, setNotes] = useState<Note[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [reloadToken, setReloadToken] = useState(0)

  // Search notes state (with 250ms debounce)
  const [searchQuery, setSearchQuery] = useState('')
  const debouncedSearch = useDebouncedValue(searchQuery.trim(), 250)
  const staleSearch = searchQuery.trim() !== debouncedSearch

  // Quick add state
  const [newText, setNewText] = useState('')
  const [creating, setCreating] = useState(false)

  // Product Search Integration for Quick Add
  const [showSuggestions, setShowSuggestions] = useState(false)
  const [selectedIndex, setSelectedIndex] = useState(-1)
  const inputRef = useRef<HTMLInputElement>(null)
  const searchContainerRef = useRef<HTMLDivElement>(null)

  const debouncedQuery = useDebouncedValue(newText.trim(), 200)
  const hasSearchQuery = debouncedQuery.length > 0
  const search = useProductSearch(hasSearchQuery ? debouncedQuery : '', '', '', '', hasSearchQuery)

  // Filter strictly by Item Name
  const matchingProducts = useMemo(() => {
    if (!hasSearchQuery) return []
    const term = debouncedQuery.toLowerCase()
    return search.items.filter((p) => p.itemName && p.itemName.toLowerCase().includes(term))
  }, [hasSearchQuery, debouncedQuery, search.items])

  // Dismiss suggestions on outside click
  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (searchContainerRef.current && !searchContainerRef.current.contains(e.target as Node)) {
        setShowSuggestions(false)
      }
    }
    document.addEventListener('mousedown', handleClickOutside)
    return () => document.removeEventListener('mousedown', handleClickOutside)
  }, [])

  const selectProduct = (product: Product) => {
    setNewText(product.itemName)
    setShowSuggestions(false)
    setSelectedIndex(-1)
    inputRef.current?.focus()
  }

  const handleInputKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (showSuggestions && matchingProducts.length > 0) {
      if (e.key === 'ArrowDown') {
        e.preventDefault()
        setSelectedIndex((prev) => (prev < matchingProducts.length - 1 ? prev + 1 : 0))
        return
      }
      if (e.key === 'ArrowUp') {
        e.preventDefault()
        setSelectedIndex((prev) => (prev > 0 ? prev - 1 : matchingProducts.length - 1))
        return
      }
      const target = matchingProducts[selectedIndex]
      if (e.key === 'Enter' && target) {
        e.preventDefault()
        selectProduct(target)
        return
      }
      if (e.key === 'Escape') {
        e.preventDefault()
        setShowSuggestions(false)
        setSelectedIndex(-1)
        return
      }
    }
  }

  // Edit note state
  const [editingId, setEditingId] = useState<string | null>(null)
  const [editingText, setEditingText] = useState('')
  const [savingEdit, setSavingEdit] = useState(false)

  // Action busy states
  const [togglingId, setTogglingId] = useState<string | null>(null)
  const [deletingId, setDeletingId] = useState<string | null>(null)
  const [noteToDelete, setNoteToDelete] = useState<Note | null>(null)

  // History accordion open/close
  const [historyOpen, setHistoryOpen] = useState(false)

  // Admin filter by specific employee
  const [staffUsers, setStaffUsers] = useState<StaffUser[]>([])
  const [selectedUserId, setSelectedUserId] = useState<string>('')

  // Load staff users for Admin filter
  useEffect(() => {
    if (!isAdmin) return
    const controller = new AbortController()
    listUsers({ limit: 100, signal: controller.signal })
      .then((res) => setStaffUsers(res.items))
      .catch(() => {
        // Fallback silently
      })
    return () => controller.abort()
  }, [isAdmin])

  // Load notes
  useEffect(() => {
    const controller = new AbortController()
    setLoading(true)
    setError(null)

    listNotes({
      userId: selectedUserId || undefined,
      q: debouncedSearch || undefined,
      signal: controller.signal,
    })
      .then((data) => {
        setNotes(data)
        setLoading(false)
      })
      .catch((err: unknown) => {
        if (controller.signal.aborted) return
        setError(errorText(err, 'Could not load notebook.'))
        setLoading(false)
      })

    return () => controller.abort()
  }, [reloadToken, selectedUserId, debouncedSearch])

  // Split into active and completed notes
  const activeNotes = useMemo(() => notes.filter((n) => !n.isCompleted), [notes])
  const completedNotes = useMemo(() => notes.filter((n) => n.isCompleted), [notes])
  const isHistoryExpanded = historyOpen || Boolean(debouncedSearch && completedNotes.length > 0)

  // Quick Add Note
  const handleAddNote = async (e: React.FormEvent) => {
    e.preventDefault()
    const trimmed = newText.trim()
    if (!trimmed || creating) return

    setCreating(true)
    setShowSuggestions(false)
    setSelectedIndex(-1)
    try {
      const created = await createNote({ text: trimmed })
      setNotes((prev) => [created, ...prev])
      setNewText('')
      toast.success('Note added.')
    } catch (err) {
      toast.error(errorText(err, 'Could not add note.'))
    } finally {
      setCreating(false)
    }
  }

  // Toggle Note Completion
  const handleToggle = async (note: Note) => {
    if (togglingId) return
    setTogglingId(note.id)
    const nextState = !note.isCompleted

    // Optimistic UI update
    setNotes((prev) => prev.map((n) => (n.id === note.id ? { ...n, isCompleted: nextState } : n)))

    try {
      await updateNote(note.id, { isCompleted: nextState })
    } catch (err) {
      // Rollback on error
      setNotes((prev) => prev.map((n) => (n.id === note.id ? { ...n, isCompleted: note.isCompleted } : n)))
      toast.error(errorText(err, 'Could not update note status.'))
    } finally {
      setTogglingId(null)
    }
  }

  // Start Editing Note
  const startEditing = (note: Note) => {
    setEditingId(note.id)
    setEditingText(note.text)
  }

  // Save Edited Note
  const saveEditing = async (id: string) => {
    const trimmed = editingText.trim()
    if (!trimmed) {
      toast.error('Note text cannot be empty.')
      return
    }

    setSavingEdit(true)
    try {
      const updated = await updateNote(id, { text: trimmed })
      setNotes((prev) => prev.map((n) => (n.id === id ? updated : n)))
      setEditingId(null)
      toast.success('Note updated.')
    } catch (err) {
      toast.error(errorText(err, 'Could not update note.'))
    } finally {
      setSavingEdit(false)
    }
  }

  // Delete Note
  const handleDelete = async (id: string) => {
    if (deletingId) return
    setDeletingId(id)

    // Optimistic removal
    const prior = notes
    setNotes((prev) => prev.filter((n) => n.id !== id))

    try {
      await deleteNote(id)
      toast.success('Note removed.')
    } catch (err) {
      setNotes(prior)
      toast.error(errorText(err, 'Could not delete note.'))
    } finally {
      setDeletingId(null)
    }
  }

  return (
    <>
      <PageHeader
        title="Notebook"
        actions={
          isAdmin && staffUsers.length > 0 ? (
            <div className="flex items-center gap-2">
              {/* Mobile: icon-only filter button with native select overlay */}
              <div className="relative sm:hidden">
                <button
                  type="button"
                  aria-label="Filter by employee"
                  className={cn(
                    'inline-flex size-9 items-center justify-center rounded-xl border transition',
                    selectedUserId
                      ? 'border-emerald-300 bg-emerald-50 text-emerald-600'
                      : 'border-slate-200 bg-white text-slate-400',
                  )}
                >
                  <Filter className="size-4" aria-hidden />
                </button>
                <select
                  value={selectedUserId}
                  onChange={(e) => setSelectedUserId(e.target.value)}
                  aria-label="Filter notes by employee"
                  className="absolute inset-0 cursor-pointer opacity-0"
                >
                  <option value="">All Employees</option>
                  {staffUsers.map((u) => (
                    <option key={u.id} value={u.id}>
                      {u.email} ({u.role})
                    </option>
                  ))}
                </select>
              </div>
              {/* Desktop: full labeled select */}
              <div className="hidden sm:flex items-center gap-2">
                <Filter className="size-3.5 text-slate-400" aria-hidden />
                <select
                  value={selectedUserId}
                  onChange={(e) => setSelectedUserId(e.target.value)}
                  aria-label="Filter notes by employee"
                  className="h-9 rounded-xl border border-slate-200/80 bg-white px-3 text-xs font-medium text-slate-700 outline-none transition focus:border-emerald-500 focus:ring-1 focus:ring-emerald-500/20 shadow-2xs"
                >
                  <option value="">All Employees</option>
                  {staffUsers.map((u) => (
                    <option key={u.id} value={u.id}>
                      {u.email} ({u.role})
                    </option>
                  ))}
                </select>
              </div>
            </div>
          ) : undefined
        }
      />

      {/* Quick Add Card with Smart Product Search */}
      <section className="mb-6 rounded-2xl border border-slate-200/80 bg-white p-3.5 sm:p-4 shadow-sm">
        <form onSubmit={handleAddNote} className="flex flex-col sm:flex-row gap-2.5">
          <div ref={searchContainerRef} className="relative flex-1">
            <input
              ref={inputRef}
              type="text"
              value={newText}
              onChange={(e) => {
                setNewText(e.target.value)
                setShowSuggestions(true)
                setSelectedIndex(-1)
              }}
              onFocus={() => {
                if (newText.trim().length > 0) setShowSuggestions(true)
              }}
              onKeyDown={handleInputKeyDown}
              placeholder="Write a note or search medicine..."
              disabled={creating}
              autoComplete="off"
              className="w-full rounded-xl border border-slate-200/80 bg-slate-50/70 px-3.5 py-2.5 text-[16px] sm:text-sm text-slate-900 placeholder:text-slate-400 outline-none transition focus:bg-white focus:border-emerald-500 focus:ring-1 focus:ring-emerald-500/20 disabled:opacity-60"
            />

            {/* Smart Product Search Suggestions */}
            {showSuggestions && hasSearchQuery && (
              <div className="absolute start-0 end-0 top-full z-30 mt-1.5 max-h-64 overflow-y-auto rounded-xl border border-slate-200 bg-white p-1.5 shadow-xl">
                {search.status === 'loading' && matchingProducts.length === 0 ? (
                  <div className="flex items-center gap-2 px-3 py-2.5 text-xs text-slate-400">
                    <Loader2 className="size-3.5 animate-spin text-emerald-600" aria-hidden />
                    <span>Searching products by name...</span>
                  </div>
                ) : matchingProducts.length === 0 ? (
                  <div className="px-3 py-2 text-xs text-slate-400 italic">
                    No matching medicine found. Press Add to save as normal note.
                  </div>
                ) : (
                  <ul role="listbox" className="divide-y divide-slate-50">
                    {matchingProducts.map((p, idx) => (
                      <li
                        key={p.id}
                        role="option"
                        aria-selected={idx === selectedIndex}
                        onMouseDown={(e) => {
                          e.preventDefault()
                          selectProduct(p)
                        }}
                        className={cn(
                          'flex items-center justify-between gap-3 px-3 py-2.5 rounded-lg cursor-pointer transition',
                          idx === selectedIndex
                            ? 'bg-emerald-50 text-emerald-950 font-medium'
                            : 'hover:bg-slate-50 text-slate-800',
                        )}
                      >
                        <div className="min-w-0 flex-1">
                          <p className="text-sm font-medium truncate">{p.itemName}</p>
                          {p.tradeName && (
                            <p className="text-xs text-slate-400 truncate">{p.tradeName}</p>
                          )}
                        </div>
                        <StockBadge stock={p.stock} productId={p.id} />
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            )}
          </div>

          <button
            type="submit"
            disabled={creating || !newText.trim()}
            className="inline-flex h-10 items-center justify-center gap-1.5 rounded-xl bg-emerald-600 px-4 text-xs font-semibold text-white hover:bg-emerald-700 transition shadow-xs disabled:opacity-50 shrink-0"
          >
            {creating ? <Loader2 className="size-4 animate-spin" aria-hidden /> : <Plus className="size-4" aria-hidden />}
            Add
          </button>
        </form>
      </section>

      {/* Minimalist Search Bar */}
      <div className="relative mb-6">
        <Search className="pointer-events-none absolute start-3.5 top-1/2 size-4 -translate-y-1/2 text-slate-400" aria-hidden />
        <input
          type="search"
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          placeholder="Search notes..."
          autoComplete="off"
          spellCheck={false}
          enterKeyHint="search"
          className="block h-10 w-full rounded-xl border border-slate-200/80 bg-white ps-10 pe-10 text-sm text-slate-900 placeholder:text-slate-400 outline-none transition focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 shadow-2xs"
        />
        {staleSearch && (
          <Loader2 className="absolute end-9 top-1/2 size-4 -translate-y-1/2 animate-spin text-slate-400" aria-hidden />
        )}
        {searchQuery ? (
          <button
            type="button"
            onClick={() => setSearchQuery('')}
            aria-label="Clear search"
            className="absolute end-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 transition"
          >
            <X className="size-4" />
          </button>
        ) : null}
      </div>

      {/* Loading & Error States */}
      {loading && notes.length === 0 ? (
        <div className="flex flex-col items-center justify-center py-12 text-slate-400">
          <Loader2 className="size-6 animate-spin text-emerald-600" aria-hidden />
          <span className="mt-2 text-xs font-medium">Loading notebook...</span>
        </div>
      ) : error ? (
        <div role="alert" className="flex flex-col items-center gap-3 rounded-2xl border border-slate-200 bg-white px-6 py-10 text-sm text-slate-600 shadow-sm">
          <p>{error}</p>
          <button
            type="button"
            onClick={() => setReloadToken((n) => n + 1)}
            className="inline-flex items-center gap-2 rounded-xl border border-slate-300 px-3 py-2 text-xs font-medium text-slate-700 hover:bg-slate-50 transition"
          >
            <RotateCw className="size-3.5" aria-hidden /> Retry
          </button>
        </div>
      ) : debouncedSearch && notes.length === 0 ? (
        <div className="rounded-2xl border border-dashed border-slate-200 bg-white px-6 py-12 text-center text-sm text-slate-500 shadow-2xs">
          <div className="mx-auto flex size-10 items-center justify-center rounded-full bg-slate-100 text-slate-400 mb-3">
            <Search className="size-5" />
          </div>
          <p className="font-semibold text-slate-800">No notes match &ldquo;{debouncedSearch}&rdquo;</p>
          <p className="mt-1 text-xs text-slate-400">
            Try searching with different keywords, check for typos, or clear the search filter.
          </p>
          <button
            type="button"
            onClick={() => setSearchQuery('')}
            className="mt-4 inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
          >
            <X className="size-3.5 text-slate-400" />
            Clear search
          </button>
        </div>
      ) : (
        <div className={cn('space-y-6', (loading || staleSearch) && 'opacity-60 transition-opacity')}>
          {/* Active Tasks / Notes Section */}
          <section className="space-y-3">
            <div className="flex items-center justify-between px-1">
              <h2 className="text-sm font-semibold tracking-tight text-slate-900">
                Active Checklist
              </h2>
              <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-xs font-medium text-slate-600">
                {activeNotes.length} {activeNotes.length === 1 ? 'task' : 'tasks'}
              </span>
            </div>

            {activeNotes.length === 0 ? (
              <div className="rounded-2xl border border-dashed border-slate-200 bg-white px-6 py-10 text-center text-xs text-slate-500 shadow-2xs">
                {debouncedSearch
                  ? `No active notes match "${debouncedSearch}"`
                  : completedNotes.length > 0
                    ? 'All tasks done'
                    : 'No notes'}
              </div>
            ) : (
              <div className="space-y-2.5">
                {activeNotes.map((note) => {
                  const isEditing = editingId === note.id
                  const isBusy = togglingId === note.id || deletingId === note.id

                  return (
                    <div
                      key={note.id}
                      className="group flex flex-col sm:flex-row sm:items-start justify-between gap-3 rounded-2xl border border-slate-100 bg-white p-3.5 sm:p-4 shadow-sm hover:border-slate-200 transition"
                    >
                      <div className="flex items-start gap-3 flex-1 min-w-0">
                        {/* Checkbox circle */}
                        <button
                          type="button"
                          disabled={isBusy}
                          onClick={() => void handleToggle(note)}
                          aria-label="Mark note as completed"
                          className="mt-0.5 flex size-6 shrink-0 items-center justify-center rounded-lg border-2 border-slate-300 hover:border-emerald-600 hover:bg-emerald-50 text-emerald-600 transition disabled:opacity-50"
                        >
                          {togglingId === note.id ? (
                            <Loader2 className="size-3.5 animate-spin text-emerald-600" />
                          ) : (
                            <Circle className="size-3 text-transparent hover:text-emerald-600" />
                          )}
                        </button>

                        {/* Note Content / Editing */}
                        <div className="flex-1 min-w-0">
                          {isEditing ? (
                            <div className="space-y-2">
                              <textarea
                                value={editingText}
                                onChange={(e) => setEditingText(e.target.value)}
                                rows={2}
                                className="w-full rounded-xl border border-slate-200 bg-slate-50/70 p-2 text-sm text-slate-900 outline-none focus:bg-white focus:border-emerald-500 focus:ring-1 focus:ring-emerald-500/20"
                              />
                              <div className="flex items-center gap-1.5">
                                <button
                                  type="button"
                                  disabled={savingEdit}
                                  onClick={() => void saveEditing(note.id)}
                                  className="inline-flex h-7 items-center gap-1 rounded-lg bg-emerald-600 px-2.5 text-xs font-medium text-white hover:bg-emerald-700 disabled:opacity-60"
                                >
                                  {savingEdit ? <Loader2 className="size-3 animate-spin" /> : <Check className="size-3" />}
                                  Save
                                </button>
                                <button
                                  type="button"
                                  disabled={savingEdit}
                                  onClick={() => setEditingId(null)}
                                  className="inline-flex h-7 items-center gap-1 rounded-lg border border-slate-200 px-2 text-xs font-medium text-slate-600 hover:bg-slate-100"
                                >
                                  <X className="size-3" /> Cancel
                                </button>
                              </div>
                            </div>
                          ) : (
                            <div>
                              <p className="text-sm font-medium text-slate-800 break-words whitespace-pre-wrap leading-relaxed">
                                {note.text}
                              </p>
                              <div className="mt-1.5 flex flex-wrap items-center gap-2 text-[11px] text-slate-400">
                                <span>{formatWhen(note.createdAt)}</span>
                                {isAdmin && note.user && (
                                  <span className="inline-flex items-center gap-1 rounded-full bg-slate-100 px-2 py-0.5 text-[11px] font-medium text-slate-600">
                                    <UserIcon className="size-2.5 text-slate-400" />
                                    {note.user.email.split('@')[0]}
                                  </span>
                                )}
                              </div>
                            </div>
                          )}
                        </div>
                      </div>

                      {/* Item Actions */}
                      {!isEditing && (
                        <div className="flex items-center justify-end gap-1 shrink-0 pt-1 sm:pt-0 border-t sm:border-0 border-slate-50">
                          <button
                            type="button"
                            disabled={isBusy}
                            onClick={() => startEditing(note)}
                            title="Edit note"
                            className="inline-flex size-8 items-center justify-center rounded-lg text-slate-400 hover:bg-slate-100 hover:text-slate-700 transition"
                          >
                            <Pencil className="size-3.5" aria-hidden />
                          </button>
                          {canDelete && (
                            <button
                              type="button"
                              disabled={isBusy}
                              onClick={() => setNoteToDelete(note)}
                              title="Delete note"
                              className="inline-flex size-8 items-center justify-center rounded-lg text-slate-400 hover:bg-red-50 hover:text-red-600 transition"
                            >
                              {deletingId === note.id ? (
                                <Loader2 className="size-3.5 animate-spin" aria-hidden />
                              ) : (
                                <Trash2 className="size-3.5" aria-hidden />
                              )}
                            </button>
                          )}
                        </div>
                      )}
                    </div>
                  )
                })}
              </div>
            )}
          </section>

          {/* History / Completed Section (Collapsible Accordion) */}
          <section className="overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-sm">
            <button
              type="button"
              onClick={() => setHistoryOpen((v) => !v)}
              aria-expanded={isHistoryExpanded}
              aria-controls="completed-notes-panel"
              className="flex w-full items-center justify-between px-4 py-3.5 text-start hover:bg-slate-50/80 transition"
            >
              <div className="flex items-center gap-3">
                <div className="flex size-8 shrink-0 items-center justify-center rounded-xl bg-slate-100 text-slate-600">
                  <CheckCircle2 className="size-4" aria-hidden />
                </div>
                <h2 className="text-sm font-semibold text-slate-900">Completed Notes</h2>
              </div>
              <div className="flex items-center gap-2">
                <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-xs font-medium text-slate-600">
                  {completedNotes.length} completed
                </span>
                <ChevronDown
                  className={cn('size-4 text-slate-400 transition-transform duration-200', isHistoryExpanded && 'rotate-180')}
                  aria-hidden
                />
              </div>
            </button>

            {isHistoryExpanded && (
              <div id="completed-notes-panel" className="border-t border-slate-100 p-3.5 sm:p-4 space-y-2.5 bg-slate-50/40">
                {completedNotes.length === 0 ? (
                  <div className="py-8 text-center text-xs text-slate-400">
                    {debouncedSearch ? `No completed notes match "${debouncedSearch}"` : 'No completed notes'}
                  </div>
                ) : (
                  completedNotes.map((note) => {
                    const isBusy = togglingId === note.id || deletingId === note.id

                    return (
                      <div
                        key={note.id}
                        className="flex flex-col sm:flex-row sm:items-start justify-between gap-3 rounded-xl border border-slate-100 bg-white p-3.5 shadow-2xs opacity-75 hover:opacity-100 transition"
                      >
                        <div className="flex items-start gap-3 flex-1 min-w-0">
                          {/* Checked button to restore */}
                          <button
                            type="button"
                            disabled={isBusy}
                            onClick={() => void handleToggle(note)}
                            title="Mark as active"
                            aria-label="Restore to active checklist"
                            className="mt-0.5 flex size-6 shrink-0 items-center justify-center rounded-lg bg-emerald-100/70 border border-emerald-300 text-emerald-700 hover:bg-emerald-200 transition disabled:opacity-50"
                          >
                            {togglingId === note.id ? (
                              <Loader2 className="size-3.5 animate-spin" />
                            ) : (
                              <Check className="size-3.5" aria-hidden />
                            )}
                          </button>

                          <div className="flex-1 min-w-0">
                            <p className="text-sm line-through text-slate-400 break-words whitespace-pre-wrap leading-relaxed">
                              {note.text}
                            </p>
                            <div className="mt-1 flex flex-wrap items-center gap-2 text-[11px] text-slate-400">
                              <span>Completed</span>
                              <span>·</span>
                              <span>{formatWhen(note.updatedAt)}</span>
                              {isAdmin && note.user && (
                                <span className="inline-flex items-center gap-1 rounded-full bg-slate-100 px-2 py-0.5 text-[11px] font-medium text-slate-500">
                                  <UserIcon className="size-2.5 text-slate-400" />
                                  {note.user.email.split('@')[0]}
                                </span>
                              )}
                            </div>
                          </div>
                        </div>

                        {canDelete && (
                          <div className="flex items-center justify-end shrink-0">
                            <button
                              type="button"
                              disabled={isBusy}
                              onClick={() => setNoteToDelete(note)}
                              title="Delete note permanently"
                              className="inline-flex size-8 items-center justify-center rounded-lg text-slate-400 hover:bg-red-50 hover:text-red-600 transition"
                            >
                              {deletingId === note.id ? (
                                <Loader2 className="size-3.5 animate-spin" aria-hidden />
                              ) : (
                                <Trash2 className="size-3.5" aria-hidden />
                              )}
                            </button>
                          </div>
                        )}
                      </div>
                    )
                  })
                )}
              </div>
            )}
          </section>
        </div>
      )}

      {/* Delete Note Confirmation Modal */}
      <ConfirmModal
        open={Boolean(noteToDelete)}
        title="Delete Notebook Note?"
        description={
          noteToDelete ? (
            <>
              Are you sure you want to permanently delete this note{noteToDelete.text ? `: "${noteToDelete.text.slice(0, 80)}${noteToDelete.text.length > 80 ? '...' : ''}"` : ''}? This action cannot be undone.
            </>
          ) : undefined
        }
        confirmText="Delete Note"
        variant="danger"
        busy={Boolean(noteToDelete && deletingId === noteToDelete.id)}
        onClose={() => setNoteToDelete(null)}
        onConfirm={async () => {
          if (noteToDelete) {
            await handleDelete(noteToDelete.id)
            setNoteToDelete(null)
          }
        }}
      />
    </>
  )
}

