const modules = [
  { name: "Digital Wallet", description: "Account balances and simulated top-ups", status: "Planned" },
  { name: "Transfers", description: "Atomic transfers and double-entry ledger", status: "Planned" },
  { name: "Merchant Payments", description: "Payment requests and settlement tracking", status: "Planned" },
  { name: "Admin & Audit", description: "Role controls, reports and activity logs", status: "Planned" },
];

export default function Home() {
  return (
    <main className="min-h-screen p-6 md:p-12">
      <div className="mx-auto max-w-5xl">
        <header className="mb-10 flex items-center justify-between gap-4">
          <span className="text-2xl font-bold tracking-tight text-blue-950">◈ FinCore</span>
          <span className="rounded-full bg-amber-100 px-3 py-1 text-xs font-semibold text-amber-800">SANDBOX · NO REAL MONEY</span>
        </header>
        <section className="rounded-3xl bg-slate-900 p-8 text-white shadow-xl md:p-12">
          <div className="mb-3 text-sm font-semibold uppercase tracking-widest text-sky-300">Full-stack fintech portfolio</div>
          <h1 className="max-w-2xl text-4xl font-bold leading-tight md:text-5xl">Secure payments begin with trustworthy engineering.</h1>
          <p className="mt-5 max-w-2xl text-slate-300">A practical sandbox for wallet management, transfer consistency, merchant payments and audit trails.</p>
          <div className="mt-8 flex flex-wrap gap-3"><a className="rounded-lg bg-sky-400 px-5 py-3 font-semibold text-slate-950" href="http://localhost:8000/docs" target="_blank" rel="noreferrer">View API Docs</a><a className="rounded-lg border border-slate-500 px-5 py-3 font-semibold" href="http://localhost:8000/api/v1/health" target="_blank" rel="noreferrer">Backend Health</a></div>
        </section>
        <h2 className="mt-10 text-xl font-bold">Platform modules</h2>
        <div className="mt-4 grid gap-4 md:grid-cols-2">{modules.map((module) => <article className="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm" key={module.name}><div className="flex justify-between gap-3"><h3 className="font-bold">{module.name}</h3><span className="text-xs font-semibold text-slate-500">{module.status}</span></div><p className="mt-2 text-sm text-slate-600">{module.description}</p></article>)}</div>
        <p className="mt-8 text-sm text-slate-500">Step 1 starter: frontend landing page + FastAPI health endpoint. Financial modules are not implemented yet.</p>
      </div>
    </main>
  );
}
