export default function Foundation() {
    return (
        <main className="min-h-screen bg-slate-50 px-6 py-10 text-ink sm:px-10">
            <div className="mx-auto max-w-4xl overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-xl shadow-slate-200/60">
                <section className="bg-ink px-8 py-12 text-white sm:px-12">
                    <p className="mb-3 text-sm font-semibold tracking-[0.2em] text-mint uppercase">Personal spending tracker</p>
                    <h1 className="max-w-xl text-4xl font-semibold tracking-tight sm:text-5xl">A clean foundation for intentional spending.</h1>
                    <p className="mt-5 max-w-xl text-lg leading-8 text-slate-300">Laravel, Inertia, React, and Tailwind are connected across the dedicated backend and frontend folders.</p>
                </section>
                <section className="grid gap-4 p-8 sm:grid-cols-3 sm:p-12">
                    {[
                        ['Laravel', 'Routes and sessions stay same-origin.'],
                        ['Inertia + React', 'Pages are rendered through the Laravel adapter.'],
                        ['Tailwind', 'Utility styling compiles from frontend resources.'],
                    ].map(([title, detail], index) => (
                        <article key={title} className="rounded-2xl border border-slate-200 p-5">
                            <span className="mb-6 flex size-8 items-center justify-center rounded-full bg-mint text-sm font-bold text-ink">0{index + 1}</span>
                            <h2 className="font-semibold">{title}</h2>
                            <p className="mt-2 text-sm leading-6 text-slate-500">{detail}</p>
                        </article>
                    ))}
                </section>
            </div>
        </main>
    );
}
