import { Head } from '@inertiajs/react';
import {
    ChevronRight, Download, Globe, Moon, ShieldCheck, Tag, User
} from 'lucide-react';
import { useState } from 'react';
import AddCategoryModal from '../../Components/AddCategoryModal';
import AppLayout from '../../Layouts/AppLayout';
import { useLanguage } from '../../i18n/LanguageContext';
import BackupModal from './BackupModal';
import CategoriesModal from './CategoriesModal';
import LanguageModal from './LanguageModal';
import PasscodeLockModal from './PasscodeLockModal';
import ProfileModal from './ProfileModal';
import ThemeModal from './ThemeModal';

export default function SettingsIndex({ user, categories = [], customCategories = [], lockEnabled = false }) {
    const { lang, t } = useLanguage();
    const [activeModal, setActiveModal] = useState(null); // null, 'profile', 'categories', 'language', 'theme', 'backup', 'lock'
    const [isAddCatModalOpen, setIsAddCatModalOpen] = useState(false);

    const settingItems = [
        {
            id: 'profile',
            title: t('profileAccount'),
            description: t('updateInfo'),
            badge: user?.name,
            icon: User,
        },
        {
            id: 'lock',
            title: t('passcodeLockSecurity'),
            description: t('lockDescription'),
            badge: lockEnabled ? t('lockActive') : t('lockDisabled'),
            icon: ShieldCheck,
        },
        {
            id: 'categories',
            title: t('manageCategories'),
            description: t('customCategoriesAndIcons'),
            badge: `${categories.length} ${t('category')}`,
            icon: Tag,
        },
        {
            id: 'language',
            title: t('language'),
            description: t('kurdishEnglishPref'),
            badge: lang === 'eng' ? 'English' : 'Kurdî',
            icon: Globe,
        },
        {
            id: 'theme',
            title: t('appTheme'),
            description: t('visualLayoutDarkMode'),
            badge: t('darkModeActive'),
            icon: Moon,
        },
        {
            id: 'backup',
            title: t('exportImportData'),
            description: t('backupRestoreEntries'),
            badge: t('exportJsonBackup'),
            icon: Download,
        },
    ];

    return (
        <AppLayout title={t('settings')}>
            <Head title={t('settings')} />

            <div className="mx-auto max-w-2xl space-y-4">
                {/* Header Summary */}
                <div className="mb-6 rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-xl">
                    <div className="flex items-center gap-4">
                        <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-mint/10 text-mint border border-mint/20 font-bold text-lg">
                            {user?.name?.charAt(0)?.toUpperCase() || 'U'}
                        </div>
                        <div>
                            <h2 className="text-lg font-bold text-white">{user?.name}</h2>
                            <p className="text-xs text-slate-400">{user?.email}</p>
                        </div>
                    </div>
                </div>

                {/* Main Settings Options List */}
                <div className="overflow-hidden rounded-2xl border border-slate-800 bg-[#111a2b] shadow-xl divide-y divide-slate-800/80">
                    {settingItems.map(item => {
                        const Icon = item.icon;

                        return (
                            <button
                                key={item.id}
                                type="button"
                                onClick={() => setActiveModal(item.id)}
                                className="w-full flex items-center justify-between p-5 text-left transition-all hover:bg-slate-800/50 active:bg-slate-800 group"
                            >
                                <div className="flex items-center gap-4">
                                    <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-slate-800/80 text-mint border border-slate-700/60 group-hover:bg-mint group-hover:text-ink transition-colors">
                                        <Icon className="h-5 w-5" />
                                    </div>
                                    <div>
                                        <h3 className="text-sm font-bold text-white group-hover:text-mint transition-colors">{item.title}</h3>
                                        <p className="text-xs text-slate-400 mt-0.5">{item.description}</p>
                                    </div>
                                </div>

                                <div className="flex items-center gap-3">
                                    <span className="hidden sm:inline-block text-xs font-medium text-slate-400 bg-slate-900 px-2.5 py-1 rounded-lg border border-slate-800">
                                        {item.badge}
                                    </span>
                                    <ChevronRight className="h-5 w-5 text-slate-500 group-hover:text-white transition-colors" />
                                </div>
                            </button>
                        );
                    })}
                </div>
            </div>

            {/* Modular Popup Modals */}
            <ProfileModal isOpen={activeModal === 'profile'} onClose={() => setActiveModal(null)} user={user} />
            <PasscodeLockModal isOpen={activeModal === 'lock'} onClose={() => setActiveModal(null)} lockEnabled={lockEnabled} />
            <CategoriesModal isOpen={activeModal === 'categories'} onClose={() => setActiveModal(null)} categories={categories} onOpenAddModal={() => setIsAddCatModalOpen(true)} />
            <LanguageModal isOpen={activeModal === 'language'} onClose={() => setActiveModal(null)} />
            <ThemeModal isOpen={activeModal === 'theme'} onClose={() => setActiveModal(null)} />
            <BackupModal isOpen={activeModal === 'backup'} onClose={() => setActiveModal(null)} />
            <AddCategoryModal isOpen={isAddCatModalOpen} onClose={() => setIsAddCatModalOpen(false)} />
        </AppLayout>
    );
}
