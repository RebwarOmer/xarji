import { Link, usePage } from '@inertiajs/react';
import { useState } from 'react';

export default function AppLayout({ title, children }) {
    const { auth, flash } = usePage().props;
    const [mobileOpen, setMobileOpen] = useState(false);
    const links = [['Dashboard', '/dashboard'], ['Expenses', '/expenses'], ['Log', '/log'], ['Income', '/income'], ['Profile', '/profile']];

    return <div className="min-h-screen bg-[#0d1321] text-slate-100">
        <header className="border-b border-slate-800 bg-[#111a2b] px-6 py-4 lg:hidden">
            <div className="flex items-center justify-between gap-4">
                <Link href="/expenses" className="text-lg font-bold tracking-tight text-white">Xarji</Link>
                <div className="flex items-center gap-3">
                    <p className="hidden text-sm text-slate-400 sm:block">{auth.user?.name}</p>
                    <button type="button" onClick={() => setMobileOpen((value) => !value)} className="inline-flex h-11 w-11 items-center justify-center rounded-xl border border-slate-700 bg-slate-900 text-slate-200 hover:bg-slate-800">
                        <span className="sr-only">Toggle navigation</span>
                        <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                            <path d="M4 7h16M4 12h16M4 17h16" />
                        </svg>
                    </button>
                </div>
            </div>
            {mobileOpen && <nav className="mt-4 flex flex-col gap-2 border-t border-slate-800 pt-4">
                {links.map(([label, href]) => <Link key={href} href={href} className="rounded-xl px-4 py-3 text-sm font-medium text-slate-300 hover:bg-mint hover:text-ink">{label}</Link>)}
                <Link as="button" method="post" href="/logout" className="rounded-xl px-4 py-3 text-left text-sm font-medium text-slate-300 hover:bg-coral hover:text-ink">Logout</Link>
            </nav>}
        </header>

        <aside className="hidden border-b border-slate-800 bg-[#111a2b] px-6 py-5 lg:fixed lg:inset-y-0 lg:w-64 lg:border-r lg:border-b-0 lg:block">
            <Link href="/expenses" className="text-lg font-bold tracking-tight text-white">Xarji</Link>
            <p className="mt-1 text-sm text-slate-400">{auth.user?.name}</p>
            <nav className="mt-6 flex gap-2 lg:flex-col">
                {links.map(([label, href]) => <Link key={href} href={href} className="rounded-lg px-3 py-2 text-sm font-medium text-slate-300 hover:bg-mint hover:text-ink">{label}</Link>)}
                <Link as="button" method="post" href="/logout" className="rounded-lg px-3 py-2 text-left text-sm font-medium text-slate-300 hover:bg-coral hover:text-ink">Logout</Link>
            </nav>
        </aside>

        <main className="mx-auto max-w-6xl px-6 py-9 lg:ml-64 lg:px-12">
            <div className="mb-8 flex items-end justify-between"><div><p className="text-sm font-semibold uppercase tracking-widest text-slate-500">Personal spending</p><h1 className="mt-1 text-3xl font-bold tracking-tight text-white">{title}</h1></div></div>
            {flash.success && <p className="mb-5 rounded-xl bg-mint px-4 py-3 text-sm font-medium">{flash.success}</p>}
            {flash.error && <p className="mb-5 rounded-xl bg-red-100 px-4 py-3 text-sm font-medium text-red-800">{flash.error}</p>}
            {children}
        </main>
    </div>;
}
