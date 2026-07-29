import {
    BookOpen, BriefcaseBusiness, Car, Check, ChevronDown, CircleHelp, Gift, HeartPulse, Home,
    Music4, Plane, Plus, Receipt, ShoppingBag, Sparkles, Tag, Utensils, Wallet
} from 'lucide-react';
import { useEffect, useRef, useState } from 'react';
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

export default function CategorySelect({ value, onChange, categories = [], onAddNew }) {
    const { t } = useLanguage();
    const [isOpen, setIsOpen] = useState(false);
    const dropdownRef = useRef(null);

    const selectedObj = categories.find((c) => (typeof c === 'string' ? c === value : c.slug === value));
    const selectedName = typeof selectedObj === 'object' ? selectedObj.name : (selectedObj || value || 'Select category');
    const selectedIconName = typeof selectedObj === 'object' ? selectedObj.icon : 'CircleHelp';
    const SelectedIconComp = ICON_MAP[selectedIconName] || CircleHelp;

    useEffect(() => {
        const handleClickOutside = (e) => {
            if (dropdownRef.current && !dropdownRef.current.contains(e.target)) {
                setIsOpen(false);
            }
        };
        document.addEventListener('mousedown', handleClickOutside);
        return () => document.removeEventListener('mousedown', handleClickOutside);
    }, []);

    return (
        <div ref={dropdownRef} className="relative mt-2">
            <button
                type="button"
                onClick={() => setIsOpen(!isOpen)}
                className="w-full flex items-center justify-between rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint hover:border-slate-600 transition-all"
            >
                <div className="flex items-center gap-2.5">
                    <SelectedIconComp className="h-4 w-4 text-mint" />
                    <span className="font-medium text-white">{selectedName}</span>
                </div>
                <ChevronDown className={`h-4 w-4 text-slate-400 transition-transform ${isOpen ? 'rotate-180' : ''}`} />
            </button>

            {isOpen && (
                <div className="absolute left-0 right-0 z-30 mt-1.5 max-h-64 overflow-y-auto rounded-xl border border-slate-700 bg-[#111a2b] shadow-2xl p-1.5 divide-y divide-slate-800/80">
                    <div className="space-y-1">
                        {categories.map((cat) => {
                            const slug = typeof cat === 'string' ? cat : cat.slug;
                            const name = typeof cat === 'string' ? cat : cat.name;
                            const iconName = typeof cat === 'object' ? cat.icon : 'CircleHelp';
                            const ItemIcon = ICON_MAP[iconName] || CircleHelp;
                            const isSelected = slug === value;

                            return (
                                <button
                                    key={slug}
                                    type="button"
                                    onClick={() => {
                                        onChange(slug);
                                        setIsOpen(false);
                                    }}
                                    className={`w-full flex items-center justify-between px-3 py-2 text-xs font-semibold rounded-lg transition-all ${
                                        isSelected
                                            ? 'bg-mint/15 text-mint'
                                            : 'text-slate-200 hover:bg-slate-800'
                                    }`}
                                >
                                    <div className="flex items-center gap-2.5">
                                        <ItemIcon className="h-4 w-4 text-mint" />
                                        <span>{name}</span>
                                    </div>
                                    {isSelected && <Check className="h-4 w-4 text-mint" />}
                                </button>
                            );
                        })}
                    </div>

                    {/* Bottom "+ Custom / Create Category" option inside the scrollable dropdown */}
                    <div className="pt-1.5 mt-1">
                        <button
                            type="button"
                            onClick={() => {
                                setIsOpen(false);
                                onAddNew();
                            }}
                            className="w-full flex items-center gap-2.5 px-3 py-2.5 text-xs font-bold text-mint hover:bg-mint/15 rounded-lg transition-all"
                        >
                            <Plus className="h-4 w-4" />
                            <span>{t('customCreateCategory')}</span>
                        </button>
                    </div>
                </div>
            )}
        </div>
    );
}
