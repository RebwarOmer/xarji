import {
    BookOpen, BriefcaseBusiness, Car, CircleHelp, Gift, HeartPulse, Home,
    Music4, Plane, Receipt, ShoppingBag, Sparkles, Tag, Utensils, Wallet
} from 'lucide-react';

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

export default function CategoryBadge({ value, categories = [], className = '' }) {
    const matched = categories.find((c) => (typeof c === 'string' ? c === value : c.slug === value));
    const label = typeof matched === 'object' ? matched.name : (matched || value || 'Other');
    const iconName = typeof matched === 'object' ? matched.icon : 'CircleHelp';
    const IconComponent = ICON_MAP[iconName] || CircleHelp;

    return (
        <span className={`inline-flex items-center gap-1.5 rounded-full bg-slate-800/90 border border-slate-700/60 px-2.5 py-1 text-slate-200 text-xs font-medium ${className}`}>
            <IconComponent className="h-3.5 w-3.5 text-mint" />
            <span>{label}</span>
        </span>
    );
}
