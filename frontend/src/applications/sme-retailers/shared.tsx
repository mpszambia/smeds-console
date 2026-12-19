import { Anchor } from '@mantine/core';
import { Link, useParams } from 'react-router-dom';
import { StatusChip } from '@/components/StatusChip';
import { ViewSwitch } from '@/components/Page';

/** Address of this application in the current module, e.g. /admin/sme-retailers. */
export function useBase() {
  const { module, app } = useParams();
  return `/${module}/${app}`;
}

export function AppViews() {
  const base = useBase();
  return <ViewSwitch label="SME Retailers views" views={[{ label: 'Dashboard', to: base }, { label: 'List', to: `${base}/list` }]} />;
}

export function ActiveChip({ active }: { active: boolean }) {
  return active ? <StatusChip label="Active" tone="good" /> : <StatusChip label="Inactive" tone="neutral" />;
}

export function RetailerLink({ id, name }: { id: number; name: string }) {
  const base = useBase();
  return <Anchor component={Link} to={`${base}/${id}`} fw={600} c="dark.8" underline="hover">{name}</Anchor>;
}

/** Equal-width digits in the main font, so amounts and codes line up (the console's figure style). */
export const mono = { fontVariantNumeric: 'tabular-nums' } as const;
