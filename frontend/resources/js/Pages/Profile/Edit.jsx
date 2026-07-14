import { Head, useForm } from '@inertiajs/react';
import AppLayout from '../../Layouts/AppLayout';

export default function ProfileEdit({ user }) {
    const form = useForm({ name: user.name });
    const submit = (event) => { event.preventDefault(); form.patch('/profile'); };
    return <AppLayout title="Profile"><Head title="Profile" />
        <form onSubmit={submit} className="max-w-xl rounded-2xl bg-[#111a2b] p-6 ring-1 ring-slate-800"><label className="block text-sm font-medium text-slate-200">Name<input value={form.data.name} onChange={event => form.setData('name', event.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white outline-none focus:border-mint" />{form.errors.name && <span className="mt-1 block text-sm text-red-400">{form.errors.name}</span>}</label><label className="mt-5 block text-sm font-medium text-slate-200">Google account email<input disabled value={user.email} className="mt-2 w-full rounded-lg border border-slate-800 bg-slate-900 px-3 py-2 text-slate-400" /></label><button disabled={form.processing} className="mt-6 rounded-lg bg-mint px-4 py-2 font-semibold text-ink disabled:opacity-60">Save profile</button></form>
    </AppLayout>;
}
