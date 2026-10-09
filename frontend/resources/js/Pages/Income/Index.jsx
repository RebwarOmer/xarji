import { Head, useForm } from '@inertiajs/react';
import { useState, useEffect } from 'react';
import AppLayout from '../../Layouts/AppLayout';

const money = (value) => new Intl.NumberFormat('en-IQ', { style: 'currency', currency: 'IQD', maximumFractionDigits: 0 }).format(value);

export default function IncomeIndex({ incomes, totalIncome, todayTotal, today, lockEnabled, locked }) {
    const form = useForm({ source: '', amount: '', received_on: today, note: '' });
    const lockForm = useForm({ action: lockEnabled ? 'change' : 'set', passcode: '', passcode_confirmation: '', current_passcode: '' });
    const unlockForm = useForm({ passcode: '' });
    const editForm = useForm({ id: null, source: '', amount: '', received_on: today, note: '' });
    const deleteForm = useForm();
    const [modalMode, setModalMode] = useState(locked ? 'unlock' : null);
    const [editingId, setEditingId] = useState(null);

    // Keep modal state in sync with server `locked` prop. When a lock is set
    // server-side the page props will update; ensure we close any "set/change"
    // modal and show the unlock/locked view immediately.
    useEffect(() => {
        if (lockEnabled && locked) {
            // If income is locked, show the unlock modal (or locked view).
            setModalMode('unlock');
        } else {
            // If no longer locked, close any lock-related modal.
            if (modalMode === 'unlock' || modalMode === 'set' || modalMode === 'change' || modalMode === 'disable') {
                setModalMode(null);
            }
        }
    // eslint-disable-next-line react-hooks/exhaustive-deps
    }, [lockEnabled, locked]);

    // When the Income page component unmounts (navigating away) we need to
    // clear the server-side session unlock so the page is locked again.
    useEffect(() => {
        const clearUnlock = () => {
            try {
                const url = '/income/lock/clear';
                const token = document.querySelector('meta[name="csrf-token"]')?.getAttribute('content');
                if (navigator.sendBeacon) {
                    const params = new URLSearchParams();
                    if (token) params.append('_token', token);
                    navigator.sendBeacon(url, params.toString());
                } else {
                    fetch(url, { method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: `_token=${encodeURIComponent(token || '')}` });
                }
            } catch (e) {
                // ignore
            }
        };

        const onBeforeUnload = () => clearUnlock();

        window.addEventListener('beforeunload', onBeforeUnload);

        return () => {
            // component unmount (client-side navigation)
            clearUnlock();
            window.removeEventListener('beforeunload', onBeforeUnload);
        };
    }, []);

    const submit = (event) => {
        event.preventDefault();
        form.post('/income', {
            onSuccess: () => form.reset('source', 'amount', 'received_on', 'note'),
        });
    };

    const openSetLockModal = () => {
        lockForm.setData('action', 'set');
        lockForm.reset('passcode', 'passcode_confirmation', 'current_passcode');
        setModalMode('set');
    };

    const openChangeLockModal = () => {
        lockForm.setData('action', 'change');
        lockForm.reset('passcode', 'passcode_confirmation', 'current_passcode');
        setModalMode('change');
    };

    const openDisableLockModal = () => {
        lockForm.setData('action', 'disable');
        lockForm.reset('passcode', 'passcode_confirmation', 'current_passcode');
        setModalMode('disable');
    };

    const handleLockSubmit = (event) => {
        event.preventDefault();
        lockForm.post('/income/lock', {
            onSuccess: () => setModalMode(null),
        });
    };

    const openEditModal = (income) => {
        editForm.setData({
            id: income.id,
            source: income.source,
            amount: income.amount,
            received_on: income.received_on,
            note: income.note || '',
        });
        setEditingId(income.id);
        setModalMode('edit');
    };

    const handleEditSubmit = (event) => {
        event.preventDefault();
        const id = editForm.data.id;
        editForm.patch(`/income/${id}`, {
            onSuccess: () => {
                setModalMode(null);
                setEditingId(null);
            },
        });
    };

    const openDeleteModal = (income) => {
        setEditingId(income.id);
        setModalMode('delete');
    };

    const handleDelete = (event) => {
        event.preventDefault();
        const id = editingId;
        deleteForm.delete(`/income/${id}`, {
            onSuccess: () => {
                setModalMode(null);
                setEditingId(null);
            },
        });
    };

    const handleUnlockSubmit = (event) => {
        event.preventDefault();
        unlockForm.post('/income/unlock', {
            onSuccess: () => setModalMode(null),
        });
    };

    const isLockedView = lockEnabled && locked;
    const showIncomeContent = !isLockedView;

    return <AppLayout title="Income"><Head title="Income" />
        <div className="space-y-7">
            <section className="grid gap-7 lg:grid-cols-[380px_1fr]">
                <div className="rounded-2xl bg-ink p-6 text-white shadow-lg">
                    <div className="flex items-center justify-between gap-4">
                        <div>
                            <h2 className="text-xl font-semibold">Add income</h2>
                            <p className="mt-2 text-sm text-slate-400">Add a new income entry to your log.</p>
                        </div>
                        <button type="button" onClick={lockEnabled ? openDisableLockModal : openSetLockModal} className="rounded-full border border-slate-700 bg-slate-900 px-4 py-2 text-sm font-semibold text-slate-200 hover:bg-slate-800">
                            {lockEnabled ? 'Manage lock' : 'Lock income'}
                        </button>
                    </div>

                    {isLockedView ? <div className="mt-8 rounded-2xl border border-slate-800 bg-slate-950/70 p-6 text-center">
                        <p className="text-sm text-slate-400">Income is locked.</p>
                        <button type="button" onClick={() => setModalMode('unlock')} className="mt-4 rounded-lg bg-mint px-4 py-3 font-semibold text-ink">Unlock income</button>
                    </div> : <form onSubmit={submit}>
                        {[['source', 'Source', 'text'], ['amount', 'Amount (IQD)', 'number'], ['received_on', 'Date', 'date'], ['note', 'Note', 'text']].map(([name, label, type]) => <label key={name} className="mt-5 block text-sm font-medium">
                            {label}
                            <input type={type} step={type === 'number' ? '0.01' : undefined} value={form.data[name]} onChange={e => form.setData(name, e.target.value)} className="mt-2 w-full rounded-lg border border-slate-600 bg-slate-800 px-3 py-2 text-white outline-none focus:border-mint" />
                            {form.errors[name] && <span className="mt-1 block text-sm text-coral">{form.errors[name]}</span>}
                        </label>)}
                        <button disabled={form.processing} className="mt-6 w-full rounded-lg bg-mint px-4 py-3 font-semibold text-ink disabled:opacity-60">Add income</button>
                    </form>}
                </div>

                {showIncomeContent && <section className="rounded-2xl border border-slate-800 bg-[#111a2b] p-6">
                    <div className="grid gap-4 md:grid-cols-2">
                        <div className="rounded-2xl border border-slate-800 bg-slate-950/70 p-5">
                            <p className="text-sm text-slate-400">Total income</p>
                            <p className={`mt-2 text-3xl font-semibold ${totalIncome < 0 ? 'text-red-500' : 'text-mint'}`}>{money(totalIncome)}</p>
                            <p className="mt-2 text-sm text-slate-400">{totalIncome < 0 ? 'Negative balance (expenses exceed income).' : 'All recorded income minus expenses.'}</p>
                        </div>
                        <div className="rounded-2xl border border-slate-800 bg-slate-950/70 p-5">
                            <p className="text-sm text-slate-400">Today</p>
                            <p className="mt-2 text-3xl font-semibold text-slate-100">{money(todayTotal)}</p>
                            <p className="mt-2 text-sm text-slate-400">Income received today.</p>
                        </div>
                    </div>
                </section>}
            </section>

                {showIncomeContent && <section className="rounded-2xl border border-slate-800 bg-[#111a2b] p-6">
                <div className="overflow-x-auto">
                    <table className="min-w-full text-left text-sm text-slate-300">
                        <thead className="bg-slate-900/80 text-slate-400">
                            <tr>
                                <th className="px-4 py-3">Date</th>
                                <th className="px-4 py-3">Source</th>
                                <th className="px-4 py-3">Amount</th>
                                <th className="px-4 py-3">Note</th>
                                <th className="px-4 py-3">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            {incomes.length ? incomes.map((income) => <tr key={income.id} className="border-t border-slate-800">
                                <td className="px-4 py-3 whitespace-nowrap">{income.received_on}</td>
                                <td className="px-4 py-3 font-medium text-white">{income.source}</td>
                                <td className="px-4 py-3 whitespace-nowrap font-semibold text-mint">+{money(income.amount)}</td>
                                <td className="px-4 py-3 text-slate-400">{income.note || '—'}</td>
                                <td className="px-4 py-3">
                                    <div className="flex gap-2">
                                        <button type="button" onClick={() => openEditModal(income)} className="rounded-md border border-slate-700 bg-slate-800 px-3 py-1 text-sm text-slate-200">Edit</button>
                                        <button type="button" onClick={() => openDeleteModal(income)} className="rounded-md border border-slate-700 bg-coral px-3 py-1 text-sm text-white">Delete</button>
                                    </div>
                                </td>
                            </tr>) : <tr><td colSpan="5" className="px-4 py-12 text-center text-slate-400">No income recorded yet.</td></tr>}
                        </tbody>
                    </table>
                </div>
            </section>}

            {modalMode === 'set' && <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/80 p-4">
                <form onSubmit={handleLockSubmit} className="w-full max-w-md rounded-3xl bg-[#0f172a] p-6 shadow-2xl">
                    <h2 className="text-xl font-semibold text-white">Set income passcode</h2>
                    <p className="mt-2 text-sm text-slate-400">Enter a 6-digit passcode to lock income.</p>
                    <label className="mt-6 block text-sm font-medium text-slate-200">Passcode<input name="passcode" type="password" inputMode="numeric" pattern="\d{6}" value={lockForm.data.passcode} onChange={(e) => lockForm.setData('passcode', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <label className="mt-4 block text-sm font-medium text-slate-200">Confirm passcode<input name="passcode_confirmation" type="password" inputMode="numeric" pattern="\d{6}" value={lockForm.data.passcode_confirmation} onChange={(e) => lockForm.setData('passcode_confirmation', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <div className="mt-6 flex justify-end gap-3">
                        <button type="button" onClick={() => setModalMode(null)} className="rounded-lg border border-slate-700 px-4 py-2 text-slate-300">Cancel</button>
                        <button type="submit" disabled={lockForm.processing} className="rounded-lg bg-mint px-4 py-2 font-semibold text-ink">Lock income</button>
                    </div>
                </form>
            </div>}

            {modalMode === 'change' && <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/80 p-4">
                <form onSubmit={handleLockSubmit} className="w-full max-w-md rounded-3xl bg-[#0f172a] p-6 shadow-2xl">
                    <h2 className="text-xl font-semibold text-white">Change income passcode</h2>
                    <label className="mt-6 block text-sm font-medium text-slate-200">Current passcode<input name="current_passcode" type="password" inputMode="numeric" pattern="\d{6}" value={lockForm.data.current_passcode} onChange={(e) => lockForm.setData('current_passcode', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <label className="mt-4 block text-sm font-medium text-slate-200">New passcode<input name="passcode" type="password" inputMode="numeric" pattern="\d{6}" value={lockForm.data.passcode} onChange={(e) => lockForm.setData('passcode', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <label className="mt-4 block text-sm font-medium text-slate-200">Confirm new passcode<input name="passcode_confirmation" type="password" inputMode="numeric" pattern="\d{6}" value={lockForm.data.passcode_confirmation} onChange={(e) => lockForm.setData('passcode_confirmation', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <div className="mt-6 flex justify-end gap-3">
                        <button type="button" onClick={() => setModalMode(null)} className="rounded-lg border border-slate-700 px-4 py-2 text-slate-300">Cancel</button>
                        <button type="submit" disabled={lockForm.processing} className="rounded-lg bg-mint px-4 py-2 font-semibold text-ink">Change passcode</button>
                    </div>
                </form>
            </div>}

            {modalMode === 'disable' && <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/80 p-4">
                <form onSubmit={handleLockSubmit} className="w-full max-w-md rounded-3xl bg-[#0f172a] p-6 shadow-2xl">
                    <h2 className="text-xl font-semibold text-white">Disable income lock</h2>
                    <p className="mt-2 text-sm text-slate-400">Enter your current passcode to disable the lock.</p>
                    <label className="mt-6 block text-sm font-medium text-slate-200">Current passcode<input name="current_passcode" type="password" inputMode="numeric" pattern="\d{6}" value={lockForm.data.current_passcode} onChange={(e) => lockForm.setData('current_passcode', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <div className="mt-6 flex justify-end gap-3">
                        <button type="button" onClick={() => setModalMode(null)} className="rounded-lg border border-slate-700 px-4 py-2 text-slate-300">Cancel</button>
                        <button type="submit" disabled={lockForm.processing} className="rounded-lg bg-coral px-4 py-2 font-semibold text-ink">Disable lock</button>
                    </div>
                </form>
            </div>}

            {modalMode === 'unlock' && <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/80 p-4">
                <form onSubmit={handleUnlockSubmit} className="w-full max-w-md rounded-3xl bg-[#0f172a] p-6 shadow-2xl">
                    <h2 className="text-xl font-semibold text-white">Unlock income</h2>
                    <p className="mt-2 text-sm text-slate-400">Enter your passcode to view your income entries for this view.</p>
                    <label className="mt-6 block text-sm font-medium text-slate-200">Passcode<input name="passcode" type="password" inputMode="numeric" pattern="\d{6}" value={unlockForm.data.passcode} onChange={(e) => unlockForm.setData('passcode', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <div className="mt-6 flex justify-end gap-3">
                        <button type="button" onClick={() => setModalMode(null)} className="rounded-lg border border-slate-700 px-4 py-2 text-slate-300">Cancel</button>
                        <button type="submit" disabled={unlockForm.processing} className="rounded-lg bg-mint px-4 py-2 font-semibold text-ink">Unlock</button>
                    </div>
                </form>
            </div>}

            {modalMode === 'edit' && <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/80 p-4">
                <form onSubmit={handleEditSubmit} className="w-full max-w-md rounded-3xl bg-[#0f172a] p-6 shadow-2xl">
                    <h2 className="text-xl font-semibold text-white">Edit income</h2>
                    <label className="mt-6 block text-sm font-medium text-slate-200">Source<input name="source" type="text" value={editForm.data.source} onChange={(e) => editForm.setData('source', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <label className="mt-4 block text-sm font-medium text-slate-200">Amount<input name="amount" type="number" step="0.01" value={editForm.data.amount} onChange={(e) => editForm.setData('amount', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <label className="mt-4 block text-sm font-medium text-slate-200">Date<input name="received_on" type="date" value={editForm.data.received_on} onChange={(e) => editForm.setData('received_on', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <label className="mt-4 block text-sm font-medium text-slate-200">Note<input name="note" type="text" value={editForm.data.note} onChange={(e) => editForm.setData('note', e.target.value)} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                    <div className="mt-6 flex justify-end gap-3">
                        <button type="button" onClick={() => { setModalMode(null); setEditingId(null); }} className="rounded-lg border border-slate-700 px-4 py-2 text-slate-300">Cancel</button>
                        <button type="submit" disabled={editForm.processing} className="rounded-lg bg-mint px-4 py-2 font-semibold text-ink">Save</button>
                    </div>
                </form>
            </div>}

            {modalMode === 'delete' && <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/80 p-4">
                <form onSubmit={handleDelete} className="w-full max-w-md rounded-3xl bg-[#0f172a] p-6 shadow-2xl">
                    <h2 className="text-xl font-semibold text-white">Delete income</h2>
                    <p className="mt-2 text-sm text-slate-400">Are you sure you want to delete this income entry? This action cannot be undone.</p>
                    <div className="mt-6 flex justify-end gap-3">
                        <button type="button" onClick={() => { setModalMode(null); setEditingId(null); }} className="rounded-lg border border-slate-700 px-4 py-2 text-slate-300">Cancel</button>
                        <button type="submit" disabled={deleteForm.processing} className="rounded-lg bg-coral px-4 py-2 font-semibold text-ink">Delete</button>
                    </div>
                </form>
            </div>}
        </div>
    </AppLayout>;
}
