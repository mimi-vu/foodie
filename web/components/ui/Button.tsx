import Link from "next/link";
import { twMerge } from "tailwind-merge";
import { cn } from "@/lib/cn";

type Variant = "primary" | "secondary" | "ghost" | "accent" | "outline";
type Size = "sm" | "md" | "lg";

const base =
  "inline-flex items-center justify-center gap-2 rounded-full font-medium transition-colors disabled:opacity-50 disabled:pointer-events-none focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ink-900 focus-visible:ring-offset-2 focus-visible:ring-offset-cream";

const variants: Record<Variant, string> = {
  primary: "bg-ink-900 text-cream hover:bg-ink-700",
  secondary: "bg-ink-100 text-ink-900 hover:bg-ink-200",
  accent: "bg-accent text-white hover:bg-accent-dark",
  ghost: "bg-transparent text-ink-900 hover:bg-ink-100",
  outline: "bg-transparent text-ink-900 border border-ink-200 hover:bg-ink-100",
};

const sizes: Record<Size, string> = {
  sm: "text-sm px-3.5 py-2",
  md: "text-[15px] px-5 py-2.5",
  lg: "text-base px-6 py-3.5",
};

type Common = {
  variant?: Variant;
  size?: Size;
  className?: string;
  children: React.ReactNode;
};

type LinkProps = Common & {
  href: string;
} & Omit<React.ComponentProps<typeof Link>, "href" | "className" | "children">;

type ButtonProps = Common & React.ButtonHTMLAttributes<HTMLButtonElement>;

export function Button({
  variant = "primary",
  size = "md",
  className,
  children,
  ...rest
}: ButtonProps) {
  return (
    <button
      className={twMerge(cn(base, variants[variant], sizes[size], className))}
      {...rest}
    >
      {children}
    </button>
  );
}

export function ButtonLink({
  variant = "primary",
  size = "md",
  className,
  children,
  href,
  ...rest
}: LinkProps) {
  return (
    <Link
      href={href}
      className={twMerge(cn(base, variants[variant], sizes[size], className))}
      {...rest}
    >
      {children}
    </Link>
  );
}
