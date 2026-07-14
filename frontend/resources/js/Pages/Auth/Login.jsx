import { Head } from '@inertiajs/react';

export default function Login() {
    return <main className="relative grid min-h-screen place-items-center overflow-hidden bg-[#0b1020] p-6 text-slate-100"><Head title="Sign in" />
        <div className="absolute -left-32 -top-28 size-96 rounded-full bg-mint/15 blur-3xl" /><div className="absolute -bottom-32 -right-24 size-96 rounded-full bg-indigo-500/15 blur-3xl" />
        <section className="relative grid w-full max-w-4xl overflow-hidden rounded-[2rem] border border-slate-700/70 bg-[#121b30]/95 shadow-2xl shadow-black/40 md:grid-cols-[1.1fr_.9fr]">
            <div className="p-9 sm:p-12"><div className="flex size-12 items-center justify-center rounded-2xl bg-mint text-xl font-black text-ink">X</div><p className="mt-8 text-sm font-semibold uppercase tracking-[0.24em] text-mint">Xarji</p><h1 className="mt-4 max-w-md text-4xl font-bold tracking-tight text-white sm:text-5xl">Know where your money goes.</h1><p className="mt-5 max-w-md leading-7 text-slate-400">Log everyday spending, find the patterns, and make each dinar count.</p></div>
            <div className="flex flex-col justify-center border-t border-slate-700/70 bg-slate-950/30 p-9 md:border-l md:border-t-0 sm:p-12"><p className="text-sm font-medium text-slate-400">Welcome back</p><h2 className="mt-2 text-2xl font-bold text-white">Sign in to Xarji</h2><p className="mt-3 text-sm leading-6 text-slate-400">Your account is protected by Google sign-in.</p><a href="/auth/google" className="mt-8 flex w-full items-center justify-center gap-3 rounded-xl bg-white px-4 py-3 font-semibold text-slate-900 transition hover:bg-mint"><span className="grid size-5 place-items-center rounded-full bg-[#4285f4] text-xs font-bold text-white">G</span>Continue with Google</a><p className="mt-5 text-center text-xs leading-5 text-slate-500">Xarji never sees or stores your Google password.</p></div>
        </section>
    </main>;
}
