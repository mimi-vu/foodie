import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./app/**/*.{ts,tsx}",
    "./components/**/*.{ts,tsx}",
    "./lib/**/*.{ts,tsx}",
  ],
  theme: {
    extend: {
      fontFamily: {
        sans: ["var(--font-inter)", "ui-sans-serif", "system-ui", "sans-serif"],
        display: ["var(--font-fraunces)", "ui-serif", "Georgia", "serif"],
        mono: ["ui-monospace", "SFMono-Regular", "Menlo", "monospace"],
      },
      colors: {
        ink: {
          DEFAULT: "#111111",
          50: "#FAFAF7",
          100: "#F2F0EA",
          200: "#E5E2DA",
          300: "#C9C5BA",
          500: "#6B6759",
          700: "#3A372F",
          900: "#111111",
        },
        cream: "#FAFAF7",
        accent: {
          DEFAULT: "#B4321C",
          dark: "#7C2113",
          50: "#FDEAE5",
        },
      },
      borderRadius: {
        xl: "1rem",
        "2xl": "1.25rem",
      },
      letterSpacing: {
        tight: "-0.012em",
        tighter: "-0.02em",
      },
      keyframes: {
        fadeup: {
          from: { opacity: "0", transform: "translateY(8px)" },
          to: { opacity: "1", transform: "translateY(0)" },
        },
      },
      animation: {
        fadeup: "fadeup 0.45s ease-out both",
      },
    },
  },
  plugins: [],
};
export default config;
