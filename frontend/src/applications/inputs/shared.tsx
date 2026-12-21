import { Anchor } from '@mantine/core';
import type { ReactNode } from 'react';
import { Link, useParams } from 'react-router-dom';
import { StatusChip } from '@/components/StatusChip';
import { ViewSwitch } from '@/components/Page';
import { formatMoney } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';

export function useBase() {
  const { module, app } = useParams();
  return `/${module}/${app}`;
}

export function AppViews() {
  const base = useBase();
  return <ViewSwitch label="Inputs views" views={[{ label: 'Dashboard', to: base }, { label: 'List', to: `${base}/list` }]} />;
}

export function ActiveChip({ active }: { active: boolean }) {
  return active ? <StatusChip label="Active" tone="good" /> : <StatusChip label="Inactive" tone="neutral" />;
}

export function InputLink({ id, name }: { id: number; name: string }) {
  const base = useBase();
  return <Anchor component={Link} to={`${base}/${id}`} fw={600} c="dark.8" underline="hover">{name}</Anchor>;
}

/** A link into another application, or plain text when the user doesn't have that application. */
export function AppLink({ base, id, children }: { base?: string; id?: number; children: ReactNode }) {
  if (!base || id === undefined || id === null) return <>{children}</>;
  return <Anchor component={Link} to={`${base}/${id}`} c="dark.8" underline="hover">{children}</Anchor>;
}

export function useLinks() {
  const module = useParams().module;
  return {
    organizations: useAppPath('organizations', module),
    locations: useAppPath('locations', module),
    farmers: useAppPath('farmers', module),
    contracts: useAppPath('contracts', module),
    schemes: useAppPath('schemes', module),
  };
}

/** Catalogue price, or the range when distributors list it at different prices. */
export function priceRange(min?: number, max?: number) {
  if (min === undefined || min === null) return '–';
  if (max === undefined || max === null || max === min) return formatMoney(min);
  return `${formatMoney(min)} – ${formatMoney(max)}`;
}

const UNITS: Record<string, string> = { WEIGHT_KG: 'kg', KG: 'kg', KGS: 'kg', LITRES: 'litres', LITERS: 'litres', TONNES: 'tonnes', BAGS: 'bags', BAG: 'bags', UNITS: 'units', UNIT: 'units', EACH: 'units' };

/** A stored unit code as people write it: "WEIGHT_KG" → "kg". */
export function unitLabel(uom?: string) {
  if (!uom) return '';
  return UNITS[uom.toUpperCase()] ?? uom.toLowerCase().replace(/_/g, ' ');
}

/** A quantity, with its unit when known. */
export function quantity(value: number | undefined, uom?: string) {
  if (value === undefined || value === null) return '–';
  const n = Number(value).toLocaleString('en-GB', { maximumFractionDigits: 2 });
  return uom ? `${n} ${unitLabel(uom)}` : n;
}
