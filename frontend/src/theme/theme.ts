import { createTheme, type MantineColorsTuple } from '@mantine/core';

// SMEDS brand red (sign-in page gradient #D40924 → #DE6800); index 6 is the main shade.
const smedsRed: MantineColorsTuple = [
  '#FFF0EE', '#FCDCD8', '#F6B3AB', '#F0877B', '#EA6152', '#E2453A',
  '#D40924', '#B3071F', '#A3101E', '#7A0A16',
];

// SMEDS blue (top bar and side menu), as on the original landing page: index 8 is #001722.
const navy: MantineColorsTuple = [
  '#EAF1F4', '#D2E0E6', '#A6C1CC', '#77A0B0', '#517F92', '#376678',
  '#1A4659', '#0C2C3A', '#001722', '#000F17',
];

export const BRAND_GRADIENT = 'linear-gradient(135deg, #D40924, #C44E00)';

export const theme = createTheme({
  primaryColor: 'smedsRed',
  primaryShade: 6,
  colors: { smedsRed, navy },
  fontFamily: "'Plus Jakarta Sans', system-ui, -apple-system, sans-serif",
  fontFamilyMonospace: "'Geist Mono', ui-monospace, monospace",
  headings: { fontFamily: "'Plus Jakarta Sans', system-ui, sans-serif", fontWeight: '700' },
  defaultRadius: 'md',
  fontSizes: { xs: '12px', sm: '13px', md: '14px', lg: '16px', xl: '20px' },
  spacing: { xs: '4px', sm: '8px', md: '12px', lg: '16px', xl: '24px' },
  other: { topBarHeight: 48, sidebarWidth: 220 },
});
