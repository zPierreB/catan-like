import { useEffect, useState } from 'react'

type Status = 'checking' | 'up' | 'down'

const LABELS: Record<Status, string> = {
  checking: 'vérification…',
  up: 'en ligne',
  down: 'injoignable',
}

type Props = {
  name: string
  url: string
}

function ServiceStatus({ name, url }: Props) {
  const [status, setStatus] = useState<Status>('checking')

  useEffect(() => {
    let ignore = false

    fetch(url)
      .then((response) => response.ok)
      .catch(() => false)
      .then((ok) => {
        if (!ignore) setStatus(ok ? 'up' : 'down')
      })

    return () => {
      ignore = true
    }
  }, [url])

  return (
    <li>
      {name} : {LABELS[status]}
    </li>
  )
}

export default ServiceStatus
