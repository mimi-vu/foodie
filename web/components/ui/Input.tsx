import { forwardRef } from "react";
import { twMerge } from "tailwind-merge";
import { cn } from "@/lib/cn";

interface InputProps extends React.InputHTMLAttributes<HTMLInputElement> {
  label?: string;
  hint?: string;
  error?: string;
}

export const Input = forwardRef<HTMLInputElement, InputProps>(function Input(
  { label, hint, error, id, className, ...rest },
  ref,
) {
  const inputId = id ?? rest.name;
  return (
    <div className="flex flex-col gap-1.5">
      {label && (
        <label
          htmlFor={inputId}
          className="text-[13px] font-semibold text-ink-700"
        >
          {label}
        </label>
      )}
      <input
        ref={ref}
        id={inputId}
        className={twMerge(
          cn(
            "px-4 py-3 rounded-xl bg-white border border-ink-200 text-ink-900 placeholder:text-ink-300",
            "focus:outline-none focus:ring-2 focus:ring-ink-900 focus:border-ink-900 transition-shadow",
            error && "border-accent focus:ring-accent",
            className,
          ),
        )}
        {...rest}
      />
      {error ? (
        <span className="text-xs text-accent">{error}</span>
      ) : hint ? (
        <span className="text-xs text-ink-500">{hint}</span>
      ) : null}
    </div>
  );
});
