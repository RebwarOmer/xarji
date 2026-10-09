<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateExpenseRequest extends FormRequest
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
            'category' => ['required', 'string', 'max:100'],
            'note' => ['nullable', 'string', 'max:500'],
            'subtract_from_income' => ['nullable', 'boolean'],
        ];
    }
}
