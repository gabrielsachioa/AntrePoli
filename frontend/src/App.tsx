import { useState } from 'react'

function App() {
 
  const [status, setStatus] = useState<string>('Not tested yet');

  const apiUrl = import.meta.env.VITE_API_URL;
  
  async function testConnection() {
    setStatus('Test aja...');
    try {
      const response = await fetch(apiUrl);
      setStatus(`Backend berhasil merespon dengan status: ${response.status}`);
    } catch (error) {
      setStatus('Backend gagal merespon!');
    }
  }

  return (
    <main className="min-h-screen bg-slate-50 p-8 text-slate-900">
      <div className="mx-auto max-w-2xl">
        <h1 className="text-2xl font-bold">Frontend Ready</h1>
        <p className="mt-2 text-sm text-slate-600">
          React, Vite, TypeScript, dan Tailwind CSS siap dipakai.
        </p>
      </div>

      <div className="mx-auto max-w-2xl mt-5">
        <h2 className="font-bold text-lg">Tes API & CORS Origin</h2>
	<p><strong>URL:</strong> {apiUrl || 'UNDEFINED (Check .env files)'}</p>
	<button onClick={testConnection} className="bg-red-400">Tes hasilnya</button>
	<p><strong>Hasil:</strong> {status}</p>
      </div>
    </main>
  )
}

export default App
