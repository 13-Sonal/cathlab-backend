import { type InputHTMLAttributes, forwardRef } from 'react'
import { clsx } from 'clsx'

interface InputProps extends InputHTMLAttributes<HTMLInputElement> {
  label?: string
  error?: string
  hint?: string
}

export const Input = forwardRef<HTMLInputElement, InputProps>(
  ({ label, error, hint, className, ...props }, ref) => (
    <div className="w-full">
      {label && <label className="block text-sm font-medium text-slate-700 mb-1.5">{label}</label>}
      <input
        ref={ref}
        className={clsx(
          'w-full px-3 py-2.5 bg-white border rounded-lg text-sm transition-all',
          'focus:outline-none focus:ring-2 focus:ring-sky-400 focus:border-transparent',
          'placeholder:text-slate-400',
          error ? 'border-red-400' : 'border-slate-200',
          className
        )}
        {...props}
      />
      {error && <p className="text-xs text-red-500 mt-1">{error}</p>}
      {hint && !error && <p className="text-xs text-slate-500 mt-1">{hint}</p>}
    </div>
  )
)
Input.displayName = 'Input'
