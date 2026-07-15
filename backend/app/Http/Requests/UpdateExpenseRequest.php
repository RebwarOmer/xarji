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
            'quantity' => ['required', 'numeric', 'min:0.01', 'max:1000000'],
            'total_price' => ['required', 'numeric', 'min:0.01', 'max:100000000'],
        ];
    }
}
