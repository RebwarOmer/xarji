<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreExpenseRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    public function rules(): array
    {
        return [
            'item_name' => ['required', 'string', 'max:120'],
            'amount' => ['required', 'numeric', 'min:0.01', 'max:100000000'],
            'category' => ['required', 'string', 'in:'.implode(',', \App\Models\Expense::CATEGORY_OPTIONS)],
            'note' => ['nullable', 'string', 'max:500'],
            'spent_on' => ['nullable', 'date', 'before_or_equal:today'],
        ];
    }
}
