import { useLocation } from 'react-router-dom'

/** Shows a one-off message passed through navigation state. */
export default function FlashNotice() {
  const { state } = useLocation()
  if (!state?.notice) return null
  return <p className="notice" role="status">{state.notice}</p>
}
