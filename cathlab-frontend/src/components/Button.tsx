import { type ButtonHTMLAttributes, forwardRef } from 'react'
import { clsx } from 'clsx'

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'primary' | 'secondary' | 'outline' | 'ghost' | 'danger'
  size?: 'sm' | 'md' | 'lg'
  fullWidth?: boolean
  loading?: boolean
}

export const Button = forwardRef<HTMLButtonElement, ButtonProps>(
  ({ variant = 'primary', size = 'md', fullWidth, loading, className, children, disabled, ...props }, ref) => (
    <button
      ref={ref}
      disabled={disabled || loading}
      className={clsx(
        'inline-flex items-center justify-center gap-2 rounded-lg font-medium transition-all duration-200',
        'disabled:opacity-50 disabled:cursor-not-allowed focus:outline-none focus:ring-2 focus:ring-offset-1',
        {
          'bg-sky-500 text-white hover:bg-sky-600 focus:ring-sky-400 shadow-sm': variant === 'primary',
          'bg-teal-500 text-white hover:bg-teal-600 focus:ring-teal-400 shadow-sm': variant === 'secondary',
          'border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 focus:ring-slate-300': variant === 'outline',
          'text-slate-600 hover:bg-slate-100 focus:ring-slate-300': variant === 'ghost',
          'bg-red-500 text-white hover:bg-red-600 focus:ring-red-400 shadow-sm': variant === 'danger',
          'px-3 py-1.5 text-sm': size === 'sm',
          'px-4 py-2 text-sm': size === 'md',
          'px-6 py-3 text-base': size === 'lg',
          'w-full': fullWidth,
        },
        className
      )}
      {...props}
    >
      {loading && (
        <span className="w-4 h-4 border-2 border-current border-t-transparent rounded-full animate-spin" />
      )}
      {children}
    </button>
  )
)
Button.displayName = 'Button'
