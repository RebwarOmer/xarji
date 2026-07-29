import { useForm } from '@inertiajs/react';
import {
    BookOpen, BriefcaseBusiness, Car, CircleHelp, Gift, HeartPulse, Home,
    Music4, Plane, Receipt, ShoppingBag, Sparkles, Tag, Utensils, Wallet
} from 'lucide-react';
import { useLanguage } from '../i18n/LanguageContext';

const ICON_MAP = {
    Utensils,
    Car,
    Home,
    Receipt,
    Music4,
    ShoppingBag,
    HeartPulse,
    BookOpen,
    Plane,
    BriefcaseBusiness,
    Gift,
    CircleHelp,
    Tag,
    Wallet,
    Sparkles,
};

const AVAILABLE_ICONS = [
    'Utensils', 'Car', 'Home', 'Receipt', 'Music4',
    'ShoppingBag', 'HeartPulse', 'BookOpen', 'Plane',
    'BriefcaseBusiness', 'Gift', 'Tag', 'Wallet', 'Sparkles', 'CircleHelp'
];

export default function AddCategoryModal({ isOpen, onClose }) {
    const { t } = useLanguage();
    const categoryForm = useForm({
        name: '',
        icon: 'Tag',
    });

    if (!isOpen) return null;

    const handleCreateCategory = (e) => {
        e.preventDefault();
        categoryForm.post('/settings/categories', {
            onSuccess: () => {
                onClose();
                categoryForm.reset('name', 'icon');
            },
        });
    };

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/80 p-4 backdrop-blur-md">
            <div className="w-full max-w-md rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-2xl">
                <h2 className="text-lg font-bold text-white">{t('createCategoryTitle')}</h2>
                <form onSubmit={handleCreateCategory} className="mt-4 space-y-4">
                    <div>
                        <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('categoryName')}</label>
                        <input
                            type="text"
                            required
                            placeholder="e.g. Subscriptions or Gaming"
                            value={categoryForm.data.name}
                            onChange={e => categoryForm.setData('name', e.target.value)}
                            className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint"
                        />
                        {categoryForm.errors.name && <span className="mt-1 text-xs text-coral">{categoryForm.errors.name}</span>}
                    </div>

                    <div>
                        <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('selectIconSymbol')}</label>
                        <div className="mt-2 grid grid-cols-5 gap-2 max-h-44 overflow-y-auto p-1 rounded-xl bg-slate-900 border border-slate-800">
                            {AVAILABLE_ICONS.map(iconName => {
                                const IconComp = ICON_MAP[iconName];
                                const isSelected = categoryForm.data.icon === iconName;

                                return (
                                    <button
                                        key={iconName}
                                        type="button"
                                        onClick={() => categoryForm.setData('icon', iconName)}
                                        className={`flex h-10 w-10 items-center justify-center rounded-xl border transition-all ${
                                            isSelected
                                                ? 'border-mint bg-mint/20 text-mint scale-105'
                                                : 'border-slate-800 bg-slate-900 text-slate-400 hover:text-white'
                                        }`}
                                    >
                                        <IconComp className="h-4 w-4" />
                                    </button>
                                );
                            })}
                        </div>
                        {categoryForm.errors.icon && <span className="mt-1 text-xs text-coral">{categoryForm.errors.icon}</span>}
                    </div>

                    <div className="mt-6 flex items-center justify-end gap-3 pt-2">
                        <button
                            type="button"
                            onClick={onClose}
                            className="rounded-xl border border-slate-700 bg-slate-900 px-4 py-2.5 text-xs font-semibold text-slate-300 hover:bg-slate-800 transition-all"
                        >
                            {t('cancel')}
                        </button>
                        <button
                            type="submit"
                            disabled={categoryForm.processing}
                            className="rounded-xl bg-mint px-5 py-2.5 text-xs font-bold text-ink hover:opacity-90 shadow-md transition-all active:scale-[0.98] disabled:opacity-50"
                        >
                            {t('createCategory')}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    );
}
