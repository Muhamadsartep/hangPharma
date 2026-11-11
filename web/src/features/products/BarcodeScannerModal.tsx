import { Html5Qrcode } from 'html5-qrcode'
import { Camera, Loader2, RotateCw, ShieldAlert, X } from 'lucide-react'
import { useEffect, useId, useRef, useState } from 'react'
import { cn } from '../../lib/cn'

interface BarcodeScannerModalProps {
  open: boolean
  onClose: () => void
  onScan: (barcode: string) => void
}

function resolveCameraError(err: unknown): string {
  const isSecure = typeof window !== 'undefined' ? window.isSecureContext : true
  const isLocalhost =
    typeof window !== 'undefined' &&
    (window.location.hostname === 'localhost' ||
      window.location.hostname === '127.0.0.1' ||
      window.location.hostname === '[::1]')

  const errStr =
    err instanceof Error
      ? `${err.name}: ${err.message}`
      : typeof err === 'string'
        ? err
        : ''

  // 1. Insecure context (HTTP over LAN IP)
  if (!isSecure && !isLocalhost) {
    return 'Camera access requires HTTPS or localhost. Please ensure your browser has granted camera permissions.'
  }

  // 2. NotReadableError / Could not start video source
  if (/NotReadableError|Could not start video source/i.test(errStr)) {
    return 'Camera access requires HTTPS or localhost. Please ensure your browser has granted camera permissions (or close any app currently using the camera).'
  }

  // 3. NotAllowedError / Permission denied
  if (/NotAllowedError|PermissionDeniedError|Permission denied/i.test(errStr)) {
    return 'Camera permission was denied. Please allow camera permissions in your browser settings.'
  }

  // 4. NotFoundError / Device not found
  if (/NotFoundError|DevicesNotFoundError|no camera/i.test(errStr)) {
    return 'No camera was found on this device.'
  }

  // 5. OverconstrainedError
  if (/OverconstrainedError/i.test(errStr)) {
    return 'The requested camera is not available on this device.'
  }

  return (
    errStr ||
    'Camera access requires HTTPS or localhost. Please ensure your browser has granted camera permissions.'
  )
}

