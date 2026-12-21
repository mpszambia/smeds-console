import type { MenuApplication, MenuModule } from '@/api/menu';

/** "SME Retailers" -> "sme-retailers": the application's part of the address. */
export function slugOf(name: string): string {
  return name.toLowerCase().replace(/&/g, 'and').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
}

/**
 * Sidebar headings, until module_applications.menuGroup exists (a database step left for the end).
 * Keyed by application name; an application not listed here sits above the headings.
 */
const GROUPS: Record<string, string> = {
  Organizations: 'Partners', 'SME Retailers': 'Partners', Suppliers: 'Partners', 'Off-Takers': 'Partners',
  Services: 'Catalogue', Commodities: 'Catalogue', Inputs: 'Catalogue',
  Contracts: 'Operations', Schemes: 'Operations', Logistics: 'Operations', Locations: 'Operations',
  Assets: 'Operations', Terminals: 'Operations', Stocks: 'Operations', 'Supply Chain': 'Operations',
  Transactions: 'Operations', Livestock: 'Operations',
  Beneficiaries: 'Beneficiaries', Farmers: 'Beneficiaries', Cards: 'Beneficiaries', Mobiles: 'Beneficiaries',
  Finance: 'Finance and Reports', Financials: 'Finance and Reports', Credit: 'Finance and Reports',
  Sacco: 'Finance and Reports', Reports: 'Finance and Reports',
  Users: 'System', Administration: 'System',
};
const GROUP_ORDER = ['Partners', 'Catalogue', 'Operations', 'Beneficiaries', 'Finance and Reports', 'System'];

/** Headings only help in a long list; short modules show their applications flat. */
const GROUP_THRESHOLD = 9;

export interface SidebarSection {
  heading?: string;
  applications: MenuApplication[];
}

export function sidebarSections(module: MenuModule): SidebarSection[] {
  const apps = module.applications;
  if (apps.length < GROUP_THRESHOLD) return [{ applications: apps }];
  const top: MenuApplication[] = [];
  const grouped = new Map<string, MenuApplication[]>();
  for (const app of apps) {
    const heading = app.group ?? GROUPS[app.name];
    if (!heading) {
      top.push(app);
      continue;
    }
    grouped.set(heading, [...(grouped.get(heading) ?? []), app]);
  }
  const ordered = [...grouped.keys()].sort(
    (a, b) => (GROUP_ORDER.indexOf(a) + 1 || 99) - (GROUP_ORDER.indexOf(b) + 1 || 99),
  );
  return [
    ...(top.length ? [{ applications: top }] : []),
    ...ordered.map((heading) => ({ heading, applications: grouped.get(heading)! })),
  ];
}

export function findModule(menu: MenuModule[] | undefined, code: string | undefined) {
  return menu?.find((m) => m.code === code);
}

/**
 * Applications renamed in the menu keep their old address working: "Farmers" became "Beneficiaries" (Dec 2026), so
 * /farmers and /beneficiaries open the same application whichever name the database holds.
 */
const SAME_APPLICATION: Record<string, string> = { farmers: 'beneficiaries', beneficiaries: 'farmers' };

export function sameApplication(slug: string, appSlug: string | undefined) {
  return !!appSlug && (slug === appSlug || SAME_APPLICATION[slug] === appSlug);
}

export function findApplication(module: MenuModule | undefined, slug: string | undefined) {
  return module?.applications.find((a) => sameApplication(slugOf(a.name), slug));
}

export function homeApplication(module: MenuModule): MenuApplication {
  return module.applications.find((a) => a.home) ?? module.applications[0];
}
