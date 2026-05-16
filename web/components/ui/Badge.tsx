import { twMerge } from "tailwind-merge";
import { cn } from "@/lib/cn";

type Variant = "default" | "featured" | "spotlight" | "outline";

const styles: Record<Variant, string> = {
  default: "bg-ink-100 text-ink-700",
  featured: "bg-ink-900 text-cream",
  spotlight: "bg-accent text-white",
  outline: "bg-transparent text-ink-700 border border-ink-200",
};

export function Badge({
  variant = "default",
  className,
  children,
}: {
  variant?: Variant;
  className?: string;
  children: React.ReactNode;
}) {
  return (
    <span
      className={twMerge(
        cn(
          "inline-flex items-center gap-1 text-[10px] font-heavy uppercase tracking-[0.12em] font-bold px-2.5 py-1 rounded-full",
          styles[variant],
          className,
        ),
      )}
    >
      {children}
    </span>
  );
}
