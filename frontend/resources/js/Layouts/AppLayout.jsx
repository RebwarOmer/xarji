import { Link, usePage } from '@inertiajs/react';

export default function AppLayout({ title, children }) {
    const { auth, flash } = usePage().props;
    const links = [['Dashboard', '/dashboard'], ['Expenses', '/expenses'], ['Profile', '/profile']];

    return <div className="min-h-screen bg-[#0d1321] text-slate-100">
        <aside className="border-b border-slate-800 bg-[#111a2b] px-6 py-5 lg:fixed lg:inset-y-0 lg:w-64 lg:border-r lg:border-b-0">
            <Link href="/expenses" className="text-lg font-bold tracking-tight text-white">Spendwell</Link>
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
