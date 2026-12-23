/** The SMEDS pulse mark: a red rounded square with a white pulse line. */
export function BrandMark({ size = 26 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 32 32" aria-hidden style={{ flex: 'none', display: 'block' }}>
      <rect width="32" height="32" rx="8" fill="#D40924" />
      <path d="M5 16h4l2.7-6.7 5.3 13.4 2.7-6.7H27" fill="none" stroke="#fff" strokeWidth="2.6"
            strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}
