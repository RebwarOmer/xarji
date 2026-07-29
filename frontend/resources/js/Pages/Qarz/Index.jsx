import { Head, useForm } from '@inertiajs/react';
import { HandCoins, Plus, ShieldAlert } from 'lucide-react';
import { useEffect, useState } from 'react';
import AppLayout from '../../Layouts/AppLayout';
import { useLanguage } from '../../i18n/LanguageContext';
import AddQarzModal from './AddQarzModal';
import PayQarzModal from './PayQarzModal';
import QarzCard from './QarzCard';
import QarzMetrics from './QarzMetrics';

export default function QarzIndex({ qarzs = [], lockEnabled = false, locked = false }) {
    const { t } = useLanguage();
    const [filter, setFilter] = useState('all');
    const [isAddModalOpen, setIsAddModalOpen] = useState(false);
    const [editingItem, setEditingItem] = useState(null);
    const [payingItem, setPayingItem] = useState(null);
    const [deletingItem, setDeletingItem] = useState(null);
    const [modalMode, setModalMode] = useState(locked ? 'unlock' : null);

    const lockForm = useForm({ action: lockEnabled ? 'change' : 'set', passcode: '', passcode_confirmation: '', current_passcode: '', redirect_route: 'qarz.index' });
    const unlockForm = useForm({ passcode: '', redirect_route: 'qarz.index' });

    useEffect(() => {
        if (lockEnabled && locked) {
            setModalMode('unlock');
        } else if (['unlock', 'set', 'change', 'disable'].includes(modalMode)) {
            setModalMode(null);
        }
    }, [lockEnabled, locked]);

    const openSetLockModal = () => {
        lockForm.setData({ action: 'set', passcode: '', passcode_confirmation: '', current_passcode: '', redirect_route: 'qarz.index' });
        setModalMode('set');
    };

    const openDisableLockModal = () => {
        lockForm.setData({ action: 'disable', passcode: '', passcode_confirmation: '', current_passcode: '', redirect_route: 'qarz.index' });
        setModalMode('disable');
    };

    // Summary Metrics
    const totalRemaining = qarzs.reduce((sum, item) => sum + Number(item.remaining_balance || 0), 0);
    const totalOriginal = qarzs.reduce((sum, item) => sum + Number(item.total_amount || 0), 0);
    const activeCount = qarzs.filter(i => Number(i.remaining_balance) > 0).length;
    const completedCount = qarzs.filter(i => Number(i.remaining_balance) <= 0).length;

    const sortedQarzs = [...qarzs].sort((a, b) => {
        if (!a.due_date) return 1;
        if (!b.due_date) return -1;
        return new Date(a.due_date) - new Date(b.due_date);
    });

    const activeUpcoming = sortedQarzs.filter(i => Number(i.remaining_balance) > 0);
    const nextDueDate = activeUpcoming.length > 0 ? activeUpcoming[0].due_date : null;

    const filteredQarzs = qarzs.filter(item => {
        if (filter === 'qist') return item.type === 'qist';
        if (filter === 'qarz') return item.type === 'qarz';
        return true;
    });

    const openAddModal = () => {
        setEditingItem(null);
        setIsAddModalOpen(true);
    };

    const openEditModal = (item) => {
        setEditingItem(item);
        setIsAddModalOpen(true);
    };

    const handleDeleteConfirm = () => {
        if (!deletingItem) return;
        useForm().delete(`/qarz/${deletingItem.id}`, {
            onSuccess: () => setDeletingItem(null),
        });
    };

    return (
        <AppLayout title={t('qarzTitle')}>
            <Head title={t('qarz')} />

            {/* Top Metrics */}
            <QarzMetrics
                totalRemaining={totalRemaining}
                totalOriginal={totalOriginal}
                activeCount={activeCount}
                completedCount={completedCount}
                nextDueDate={nextDueDate}
            />

            {/* Filter Tabs & Add Action */}
            <div className="mb-6 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
                <div className="inline-flex rounded-xl bg-slate-900/80 p-1 border border-slate-800">
                    {[
                        { id: 'all', label: t('allRecords'), count: qarzs.length },
                        { id: 'qist', label: t('qistInstallments'), count: qarzs.filter(i => i.type === 'qist').length },
                        { id: 'qarz', label: t('qarzDebt'), count: qarzs.filter(i => i.type === 'qarz').length },
                    ].map(tab => (
                        <button
                            key={tab.id}
                            type="button"
                            onClick={() => setFilter(tab.id)}
                            className={`flex items-center gap-2 rounded-lg px-4 py-2 text-xs sm:text-sm font-semibold transition-all ${
                                filter === tab.id
                                    ? 'bg-mint text-ink font-bold shadow-sm'
                                    : 'text-slate-400 hover:text-slate-200'
                            }`}
                        >
                            {tab.label}
                            <span className={`rounded-full px-2 py-0.5 text-[10px] font-bold ${
                                filter === tab.id ? 'bg-ink/20 text-ink' : 'bg-slate-800 text-slate-400'
                            }`}>
                                {tab.count}
                            </span>
                        </button>
                    ))}
                </div>

                <div className="flex items-center gap-3">
                    <button
                        type="button"
                        onClick={lockEnabled ? openDisableLockModal : openSetLockModal}
                        className="rounded-full border border-slate-700 bg-slate-900 px-4 py-2 text-sm font-semibold text-slate-200 hover:bg-slate-800 transition-all"
                    >
                        {lockEnabled ? t('manageLock') : t('lockQarz')}
                    </button>
                    <button
                        type="button"
                        onClick={openAddModal}
                        className="inline-flex items-center justify-center gap-2 rounded-lg bg-mint px-5 py-2 text-sm font-semibold text-ink hover:opacity-90 transition-all active:scale-[0.98]"
                    >
                        <Plus className="h-4 w-4" /> {t('addDebtQist')}
                    </button>
                </div>
            </div>

            {/* List of Items or Locked View */}
            {lockEnabled && locked ? (
                <div className="mt-8 rounded-2xl border border-slate-800 bg-[#111a2b] p-12 text-center shadow-xl">
                    <ShieldAlert className="mx-auto h-12 w-12 text-mint" />
                    <h3 className="mt-4 text-lg font-bold text-white">{t('qarzIsLocked')}</h3>
                    <p className="mt-1 text-sm text-slate-400">{t('enterPasscodeToView')}</p>
                    <button
                        type="button"
                        onClick={() => setModalMode('unlock')}
                        className="mt-6 inline-flex items-center gap-2 rounded-lg bg-mint px-6 py-2.5 text-sm font-semibold text-ink hover:opacity-90 transition-all"
                    >
                        {t('unlockQarz')}
                    </button>
                </div>
            ) : filteredQarzs.length === 0 ? (
                <div className="rounded-2xl border border-dashed border-slate-800 bg-[#111a2b]/50 p-12 text-center">
                    <HandCoins className="mx-auto h-12 w-12 text-slate-600" />
                    <h3 className="mt-4 text-base font-semibold text-slate-300">No records found</h3>
                    <p className="mt-1 text-sm text-slate-500">Add a new Qarz or Qist installment to start tracking.</p>
                </div>
            ) : (
                <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                    {filteredQarzs.map(item => (
                        <QarzCard
                            key={item.id}
                            item={item}
                            onEdit={openEditModal}
                            onDelete={setDeletingItem}
                            onPay={setPayingItem}
                        />
                    ))}
                </div>
            )}

            {/* Modular Sub-Modals */}
            <AddQarzModal
                isOpen={isAddModalOpen}
                onClose={() => setIsAddModalOpen(false)}
                editingItem={editingItem}
            />

            <PayQarzModal
                payingItem={payingItem}
                onClose={() => setPayingItem(null)}
            />

            {/* Delete Confirmation Modal */}
            {deletingItem && (
                <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/70 p-4 backdrop-blur-sm">
                    <div className="w-full max-w-sm rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-2xl text-center">
                        <h3 className="mt-4 text-lg font-bold text-white">Delete Record?</h3>
                        <p className="mt-1 text-xs text-slate-400 leading-relaxed">
                            Are you sure you want to delete <strong className="text-slate-200">{deletingItem.title}</strong>?
                        </p>
                        <div className="mt-6 flex justify-center gap-3">
                            <button
                                type="button"
                                onClick={() => setDeletingItem(null)}
                                className="rounded-lg border border-slate-700 px-4 py-2 text-sm text-slate-300 hover:bg-slate-800"
                            >
                                {t('cancel')}
                            </button>
                            <button
                                type="button"
                                onClick={handleDeleteConfirm}
                                className="rounded-lg bg-coral px-4 py-2.5 font-semibold text-white hover:opacity-90"
                            >
                                Delete
                            </button>
                        </div>
                    </div>
                </div>
            )}
        </AppLayout>
    );
}
