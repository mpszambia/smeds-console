import { Anchor } from '@mantine/core';
import { Link, useParams } from 'react-router-dom';
import { StatusChip } from '@/components/StatusChip';
import { ViewSwitch } from '@/components/Page';

/** Address of this application in the current module, e.g. /admin/farmers. */
export function useBase() {
  const { module, app } = useParams();
  return `/${module}/${app}`;
}

export function AppViews() {
  const base = useBase();
  return <ViewSwitch label="Beneficiaries views" views={[{ label: 'Dashboard', to: base }, { label: 'List', to: `${base}/list` }]} />;
}

export function ActiveChip({ active }: { active: boolean }) {
  return active ? <StatusChip label="Active" tone="good" /> : <StatusChip label="Inactive" tone="neutral" />;
}

export function FarmerLink({ id, name }: { id: number; name: string }) {
  const base = useBase();
  return <Anchor component={Link} to={`${base}/${id}`} fw={600} c="dark.8" underline="hover">{name || `Beneficiary ${id}`}</Anchor>;
}

/** "MALE" / "male" / "M" → "Male". */
export function genderLabel(g?: string) {
  if (!g) return '–';
  const v = g.trim().toLowerCase();
  if (v === 'm' || v === 'male') return 'Male';
  if (v === 'f' || v === 'female') return 'Female';
  return v.charAt(0).toUpperCase() + v.slice(1);
}
