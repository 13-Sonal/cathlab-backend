import { clsx } from 'clsx'

type BadgeVariant = 'success' | 'warning' | 'error' | 'info' | 'default'

export function Badge({ variant = 'default', className, children }: {
  variant?: BadgeVariant
  className?: string
  children: React.ReactNode
}) {
  return (
    <span className={clsx(
      'inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-xs font-medium border',
      {
        'bg-green-50 text-green-700 border-green-200': variant === 'success',
        'bg-yellow-50 text-yellow-700 border-yellow-200': variant === 'warning',
        'bg-red-50 text-red-700 border-red-200': variant === 'error',
        'bg-blue-50 text-blue-700 border-blue-200': variant === 'info',
        'bg-slate-100 text-slate-600 border-slate-200': variant === 'default',
      },
      className
    )}>
      {children}
    </span>
  )
}
