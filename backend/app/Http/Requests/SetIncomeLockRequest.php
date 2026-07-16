<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Contracts\Validation\Validator;

class SetIncomeLockRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    public function rules(): array
    {
        return [
            'action' => ['required', 'in:set,change,disable'],
                'passcode' => ['nullable', 'required_if:action,set,change', 'digits:6'],
                'passcode_confirmation' => ['nullable', 'required_if:action,set,change', 'same:passcode'],
            'current_passcode' => ['required_if:action,change,disable', 'nullable', 'digits:6'],
        ];
    }
}
