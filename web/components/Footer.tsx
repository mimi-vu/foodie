import Link from "next/link";

export function Footer() {
  return (
    <footer className="mt-24 border-t hairline">
      <div className="mx-auto max-w-7xl px-5 md:px-8 py-14 grid md:grid-cols-4 gap-10">
        <div className="md:col-span-1">
          <div className="display text-2xl lowercase">
            foodie<span className="text-accent">.</span>
          </div>
          <p className="mt-3 text-sm text-ink-500 max-w-xs">
            An editorial map of restaurants and cafés going viral, curated from
            TikTok, Reels and Shorts in your city.
          </p>
        </div>

        <FooterCol title="Discover">
          <FooterLink href="/">Trending in Sydney</FooterLink>
          <FooterLink href="/search">Search</FooterLink>
          <FooterLink href="/saved">Saved</FooterLink>
        </FooterCol>

        <FooterCol title="For business">
          <FooterLink href="/business">Why Foodie</FooterLink>
          <FooterLink href="/business#pricing">Pricing</FooterLink>
          <FooterLink href="/business/signup">Get listed</FooterLink>
          <FooterLink href="/business/login">Business sign in</FooterLink>
        </FooterCol>

        <FooterCol title="Company">
          <FooterLink href="/">About</FooterLink>
          <FooterLink href="/">Privacy</FooterLink>
          <FooterLink href="/">Terms</FooterLink>
          <FooterLink href="/">Contact</FooterLink>
        </FooterCol>
      </div>

      <div className="border-t hairline">
        <div className="mx-auto max-w-7xl px-5 md:px-8 py-6 flex items-center justify-between text-xs text-ink-500">
          <span>© {new Date().getFullYear()} Foodie. Made in Sydney.</span>
          <span>Curated by humans, ranked by AI.</span>
        </div>
      </div>
    </footer>
  );
}

function FooterCol({
  title,
  children,
}: {
  title: string;
  children: React.ReactNode;
}) {
  return (
    <div>
      <h4 className="eyebrow mb-4">{title}</h4>
      <ul className="space-y-2.5 text-sm">{children}</ul>
    </div>
  );
}

function FooterLink({ href, children }: { href: string; children: React.ReactNode }) {
  return (
    <li>
      <Link href={href} className="text-ink-700 hover:text-ink-900 transition-colors">
        {children}
      </Link>
    </li>
  );
}
