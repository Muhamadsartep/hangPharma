import { useEffect, useState } from 'react'

const MOBILE_QUERY = '(max-width: 768px)'

const getLimit = (): number => {
  if (typeof window === 'undefined') return 10
  return window.matchMedia(MOBILE_QUERY).matches ? 5 : 10
}

/**
 * Hook that returns responsive pagination limits:
 * - 5 items per page on mobile devices (<= 768px)
 * - 10 items per page on desktop screens (> 768px)
 */
export function usePaginationLimit(): number {
  const [limit, setLimit] = useState<number>(getLimit)

  useEffect(() => {
    if (typeof window === 'undefined') return

    const mql = window.matchMedia(MOBILE_QUERY)
    const update = (e: MediaQueryListEvent | MediaQueryList) => {
      setLimit(e.matches ? 5 : 10)
    }

    setLimit(mql.matches ? 5 : 10)

    if (mql.addEventListener) {
      mql.addEventListener('change', update)
      return () => mql.removeEventListener('change', update)
    } else {
      mql.addListener(update)
      return () => mql.removeListener(update)
    }
  }, [])

  return limit
}

