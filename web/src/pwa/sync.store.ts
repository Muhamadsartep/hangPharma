import { create } from 'zustand'
import type { ReplayResult } from './protocol'

const MAX_FAILURES = 20

interface SyncState {
  isOnline: boolean
  queueSize: number
  replayBlocked: boolean
  failures: ReplayResult[]
  setOnline: (online: boolean) => void
  setQueueSize: (size: number) => void
  setReplayBlocked: (blocked: boolean) => void
  recordResult: (result: ReplayResult) => void
  dismissFailure: (idempotencyKey: string) => void
}

export const useSyncStore = create<SyncState>()((set) => ({
  isOnline: typeof navigator === 'undefined' ? true : navigator.onLine,
  queueSize: 0,
  replayBlocked: false,
  failures: [],
  setOnline: (isOnline) => set({ isOnline }),
  setQueueSize: (queueSize) => set({ queueSize }),
  setReplayBlocked: (replayBlocked) => set({ replayBlocked }),
  recordResult: (result) =>
    set((s) => ({
      replayBlocked: false,
      failures: result.ok ? s.failures : [result, ...s.failures].slice(0, MAX_FAILURES),
    })),
  dismissFailure: (key) => set((s) => ({ failures: s.failures.filter((f) => f.idempotencyKey !== key) })),
}))
