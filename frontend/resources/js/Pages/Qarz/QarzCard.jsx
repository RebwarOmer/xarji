import { Calendar, CheckCircle2, DollarSign, Edit3, Trash2 } from 'lucide-react';
import { useLanguage } from '../../i18n/LanguageContext';

const money = (value) => new Intl.NumberFormat('en-IQ', { style: 'currency', currency: 'IQD', maximumFractionDigits: 0 }).format(value);

export default function QarzCard({ item, onEdit, onDelete, onPay }) {
    const { t } = useLanguage();
    const remaining = Number(item.remaining_balance);
    const total = Number(item.total_amount);
    const isPaid = remaining <= 0;
    const percentPaid = total > 0 ? Math.min(100, Math.max(0, Math.round(((total - remaining) / total) * 100))) : 100;

    return (
        <div
            className={`relative flex flex-col justify-between rounded-2xl border p-5 transition-all ${
                isPaid
                    ? 'border-emerald-500/20 bg-slate-900/90 opacity-90'
                    : 'border-slate-800 bg-[#111a2b] hover:border-slate-700'
            } shadow-xl`}
        >
            <div>
                {/* Header & Badges */}
                <div className="flex items-start justify-between gap-3">
                    <div className="flex items-center gap-2">
                        <span className="rounded-lg bg-slate-800 px-2.5 py-1 text-[11px] font-bold uppercase tracking-wider text-slate-200 border border-slate-700">
                            {item.type}
                        </span>
                        {isPaid ? (
                            <span className="inline-flex items-center gap-1 rounded-lg bg-emerald-500/15 border border-emerald-500/30 px-2.5 py-1 text-[11px] font-bold text-emerald-400">
                                <CheckCircle2 className="h-3 w-3" /> {t('paidOff')}
                            </span>
                        ) : (
                            <span className="rounded-lg bg-slate-800 px-2.5 py-1 text-[11px] font-medium text-slate-300">
                                Active
                            </span>
                        )}
                    </div>

                    <div className="flex items-center gap-1">
                        <button
                            type="button"
                            onClick={() => onEdit(item)}
                            className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-800 hover:text-white transition-colors"
                            title="Edit"
                        >
                            <Edit3 className="h-4 w-4" />
                        </button>
                        <button
                            type="button"
                            onClick={() => onDelete(item)}
                            className="rounded-lg p-1.5 text-slate-400 hover:bg-coral/20 hover:text-coral transition-colors"
                            title="Delete"
                        >
                            <Trash2 className="h-4 w-4" />
                        </button>
                    </div>
                </div>

                {/* Title */}
                <h3 className="mt-3 text-lg font-bold text-white tracking-tight">{item.title}</h3>

                {/* Amounts */}
                <div className="mt-4 space-y-2">
                    <div className="flex items-baseline justify-between">
                        <span className="text-xs font-medium text-slate-400">{t('remaining')}</span>
                        <span className={`text-xl font-extrabold ${isPaid ? 'text-emerald-400' : 'text-mint'}`}>
                            {money(remaining)}
                        </span>
                    </div>
                    <div className="flex items-center justify-between text-xs text-slate-400">
                        <span>Total: {money(total)}</span>
                        {item.monthly_payment && <span>{t('monthly')}: {money(item.monthly_payment)}</span>}
                    </div>

                    {/* Progress Bar */}
                    <div className="mt-2 h-2 w-full overflow-hidden rounded-full bg-slate-800">
                        <div
                            className={`h-full transition-all duration-500 ${isPaid ? 'bg-emerald-400' : 'bg-mint'}`}
                            style={{ width: `${percentPaid}%` }}
                        />
                    </div>
                    <div className="text-right text-[10px] font-semibold text-slate-500">
                        {percentPaid}% {t('paidOff')}
                    </div>
                </div>
            </div>

            {/* Bottom Info & Actions */}
            <div className="mt-5 border-t border-slate-800/80 pt-4 flex items-center justify-between">
                <div className="flex items-center gap-1.5 text-xs text-slate-400">
                    <Calendar className="h-3.5 w-3.5 text-slate-500" />
                    <span>{t('due')}: {item.due_date || 'N/A'}</span>
                </div>

                <button
                    type="button"
                    disabled={isPaid}
                    onClick={() => onPay(item)}
                    className={`inline-flex items-center gap-1.5 rounded-lg px-3.5 py-1.5 text-xs font-semibold transition-all ${
                        isPaid
                            ? 'bg-slate-800 text-slate-500 cursor-not-allowed opacity-60'
                            : 'bg-mint text-ink hover:opacity-90'
                    }`}
                >
                    <DollarSign className="h-3.5 w-3.5" /> {t('pay')}
                </button>
            </div>
        </div>
    );
}
