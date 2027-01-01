import ServiceStatus from './ServiceStatus.tsx'

function App() {
  return (
    <main>
      <h1>Catan</h1>
      <p>Le plateau arrive bientôt.</p>

      <h2>État des services</h2>
      <ul>
        <ServiceStatus name="Parties" url="/api/parties/up" />
        <ServiceStatus name="Classement" url="/api/classement/up" />
      </ul>
    </main>
  )
}

export default App