export function BarcodeScannerModal({ open, onClose, onScan }: BarcodeScannerModalProps) {
  const containerId = useId().replace(/:/g, '')
  const [error, setError] = useState<string | null>(null)
  const [starting, setStarting] = useState(true)
  const [retryCount, setRetryCount] = useState(0)
  const scannerRef = useRef<Html5Qrcode | null>(null)
  const onScanRef = useRef(onScan)
  onScanRef.current = onScan
  const onCloseRef = useRef(onClose)
  onCloseRef.current = onClose

  const handleRetry = () => {
    setError(null)
    setStarting(true)
    setRetryCount((c) => c + 1)
  }

  useEffect(() => {
    if (!open) return

    let isMounted = true
    const elementId = `scanner-${containerId}`
    setError(null)
    setStarting(true)

    const isSecure = typeof window !== 'undefined' ? window.isSecureContext : true
    const isLocalhost =
      typeof window !== 'undefined' &&
      (window.location.hostname === 'localhost' ||
        window.location.hostname === '127.0.0.1' ||
        window.location.hostname === '[::1]')
    const hasMediaDevices =
      typeof navigator !== 'undefined' &&
      Boolean(navigator.mediaDevices && typeof navigator.mediaDevices.getUserMedia === 'function')

    // Early validation for insecure context or missing mediaDevices API
    if (!hasMediaDevices || (!isSecure && !isLocalhost)) {
      setStarting(false)
      setError('Camera access requires HTTPS or localhost. Please ensure your browser has granted camera permissions.')
      return
    }

    const scanner = new Html5Qrcode(elementId, { verbose: false })
    scannerRef.current = scanner

    const scannerConfig = {
      fps: 15,
      qrbox: { width: 260, height: 160 },
      aspectRatio: 1.33,
    }

    const handleSuccess = (decodedText: string) => {
      if (!isMounted) return
      if (typeof navigator !== 'undefined' && 'vibrate' in navigator) {
        try {
          navigator.vibrate(100)
        } catch {
          // Ignore vibration errors
        }
      }
      scanner
        .stop()
        .then(() => scanner.clear())
        .catch(() => {})
        .finally(() => {
          onScanRef.current(decodedText.trim())
          onCloseRef.current()
        })
    }

    const handleFrame = () => {
      // Frame-by-frame non-match; ignored silently
    }

    const startScanner = async () => {
      try {
        await scanner.start({ facingMode: 'environment' }, scannerConfig, handleSuccess, handleFrame)
        if (isMounted) setStarting(false)
      } catch (firstErr) {
        // Fallback for devices without an environment camera (e.g. desktop webcam)
        if ((isSecure || isLocalhost) && isMounted) {
          try {
            await scanner.start({ facingMode: 'user' }, scannerConfig, handleSuccess, handleFrame)
            if (isMounted) setStarting(false)
            return
          } catch {
            // Fallback also failed, propagate original error
          }
        }
        throw firstErr
      }
    }

    startScanner().catch((err: unknown) => {
      if (!isMounted) return
      setStarting(false)
      setError(resolveCameraError(err))
    })

    return () => {
      isMounted = false
      if (scanner.isScanning) {
        scanner
          .stop()
          .then(() => scanner.clear())
          .catch(() => {})
      } else {
        try {
          scanner.clear()
        } catch {
          // Ignore clear errors
        }
      }
    }
  }, [open, containerId, retryCount])

  if (!open) return null

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-label="Scan barcode"
      className="fixed inset-0 z-50 flex flex-col items-center justify-between bg-black/95 p-4 sm:p-6 text-white backdrop-blur-sm"
    >
      {/* Top Header */}
      <div className="flex w-full max-w-md items-center justify-between pb-4">
        <div className="flex items-center gap-2">
          <Camera className="size-5 text-emerald-400" aria-hidden />
          <h2 className="text-base font-semibold">Scan Barcode</h2>
        </div>
        <button
          type="button"
          onClick={onClose}
          aria-label="Close scanner"
          className="inline-flex size-10 items-center justify-center rounded-full bg-white/10 text-white hover:bg-white/20 transition active:scale-95"
        >
          <X className="size-5" aria-hidden />
        </button>
      </div>

      {/* Center Viewfinder */}
      <div className="relative my-auto flex w-full max-w-sm flex-col items-center justify-center">
        <div
          className={cn(
            'relative w-full overflow-hidden rounded-2xl border-2 bg-black shadow-2xl transition-colors',
            error ? 'border-red-500/40' : 'border-emerald-500/80',
          )}
        >
          {/* HTML5 QR Code Mount Element */}
          <div id={`scanner-${containerId}`} className="w-full" />

          {/* Loading Indicator */}
          {starting && (
            <div className="absolute inset-0 flex flex-col items-center justify-center bg-black/80 text-xs text-slate-300">
              <Loader2 className="size-7 animate-spin text-emerald-400" aria-hidden />
              <span className="mt-2">Starting camera...</span>
            </div>
          )}

          {/* Visual Target Frame & Laser */}
          {!starting && !error && (
            <div className="pointer-events-none absolute inset-0 flex items-center justify-center">
              <div className="relative size-48 sm:size-56 rounded-xl border border-dashed border-emerald-400/80 shadow-[0_0_20px_rgba(16,185,129,0.3)]">
                {/* Horizontal scanning laser line */}
                <div className="absolute inset-x-2 top-1/2 h-0.5 bg-emerald-400 shadow-[0_0_8px_#34d399] animate-pulse" />
              </div>
            </div>
          )}
        </div>

        {/* Error State */}
        {error ? (
          <div className="mt-4 w-full rounded-2xl border border-red-500/30 bg-red-950/70 p-4 text-center text-xs text-red-200 shadow-xl backdrop-blur-md">
            <div className="mx-auto mb-2 flex size-10 items-center justify-center rounded-full bg-red-500/20 text-red-400">
              <ShieldAlert className="size-5" aria-hidden />
            </div>
            <p className="font-semibold text-sm text-red-200">Camera unavailable</p>
            <p className="mt-1.5 leading-relaxed text-red-300/90">{error}</p>

            <p className="mt-2.5 text-[11px] text-red-300/70">
              Tip: You can close the scanner and enter the barcode manually.
            </p>

            <div className="mt-4 flex items-center justify-center gap-2">
              <button
                type="button"
                onClick={handleRetry}
                className="inline-flex h-9 items-center gap-1.5 rounded-lg bg-white/20 px-3.5 text-xs font-semibold text-white hover:bg-white/30 transition active:scale-95"
              >
                <RotateCw className="size-3.5" aria-hidden />
                Retry
              </button>
              <button
                type="button"
                onClick={onClose}
                className="inline-flex h-9 items-center rounded-lg border border-white/20 bg-transparent px-3.5 text-xs font-semibold text-white hover:bg-white/10 transition active:scale-95"
              >
                Enter manually
              </button>
            </div>
          </div>
        ) : (
          <p className="mt-4 text-center text-xs text-slate-300">
            Align barcode inside the frame to scan automatically
          </p>
        )}
      </div>

      {/* Bottom Cancel Action */}
      <div className="w-full max-w-md pt-4">
        <button
          type="button"
          onClick={onClose}
          className="h-11 w-full rounded-xl border border-white/20 bg-white/10 text-xs font-semibold text-white hover:bg-white/20 transition active:scale-95"
        >
          Cancel
        </button>
      </div>
    </div>
  )
}
