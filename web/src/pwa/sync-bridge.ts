import { useAuthStore } from '../features/auth/auth.store'
import { isSwToPageMessage, type PageToSwMessage } from './protocol'
import { useSyncStore } from './sync.store'

async function postToServiceWorker(message: PageToSwMessage): Promise<void> {
  if (!('serviceWorker' in navigator)) return
  const registration = await navigator.serviceWorker.ready
  registration.active?.postMessage(message)
}

export const requestReplay = (): Promise<void> => postToServiceWorker({ type: 'REPLAY_ORDER_BATCHES' })

/**
 * Wires SW messages into the sync store and triggers replay on reconnect / sign-in.
 * Covers browsers without the Background Sync API (Safari, Firefox), where `sync` events never fire.
 */
export function startSyncBridge(): () => void {
  if (!('serviceWorker' in navigator)) return () => undefined
  const sync = useSyncStore.getState()

  const onMessage = (event: MessageEvent<unknown>) => {
    const data = event.data
    if (!isSwToPageMessage(data)) return
    switch (data.type) {
      case 'QUEUE_SIZE':
        sync.setQueueSize(data.size)
        break
      case 'ORDER_BATCH_QUEUED':
        break
      case 'ORDER_BATCH_REPLAYED':
        sync.recordResult(data.result)
        break
      case 'REPLAY_BLOCKED':
        sync.setReplayBlocked(true)
        break
    }
  }

  const onOnline = () => {
    sync.setOnline(true)
    void requestReplay()
  }
  const onOffline = () => sync.setOnline(false)

  navigator.serviceWorker.addEventListener('message', onMessage)
  window.addEventListener('online', onOnline)
  window.addEventListener('offline', onOffline)

  const unsubscribeAuth = useAuthStore.subscribe((state, prev) => {
    if (state.status === 'authenticated' && prev.status !== 'authenticated') void requestReplay()
  })

  void postToServiceWorker({ type: 'GET_QUEUE_SIZE' })

  return () => {
    navigator.serviceWorker.removeEventListener('message', onMessage)
    window.removeEventListener('online', onOnline)
    window.removeEventListener('offline', onOffline)
    unsubscribeAuth()
  }
}
