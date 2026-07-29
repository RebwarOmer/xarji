import { useForm } from '@inertiajs/react';
import {
    BookOpen, BriefcaseBusiness, Car, CircleHelp, Gift, HeartPulse, Home,
    Music4, Plane, Plus, Receipt, ShoppingBag, Sparkles, Tag, Trash2, Utensils, Wallet, X
} from 'lucide-react';
import { useState } from 'react';
import { useLanguage } from '../../i18n/LanguageContext';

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

export default function CategoriesModal({ isOpen, onClose, categories = [], onOpenAddModal }) {
    const { t } = useLanguage();
    const [deletingCat, setDeletingCat] = useState(null);
    const deleteCatForm = useForm();

    if (!isOpen) return null;

    const handleDeleteCategory = () => {
        if (!deletingCat) return;
        deleteCatForm.delete(`/settings/categories/${deletingCat.id}`, {
            onSuccess: () => {
                setDeletingCat(null);
            },
        });
    };

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm">
            <div className="w-full max-w-lg rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-2xl max-h-[85vh] flex flex-col">
                <div className="flex items-center justify-between border-b border-slate-800 pb-4">
                    <div className="flex items-center gap-3">
                        <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-mint/10 text-mint border border-mint/20">
                            <Tag className="h-5 w-5" />
                        </div>
                        <div>
                            <h2 className="text-lg font-bold text-white">{t('manageCategories')}</h2>
                            <p className="text-xs text-slate-400">{categories.length} categories</p>
                        </div>
                    </div>
                    <div className="flex items-center gap-2">
                        <button
                            type="button"
                            onClick={onOpenAddModal}
                            className="inline-flex items-center gap-1.5 rounded-xl bg-mint px-4 py-2 text-xs font-bold text-ink shadow-sm hover:opacity-90 transition-all active:scale-[0.98]"
                        >
                            <Plus className="h-4 w-4" /> {t('addNew')}
                        </button>
                        <button
                            type="button"
                            onClick={onClose}
                            className="rounded-lg p-1 text-slate-400 hover:bg-slate-800 hover:text-white"
                        >
                            <X className="h-5 w-5" />
                        </button>
                    </div>
                </div>

                <div className="mt-4 overflow-y-auto pr-1 space-y-2.5 flex-1">
                    {categories.map(cat => {
                        const IconComponent = ICON_MAP[cat.icon] || CircleHelp;

                        return (
                            <div
                                key={cat.slug}
                                className="flex items-center justify-between rounded-xl border border-slate-800 bg-slate-900/60 p-3 transition-all hover:border-slate-700"
                            >
                                <div className="flex items-center gap-3">
                                    <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-slate-800 text-mint border border-slate-700">
                                        <IconComponent className="h-4 w-4" />
                                    </div>
                                    <div>
                                        <p className="text-sm font-semibold text-white">{cat.name}</p>
                                        <span className="text-[10px] text-slate-500 uppercase tracking-wider">
                                            {cat.is_default ? 'Built-in' : 'Custom'}
                                        </span>
                                    </div>
                                </div>

                                {!cat.is_default && (
                                    <button
                                        type="button"
                                        onClick={() => setDeletingCat(cat)}
                                        className="rounded-lg p-1.5 text-slate-400 hover:bg-coral/20 hover:text-coral transition-colors"
                                        title="Delete category"
                                    >
                                        <Trash2 className="h-4 w-4" />
                                    </button>
                                )}
                            </div>
                        );
                    })}
                </div>
            </div>

            {/* NESTED SUB-MODAL: Delete Category Confirmation */}
            {deletingCat && (
                <div className="fixed inset-0 z-[60] flex items-center justify-center bg-black/80 p-4 backdrop-blur-md">
                    <div className="w-full max-w-sm rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-2xl text-center">
                        <h3 className="text-lg font-bold text-white">Delete Category?</h3>
                        <p className="mt-1 text-xs text-slate-400 leading-relaxed">
                            Are you sure you want to delete <strong className="text-slate-200">{deletingCat.name}</strong>?
                        </p>
                        <div className="mt-6 flex justify-center gap-3">
                            <button
                                type="button"
                                onClick={() => setDeletingCat(null)}
                                className="rounded-xl border border-slate-700 px-4 py-2 text-xs font-semibold text-slate-300 hover:bg-slate-800"
                            >
                                {t('cancel')}
                            </button>
                            <button
                                type="button"
                                onClick={handleDeleteCategory}
                                className="rounded-xl bg-coral px-5 py-2 text-xs font-bold text-white hover:opacity-90"
                            >
                                Delete
                            </button>
                        </div>
                    </div>
                </div>
            )}
        </div>
    );
}
