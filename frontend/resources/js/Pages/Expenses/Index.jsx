import { Head } from '@inertiajs/react';
import { useState } from 'react';
import AddCategoryModal from '../../Components/AddCategoryModal';
import AppLayout from '../../Layouts/AppLayout';
import { useLanguage } from '../../i18n/LanguageContext';
import ExpenseForm from './ExpenseForm';
import TodayExpensesList from './TodayExpensesList';

export default function ExpensesIndex({ expenses = [], todayTotal, today, categories = [] }) {
    const { t } = useLanguage();
    const [isAddCatModalOpen, setIsAddCatModalOpen] = useState(false);

    return (
        <AppLayout title={t('todaysExpenses')}>
            <Head title={t('expenses')} />
            <div className="grid gap-7 lg:grid-cols-[380px_1fr]">
                <ExpenseForm
                    categories={categories}
                    today={today}
                    onAddNewCategory={() => setIsAddCatModalOpen(true)}
                />

                <TodayExpensesList
                    expenses={expenses}
                    todayTotal={todayTotal}
                    categories={categories}
                    onAddNewCategory={() => setIsAddCatModalOpen(true)}
                />
            </div>

            <AddCategoryModal
                isOpen={isAddCatModalOpen}
                onClose={() => setIsAddCatModalOpen(false)}
            />
        </AppLayout>
    );
}
