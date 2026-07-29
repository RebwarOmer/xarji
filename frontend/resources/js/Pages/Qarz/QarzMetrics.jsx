import { Calendar, CreditCard, HandCoins } from 'lucide-react';
import { useLanguage } from '../../i18n/LanguageContext';

const money = (value) => new Intl.NumberFormat('en-IQ', { style: 'currency', currency: 'IQD', maximumFractionDigits: 0 }).format(value);

export default function QarzMetrics({ totalRemaining, totalOriginal, activeCount, completedCount, nextDueDate }) {
    const { t } = useLanguage();

    return (
        <div className="mb-8 grid gap-4 sm:grid-cols-3">
            {/* Total Owed Card */}
            <div className="relative overflow-hidden rounded-2xl border border-slate-800 bg-[#111a2b] p-5 shadow-xl">
                <div className="flex items-center justify-between">
                    <span className="text-xs font-semibold uppercase tracking-wider text-mint">{t('totalOwed')}</span>
                    <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-mint/10 text-mint border border-mint/20">
                        <HandCoins className="h-5 w-5" />
                    </div>
                </div>
                <p className="mt-3 text-2xl sm:text-3xl font-extrabold text-mint">{money(totalRemaining)}</p>
                <p className="mt-1 text-xs text-slate-400">{t('originalTotal')}: {money(totalOriginal)}</p>
            </div>

            {/* Active Records Card */}
            <div className="relative overflow-hidden rounded-2xl border border-slate-800 bg-[#111a2b] p-5 shadow-xl">
                <div className="flex items-center justify-between">
                    <span className="text-xs font-semibold uppercase tracking-wider text-slate-400">{t('activeRecords')}</span>
                    <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-slate-800 text-slate-300 border border-slate-700">
                        <CreditCard className="h-5 w-5" />
                    </div>
                </div>
                <p className="mt-3 text-2xl sm:text-3xl font-extrabold text-white">{activeCount}</p>
                <p className="mt-1 text-xs text-slate-400">{completedCount} {t('paidCompleted')}</p>
            </div>

            {/* Next Due Date Card */}
            <div className="relative overflow-hidden rounded-2xl border border-slate-800 bg-[#111a2b] p-5 shadow-xl">
                <div className="flex items-center justify-between">
                    <span className="text-xs font-semibold uppercase tracking-wider text-coral">{t('nextDueDate')}</span>
                    <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-coral/10 text-coral border border-coral/20">
                        <Calendar className="h-5 w-5" />
                    </div>
                </div>
                <p className="mt-3 text-xl sm:text-2xl font-extrabold text-white">
                    {nextDueDate ? nextDueDate : t('noneUpcoming')}
                </p>
                <p className="mt-1 text-xs text-slate-400">Earliest installment due</p>
            </div>
        </div>
    );
}
